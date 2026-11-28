#ifndef COMMS_H
#define COMMS_H
#include <stdint.h>

#define CMD_BITS 4

void write_LATCH_O(uint8_t d);
uint8_t read_LATCH_B(void);
void idle_tasks();
void set_clock(bool c);
void reset_commands();
void ToggleClock();
uint8_t GetByteFromZ80();
void SendByteToZ80(uint8_t byte);
uint8_t GetByteFromZ80_IT();
void SendByteToZ80_IT(uint8_t byte);
void _rst_ctrl_reg(uint8_t status);
void _rst_data_reg(uint8_t status);
void get_ctrl_reg(void);
void get_data_reg(void);
void read_data();
void jmpfar();

#define cfgcmd_JOYSTICK   0
#define cfgcmd_MC45       1
#define cfgcmd_MODE48K    2
#define cfgcmd_QSEN       3
#define cfgcmd_FULLPAG    4
#define cfgcmd_128CHARS   5
#define cfgcmd_256CHARS   6
#define cfgcmd_ROMLOCK    7
#define cfgcmd_DBGPAUSE   8   // depurador: pausa (la FPGA reacciona al cambio)
#define cfgcmd_DBGLOADED  9   // depurador: monitor cargado en la pagina 63 (y armado)
#define cfgcmd_DBGPOKE    10  // depurador: el monitor escribe como el programa (POKEs y BRAM)
#define cfgcmd_DBGDIRTY   11  // depurador: borrar las paginas escritas (1 y despues 0)
#define cfgcmd_DBGTRACE   12  // depurador: la traza de la FPGA (historial, sim_int 0.13)
#define cfgcmd_KEYS       13  // teclado virtual: una fila de la matriz (vkeys.v), 3 bits de fila y 5 de columnas
#define cfgcmd_MOUSE_A    14  // raton: x, y, botones, rueda (mouse_regs.v; el Z80 lo lee por el indice 20 de $3FEF)
#define cfgcmd_MOUSE_B    15  // raton: rawx, rawy, seq, conectado


void send_debug_params(uint16_t pixel_cnt, uint16_t line_cnt);
void send_config(void);
bool send_joycfg(char* config);// UP DOWN LEFT RIGHT FIRE
void send_bit_config(uint8_t command, uint8_t value);
// Teclado virtual: la matriz de 8 filas x 5 columnas que se "pulsa" desde fuera. Hay una matriz por fuente y a la FPGA va la union (OR);
// solo se manda lo que cambia. Cada fuente se suelta sola si no se refresca en su plazo: web 1,5 s, teclado BLE 300 ms, gamepad 300 ms.
enum { VK_SRC_WEB = 0, VK_SRC_KEYB = 1, VK_SRC_PAD = 2, VK_NSRC = 3 };
void vkeys_set_src(uint8_t src, const uint8_t* rows);   // rows = NULL: la fuente lo suelta todo
void vkeys_set(const uint8_t* rows);                    // la web del depurador (CMD_DBG_KEYS) = vkeys_set_src(VK_SRC_WEB, rows)
void vkeys_poll(void);
void vkeys_clear(void);
// Raton: si ha cambiado algo (MOUSE.cpp), lo manda a la FPGA (como mucho cada 8 ms). Se llama desde idle_tasks()
void mouse_fpga_poll(void);
void rst_config(void);
uint8_t cfg_value(uint8_t command);   // ultimo valor mandado con send_bit_config

const int OUTPUT_LATCH[] = {PD0, PD1, PD2, PD3, PD4, PD5, PD6, PD7}; 
const int INPUT_LATCH[] = {PD8, PD9, PD10, PD11, PD12, PD13, PD14, PD15}; 

extern uint8_t joy_cfg[5][2];
extern uint8_t joy_codes[5];          // las teclas de LOAD *JOY como caracteres ZX81 (UP DOWN LEFT RIGHT FIRE; 0 = ESPACIO)

#endif