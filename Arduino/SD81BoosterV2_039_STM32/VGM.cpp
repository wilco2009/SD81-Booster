#include <SdFat.h>
#include "VGM.h"
#include "GLOBALS.h"
#include "dac_control.h"
#include "ay_emulator.h"

uint32_t ti_VGM = 0;
bool playing_VGM = false;
uint8_t VGM_mode = 0;
SdFile VGMFile;
uint8_t retries = 0;
uint32_t vgm_data_start = 0x100;  // fallback if the header field can't be read
uint32_t vgm_loop_start = 0x100;  // donde vuelve en modo bucle: offset de bucle de la cabecera (0x1C) o, si no hay, el inicio de los datos
char vgm_path[MAX_FILENAME_LEN] = "";   // el VGM abierto (para los snapshots)
static uint32_t vgm_due_ms = 0;         // plazo de la siguiente orden (ver vgm_wait_samples); 0 = al abrir, para resincronizar
static uint32_t vgm_due_frac = 0;       // resto, en milesimas de muestra


uint8_t openVGM(char* s){
  char id [5];
  int16_t result;
  uint8_t offbuf[4];
  uint32_t dataOffsetRel;

  retries = 0;
  ti_VGM = 0;
  vgm_due_ms = 0;                         // la primera espera se sincroniza con el reloj
  vgm_due_frac = 0;
  log_3("OPEN VGM %s", s);
  if (VGMFile.isOpen()) VGMFile.close();

  vgm_path[0] = 0;
  if (!VGMFile.open(s))
    return 1;
  strncpy(vgm_path, s, MAX_FILENAME_LEN - 1);
  vgm_path[MAX_FILENAME_LEN - 1] = 0;
  log_3("succesfull,0");

  result = VGMFile.read(id, 4);
  id[4] = 0;
  if ((result != 4) || (strcmp(id, "Vgm ")!=0)){
    VGMFile.close();
    log_3("id %s not recognized", id);
    return 11;
  }

  // VGM data offset: 4-byte little-endian field at absolute offset 0x34,
  // relative to itself (real spec, not a fixed header size). Not every
  // export tool pads the header to the same length, so this must be read
  // from the file instead of assumed; a wrong guess desyncs every command
  // that follows until the parser stumbles back onto a real boundary.
  VGMFile.seekSet(0x34);
  if (VGMFile.read(offbuf, 4) == 4) {
    dataOffsetRel = (uint32_t)offbuf[0] | ((uint32_t)offbuf[1]<<8) |
                    ((uint32_t)offbuf[2]<<16) | ((uint32_t)offbuf[3]<<24);
  } else {
    dataOffsetRel = 0;
  }
  vgm_data_start = dataOffsetRel ? (0x34 + dataOffsetRel) : 0x40;
  // Loop offset (VGM spec): 4 bytes at 0x1C, relative to itself; 0 = no loop point, loop from the start of the data.
  vgm_loop_start = vgm_data_start;
  VGMFile.seekSet(0x1C);
  if (VGMFile.read(offbuf, 4) == 4) {
    uint32_t loopRel = (uint32_t)offbuf[0] | ((uint32_t)offbuf[1]<<8) |
                       ((uint32_t)offbuf[2]<<16) | ((uint32_t)offbuf[3]<<24);
    if (loopRel && (0x1C + loopRel) >= vgm_data_start)
      vgm_loop_start = 0x1C + loopRel;
  }
  VGMFile.seekSet(vgm_data_start); // skip header
  log_3("skiping header, data at %lu, loop at %lu", vgm_data_start, vgm_loop_start);
  //DAC_Init(DAC_AY);

  return 0;
}

void stopVGM(){
  VGMFile.seekSet(0);
}

// Plazo de la siguiente orden. Antes era millis()+espera: se contaba desde el momento en que se procesaba, no desde el plazo anterior,
// y cada retraso del bucle (un comando del Z80, una trama del ESP32, la SD) se acumulaba: la musica iba mas lenta cuanto mas
// ocupado estaba el STM32. Ahora el plazo avanza exactamente `samples` muestras (a 44100/s, con el resto fraccionario) desde el
// anterior: un retraso se recupera en las siguientes ordenes. Si el retraso pasa de 100 ms (pausa, SD lenta, empezar de cero) no
// se intenta recuperar a rafagas: se vuelve a sincronizar con el reloj.

