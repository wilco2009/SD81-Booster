#include <Arduino.h>
#include "COMMS.h"
#include "PINS.h"
#include "GLOBALS.h"
#include "WAV.h"
#include "PEG.h"
#include "VGM.h"
#include "MOUSE.h"

////#define  TRACE_CLOCK(s) Serial.print(s); Serial.println(clock);
//#define  TRACE_CLOCK(s)
//

uint8_t joy_cfg[5][2] = {{4,3},{4,4},{3,4},{4,2},{7,0}};
uint8_t joy_codes[5] = {35,34,33,36,0};   // los mismos 5 en caracteres ZX81 (7 6 5 8 ESPACIO), tal como llegan a send_joycfg: los lee el op 9 del comando 78

void sendBit(uint8_t bit){
  digitalWrite(CFG_CLK,LOW);
  if (bit==0)
      digitalWrite(CFG_DATA,LOW);
  else
      digitalWrite(CFG_DATA,HIGH);
  digitalWrite(CFG_CLK,HIGH);
  delayMicroseconds(10);
}

void send_cmd_code(uint8_t value){
  for (int j=0;j<CMD_BITS;j++)
    sendBit(bitRead(value,j));
}

void rst_config(){
  digitalWrite(CFG_RESET,HIGH);
  delayMicroseconds(10);
  digitalWrite(CFG_RESET,LOW);
  delayMicroseconds(10);
  digitalWrite(CFG_RESET,HIGH);
}

void send_joycfg(){
  send_cmd_code(cfgcmd_JOYSTICK);
  //send joystick config
  for (int i=0;i<5;i++){
    for (int j=0;j<3;j++)
      sendBit(bitRead(joy_cfg[i][0],j));
    for (int j=0;j<3;j++)
      sendBit(bitRead(joy_cfg[i][1],j));
  }
  rst_config();
}
// Ultimo valor mandado con cada orden de un bit (la FPGA no deja leerlos): lo
// usan los snapshots del depurador (128/256 caracteres, ROMLOCK, FULLPAG...)
static uint8_t cfg_state[16];
uint8_t cfg_value(uint8_t command){ return cfg_state[command & 15]; }

void send_bit_config(uint8_t command, uint8_t value){
  cfg_state[command & 15] = value;
  send_cmd_code(command);
  sendBit(value);
  rst_config();
}

// ---- teclado virtual (FPGA: vkeys.v) ----
// Varias fuentes (la web del depurador, el teclado BLE, el gamepad como teclas), cada una con su matriz y su plazo: si una fuente no se refresca
// en su plazo, se suelta. A la FPGA va la union (OR) y solo las filas que cambian (cada fila cuesta ~0,15 ms del canal de configuracion).
static uint8_t  vk_rows[8];                   // lo que la FPGA tiene ahora
static uint8_t  vk_src[VK_NSRC][8];           // lo que pide cada fuente
static uint32_t vk_src_t[VK_NSRC];            // cuando lo puso cada fuente por ultima vez
static const uint16_t vk_src_timeout[VK_NSRC] = { 1500, 300, 300 };   // web (como antes), teclado BLE, gamepad

static void vkeys_send_row(uint8_t r){
  uint8_t v = ((vk_rows[r] & 31) << 3) | (r & 7);   // la fila en los 3 bits bajos, las columnas encima
  send_cmd_code(cfgcmd_KEYS);
  for (int j = 0; j < 8; j++) sendBit(bitRead(v, j));
  rst_config();
}

// Manda a la FPGA las filas cuya union ha cambiado. Las filas se escriben de una en una (~0,15 ms cada una) y el ZX81 puede leer el teclado
// entre dos escrituras: para que nunca vea la tecla sin su SHIFT (P en vez de "), al pulsar SHIFT (fila 0, bit 0) la fila 0 va la PRIMERA y al
// soltarlo va la ULTIMA. Lo que puede verse entonces de paso es SHIFT solo, que la ROM ignora.
static void vkeys_update(void){
  uint8_t n[8];
  for (uint8_t r = 0; r < 8; r++) {
    n[r] = 0;
    for (uint8_t s = 0; s < VK_NSRC; s++) n[r] |= vk_src[s][r];
  }
  const bool shift_up = (vk_rows[0] & 1) && !(n[0] & 1);    // se suelta SHIFT: fila 0 al final
  for (uint8_t i = 0; i < 8; i++) {
    const uint8_t r = shift_up ? (uint8_t)((i + 1) & 7) : i; // 1..7 y luego 0, o 0..7
    if (n[r] != vk_rows[r]) { vk_rows[r] = n[r]; vkeys_send_row(r); }
  }
}