static void vgm_wait_samples(uint32_t samples){
  uint32_t now = millis();
  if ((int32_t)(now - vgm_due_ms) > 100) { vgm_due_ms = now; vgm_due_frac = 0; }
  uint32_t t = samples * 1000 + vgm_due_frac;       // samples <= 65535: cabe en 32 bits
  vgm_due_ms += t / 44100;
  vgm_due_frac = t % 44100;
  ti_VGM = vgm_due_ms;
}

void read_next_VGM_command(){
  int16_t result;
  uint16_t samples;
  uint8_t reg;
  uint8_t val;


  result = VGMFile.read();

  if (result >=0) retries = 0;
  
  log_3("VGM command %02X", result);

  if ((result >= 0x66) && (result <= 0x95)){  // 0 byte
    
  }

  if (((result >= 0x30) && (result <= 0x3F)) || (result == 0x4f) || (result == 0x50)){ // 1 byte
    
  }

  if (((result >= 0x40) && (result <= 0x4E)) || ((result >= 0x51) && (result <= 0x5F)) || ((result >= 0B0) && (result <= 0xBF)) || ((result >= 0xA1) && (result <= 0xAF))){ // 2 bytes
    
  }

  if (((result >= 0xC0) && (result <= 0xDF))){ // 3 bytes
    
  }

  if ((result >= 0xE0) && (result <= 0xEF)){ // 4 bytes
    
  }

  uint32_t ti;
  switch (result) {
    
    case 0x61:              // Wait n samples, n can range from 0 to 65535 (approx 1.49 seconds). Longer pauses than this are represented by multiple wait commands. (44100samp/s)
      samples = VGMFile.read()+256*VGMFile.read();
      ti = (uint32_t) samples*1000/44100;
      vgm_wait_samples(samples);
      log_2("WAIT %lu ms samples=%u", ti,samples);
     
      break;
    case 0x62:             // wait 735 samples (60th of a second), a shortcut for 0x61 0xdf 0x02
      vgm_wait_samples(735);
      log_2("WAIT 17 ms");
      break;
    case 0x63:             // wait 882 samples (50th of a second), a shortcut for 0x61 0x72 0x03
      vgm_wait_samples(882);
      log_2("WAIT 20 ms");
      break;
    case 0xA0:             // AY8910, write value dd to register aa
      result = VGMFile.read();
      if (result >= 0) {
        reg = result;
        result = VGMFile.read();
        if (result >= 0){ 
          val = result;
          log_2("REG %hu = %hu", reg, val);
          ay_registers[reg] = val;
          ay_emulator_apply_register_changes();
          // AY_SetReg(reg, val);
        } else 
          log_0("Error reading value");
      } else
        log_0("Error reading register");
      if (result < 0) {
        retries++;
        if (retries > 10){
          VGMFile.close();
          playing_VGM = false;
          ay_registers[R_AMPLITUDE_A] = 0;
          ay_registers[R_AMPLITUDE_B] = 0;
          ay_registers[R_AMPLITUDE_C] = 0;
          ay_emulator_apply_register_changes();
          // AY_SetReg(R_AMPLITUDE_A,0);
          // AY_SetReg(R_AMPLITUDE_B,0);
          // AY_SetReg(R_AMPLITUDE_C,0);
 
          //init_AY_registers();
        }
      }
      break;
    case -1:
      if (VGM_mode == 1) VGMFile.seekSet(vgm_loop_start); // repeat again (from the loop point)
      else {
        log_0("Error reading command");
        if (result < 0) {
          retries++;
          if (retries > 10){
            VGMFile.close();
            playing_VGM = false; 
            ay_registers[R_AMPLITUDE_A] = 0;
            ay_registers[R_AMPLITUDE_B] = 0;
            ay_registers[R_AMPLITUDE_C] = 0;
            ay_emulator_apply_register_changes();
            // AY_SetReg(R_AMPLITUDE_A,0);
            // AY_SetReg(R_AMPLITUDE_B,0);
            // AY_SetReg(R_AMPLITUDE_C,0);
            //init_AY_registers();
          }
        }
      } 
      break;
  }
}