void vkeys_set_src(uint8_t src, const uint8_t* rows){
  if (src >= VK_NSRC) return;
  for (uint8_t r = 0; r < 8; r++) vk_src[src][r] = rows ? (rows[r] & 31) : 0;
  vk_src_t[src] = millis();
  vkeys_update();
}

void vkeys_set(const uint8_t* rows){ vkeys_set_src(VK_SRC_WEB, rows); }

void vkeys_clear(void){                       // al arrancar: la FPGA puede venir con algo pulsado
  memset(vk_src, 0, sizeof vk_src);
  for (uint8_t r = 0; r < 8; r++) { vk_rows[r] = 0; vkeys_send_row(r); }
}

void vkeys_poll(void){
  const uint32_t now = millis();
  bool changed = false;
  for (uint8_t s = 0; s < VK_NSRC; s++) {
    bool any = false;
    for (uint8_t r = 0; r < 8; r++) if (vk_src[s][r]) any = true;
    if (any && now - vk_src_t[s] > vk_src_timeout[s]) {   // la fuente ya no esta: que no le quede nada pulsado
      memset(vk_src[s], 0, 8);
      changed = true;
    }
  }
  if (changed) vkeys_update();
}

// ---- raton Bluetooth: la FPGA lo guarda (mouse_regs.v) y el Z80 lo lee por el puerto $3FEF, indice 20, sin esperas ----
// Dos paquetes del canal de configuracion (4 bits de orden + 27 / 25 de dato). Cada uno cuesta ~0,4 ms, asi que se manda solo lo que ha cambiado
// y como mucho cada 8 ms (125 Hz, mas de lo que da un raton BLE)
static void mouse_fpga_send(uint8_t cmd, uint32_t value, uint8_t nbits){
  send_cmd_code(cmd);
  for (uint8_t j = 0; j < nbits; j++) sendBit((value >> j) & 1);
  rst_config();
}

void mouse_fpga_poll(void){
  static uint32_t last_gen = 0xFFFFFFFFUL;   // distinto de cualquier gen: la primera vez siempre manda
  static uint32_t last_t = 0;
  static uint8_t  seq = 0;
  const MouseFpga m = mouse_fpga_state();
  if (m.gen == last_gen) return;
  const uint32_t now = millis();
  if (last_gen != 0xFFFFFFFFUL && now - last_t < 8) return;
  last_t = now;
  last_gen = m.gen;
  seq++;
  mouse_fpga_send(cfgcmd_MOUSE_A, (uint32_t)m.x | ((uint32_t)m.y << 8) | ((uint32_t)(m.buttons & 7) << 16) | ((uint32_t)m.wheel << 19), 27);
  mouse_fpga_send(cfgcmd_MOUSE_B, (uint32_t)m.rawx | ((uint32_t)m.rawy << 8) | ((uint32_t)seq << 16) | ((uint32_t)(m.connected ? 1 : 0) << 24), 25);
}

uint8_t keyb_coords[64][2] = {
	/* */{7,0},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},  //0..7
	/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},  //8..15
	/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*<*/{6,0},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/***/{0,0},  //16..23
	/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*-*/{8,8},/*0*/{4,0},/*1*/{3,0},/*2*/{3,1},/*3*/{3,2},  //24..31
	/*4*/{3,3},/*5*/{3,4},/*6*/{4,4},/*7*/{4,3},/*8*/{4,2},/*9*/{4,1},/*A*/{1,0},/*B*/{7,4},  //32..39
	/*C*/{0,3},/*D*/{1,2},/*E*/{2,2},/*F*/{1,3},/*G*/{1,4},/*H*/{6,4},/*I*/{5,2},/*J*/{6,3},  //40..47
	/*K*/{6,2},/*L*/{6,1},/*M*/{7,2},/*N*/{7,3},/*O*/{5,1},/*P*/{5,0},/*Q*/{2,0},/*R*/{2,3},  //48..55
	/*S*/{1,1},/*T*/{2,4},/*U*/{5,3},/*V*/{0,4},/*W*/{2,1},/*X*/{0,2},/*Y*/{5,4},/*Z*/{0,1}}; //56..63

bool check_joycfg(char* config){
    for (int i=0; i<5; i++){
      if ((config[i]>=64) || (keyb_coords[config[i]][0]>=8))
        return false;
    }
    return true;
}
  
  // UP DOWN LEFT RIGHT FIRE
bool send_joycfg(char* config){
  if (check_joycfg(config)){
    for (int i=0; i<5; i++){
      joy_cfg[i][0]=keyb_coords[config[i]][0];
      joy_cfg[i][1]=keyb_coords[config[i]][1];
      joy_codes[i]=(uint8_t)config[i];
    }
    send_joycfg();
    return true;
  } else return false;
}

// void send_debug_params(uint16_t pixel_cnt, uint16_t line_cnt){
//   rst_config();
//   send_cmd_code(3);
//   for (int j=0;j<9;j++)
//     sendBit(bitRead(pixel_cnt,j));
//   for (int j=0;j<9;j++)
//     sendBit(bitRead(line_cnt,j));
//   rst_config();
// }


void send_config(void){
  // start with a reset config
  rst_config();

  send_joycfg();
  vkeys_clear();
}

void write_LATCH_O(uint8_t d){
  ioLatch->ODR = d;
  // digitalWrite(LE_IL,HIGH);  
}

uint8_t read_LATCH_B(void){
  digitalWrite(nOE_OL,LOW);
  return ioLatch ->IDR >>8;
}

void idle_tasks(){
  vkeys_poll();
  mouse_fpga_poll();
  if (playing_wav){ 
    if (load_wav_buffer_pending >= 0) load_wav_buffer(load_wav_buffer_pending);
  }
  
  if (playing_VGM) {
    if ((millis() >= ti_VGM))  {
      troggle_SDLed();
      read_next_VGM_command();
    } // else waiting.......
  }

  if (playing_PEG) {
    exec_PEG();
  }
}


void set_clock(bool c){
  comm_clk = c;
  digitalWrite(CTRL_CLK, comm_clk);
}

void reset_commands(){
  command_active = CMD_IDLE;
  data_ready = false;
}

void ToggleClock()
{
  set_clock(!comm_clk);
}

uint8_t GetByteFromZ80()
{
  do /*nothing*/; while (!digitalRead(GET_DATA_REG));
  digitalWrite(RST_DATA_REG, LOW);
  lapse;
  digitalWrite(RST_DATA_REG, HIGH);
  return read_LATCH_B();
}

void SendByteToZ80(uint8_t byte)
{
  write_LATCH_O(byte);
  ToggleClock();
  do /*nothing*/; while (!digitalRead(GET_DATA_REG));
  digitalWrite(RST_DATA_REG, LOW);
  lapse;
  digitalWrite(RST_DATA_REG, HIGH);
  delayMicroseconds(10);
//  delay(1);
}

uint8_t GetByteFromZ80_IT()
{
  do /*nothing*/idle_tasks(); while (!digitalRead(GET_DATA_REG));
  digitalWrite(RST_DATA_REG, LOW);
  lapse;
  digitalWrite(RST_DATA_REG, HIGH);
  return read_LATCH_B();
}

void SendByteToZ80_IT(uint8_t byte)
{
  write_LATCH_O(byte);
  ToggleClock();
  do /*nothing*/idle_tasks(); while (!digitalRead(GET_DATA_REG));
  digitalWrite(RST_DATA_REG, LOW);
  lapse;
  digitalWrite(RST_DATA_REG, HIGH);
}


void _rst_ctrl_reg(uint8_t status) {
  rst_ctrl_reg=status;
  digitalWrite(RST_CTRL_REG, status);
}
  
void _rst_data_reg(uint8_t status) {
  rst_data_reg=status;
  digitalWrite(RST_DATA_REG, status);
}

void get_ctrl_reg(void){
   _rst_ctrl_reg(LOW);
  reset_commands();
  // Los handles de acceso aleatorio (CP/M) NO se cierran aqui - esto es una
  // ISR, y cerrar ficheros toca la SD/SPI. Si esta interrupcion salta
  // mientras el loop() esta a mitad de OTRA operacion SD (p.ej. el
  // manejador WiFi leyendo/escribiendo la tarjeta), las dos transacciones
  // SPI se pisan y corrompen. Se difiere al loop() principal via el flag
  // reseted, igual que ya se hace con Sfile/Dfile/dir/TmpFile.
  reseted = true;
  initialised = false;
  Serial.println("RESET");
  delay(10);
  _rst_ctrl_reg(HIGH);
  ToggleClock();
  // GPIOR0 |= 2; // software reset
  // noInterrupts();
  // jmpfar();
  //__asm("sei\n%~jmp %x0" :: "i" (jmpfar));
}

void get_data_reg(void){
  data_in = read_LATCH_B();
  _rst_data_reg(LOW);
  data_ready = true;
 _rst_data_reg(HIGH);
  if (command_active==CMD_IDLE){
    command_active = data_in;
  }
}

void read_data(){
//  if (digitalRead(GET_CTRL_REG)) {get_ctrl_reg();}
  if (digitalRead(GET_DATA_REG)) {get_data_reg();}
}
