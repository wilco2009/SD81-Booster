#include "COMMANDS.h"
#include <stdint.h>
#include <SdFat.h>
#include <EEPROM.h>
#include "GLOBALS.h"
#include "SD_handle.h"
#include "T81.h"
#include "COMMS.h"
#include "ay_emulator.h"
#include "play_command_parser.h"
#include "voice_synthesizer.h"
#include "transfer.h"
#include "MEM.h"
#include "WILDCARD.h"
#include "VGM.h"
#include "PEG.h"
#include "WAV.h"
#include "VBAT.h"
#include "RTC.h"
#include "WIFI_HANDLER.h"
#include "B81.h"
#include "BMP.h"
#include "JPG.h"
#include "DEBUGGER.h"
#include "LATSTATS.h"
#include "MOUSE.h"
#include "PAD.h"
#include "JOYCFG.h"

#define GET_NEXT_CHAR 13

char param2[MAX_PARAM_LEN];
char param3[MAX_PARAM_LEN];

// COMMAND = 0 OK
void cmd_nop(void){
  ToggleClock();
  command_active = CMD_IDLE;
  reset_commands();
}

// COMMAND = 1 OK
void cmd_ver(void){
//  ToggleClock();
  SendByteToZ80(VERSION);
  ToggleClock();
  reset_commands();
}

// COMMAND = 0x1F (31) - FPGA bitstream version (see fpgaVersion, read once
// at boot from the config flash marker, GLOBALS.cpp / SD81BoosterV2_039_STM32.ino)
void cmd_get_fpga_version(void){
  SendByteToZ80(fpgaVersion);
  ToggleClock();
  reset_commands();
}

// COMMAND = 2 OK
void cmd_pwd(void){
uint8_t c;
  check_SD();
  set_SDLed(LED_ON);
  ToggleClock();
  
  for (int i=0; current_dir[i]!=0;i++){
    c = GetByteFromZ80_IT();    // GET_CHAR
    if (c!=GET_NEXT_CHAR){
      command_active = c;
      return;
    }
    SendByteToZ80(asc_to_asc81[current_dir[i]]); 
    ToggleClock();       // finish command
  }
  c = GetByteFromZ80_IT();    // GET_CHAR
  if (c!=GET_NEXT_CHAR){
    command_active = c;
    return;
  }
  SendByteToZ80(EOT); // EOT...
  SendByteToZ80(0x00); // ... and Status
  ToggleClock();       // Final clock toggle
  reset_commands();
}

// COMMAND = 3 OK
void cmd_cd(void){
char ss[MAX_FILENAME_LEN];
uint8_t error_code;
char file_name[MAX_FILENAME_LEN];
  T81_dir = false;
  error_code = 0;

  check_SD();
  
  set_SDLed(LED_ON);
  ToggleClock();
  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;

  if (params[0]!='/'){
    complete_dir(tmp,current_dir);
    strcpy(tmp,current_dir);
    strcat(tmp,params);
  } else {
    strcpy(tmp,params);
  }
  complete_dir(ss,tmp);
  if (dir.isOpen()) dir.close();
  for (int i = 0; i<10; i++){
    if (!dir.open(ss)) log_0("error openning %s",ss);
    else break;
    delay(10);
  }
  if (!dir.isOpen()){
    log_0("dir \"%s\" does not exists\r",ss);
    error_code = 1;
    strcpy(ss,current_dir);
  } else if (!dir.isDir()){
    if (ss[strlen(ss)-1]=='/') ss[strlen(ss)-1] = 0;
    char* ext = get_filename_ext(ss);
    upStr(ext);
    if (strcmp(ext,"T81")==0){
      strcat(ss,"/");
      T81_dir = true;
      error_code = 0;
      strcpy(current_dir,ss);
    } else {
      log_0("\"%s\" is not a dir\r",ss);
      error_code = 2;
    }
  } else {
    sprintf_P(tmp,PSTR("current dir = \"%s\"\r"), ss);
    strcpy(current_dir,ss);
  }
    if (dir.isOpen()) dir.close();
  SendByteToZ80(error_code);  // ... and Status
  reset_commands();           // antes del ToggleClock final: ver comentario
                               // en cmd_opendir2 sobre la ventana de carrera
  ToggleClock();               // Final clock toggle
}

// COMMAND = 4 OK
void cmd_del(){
uint8_t error_code;
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
  set_SDLed(LED_ON);
  ToggleClock();
  //GET PARAMS
  check_SD();
  uint8_t param_len = GetByteFromZ80_IT();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;

  if (T81_dir){
    error_code = 13; // forbiden operation
  } else {
    // Ruta absoluta o relativa al directorio actual, igual que en el resto
    // de comandos de fichero (antes siempre se anteponia el directorio
    // actual, y LOAD *DEL "/..." no encontraba nunca el fichero).
    if (params[0]!='/'){
      complete_dir(s,current_dir);
      strcat(s,params);
    } else {
      strcpy(s,params);
    }
    error_code = 0;

    if (!sd.exists(s))
      error_code = 1;
    else if (!sd.remove(s)) 
      error_code = 3;
  }
    
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 5 OK
void cmd_mkdir(){
uint8_t error_code;
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
  set_SDLed(LED_ON);
  check_SD();
  error_code = 0;
  ToggleClock();

  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;

  if (T81_dir){
    error_code = 13; // forbiden operation
  } else {
    if (params[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,params);
    } else {
      strcpy(tmp,params);
    }
    complete_dir(s,tmp);
    
    if (sd.exists(s))
      error_code = 4;
    else if (!sd.mkdir(s)){
      log_0("can not create dir \"%s\"\r",s);
      error_code = 3;
    }
  }
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 6 OK
void cmd_rmdir(){
uint8_t error_code;
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
  check_SD();
  set_SDLed(LED_ON);
  error_code = 0;
  ToggleClock();

  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;

  if (T81_dir){
    error_code = 13; // forbiden operation
  } else {
    if (params[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,params);
    } else {
      strcpy(tmp,params);
    }
    complete_dir(s,tmp);
    if (!sd.exists(s))
      error_code = 1;
    else {
      if (!sd.rmdir(s)){
        sprintf_P(tmp,PSTR("can not remove dir\r"), s);
        error_code = 3;
      }
      if (Sfile.open(s)){
        if (!Sfile.isDir()) error_code = 2;
        Sfile.close();    
      }
    } 
  }
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 7 OK
void cmd_move(){
uint8_t error_code;
char s[MAX_FILENAME_LEN];
char param2[MAX_PARAM_LEN];
char file_name[MAX_FILENAME_LEN];
  check_SD();
  set_SDLed(LED_ON);
  error_code = 0;
  ToggleClock();

  //GET PARAMS (first param)
  uint8_t param_len = GetByteFromZ80_IT();
  byte ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;
  // Serial.print("PARAM1=");Serial.println(params);


  ToggleClock();
  //GET PARAMS (second param)
  param_len = GetByteFromZ80_IT();
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    param2[i] = (char) asc81_to_ascii[ch];
  }
  param2[param_len] = 0;
  if (T81_dir){
    error_code = 13; // forbiden operation
  } else {
    if (params[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,params);
    } else {
      strcpy(tmp,params);
    }
    complete_dir(params,tmp);
    
    if (param2[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,param2);
    } else {
      strcpy(tmp,param2);
    }
    complete_dir(param2,tmp);
    if (!sd.exists(params))
      error_code = 1;
    else if (sd.exists(param2))
      error_code = 4;
    else if (!sd.rename(params,param2)){
      sprintf_P(tmp,PSTR("can not rename file %s to %s"),params,param2);
      log_0("can not rename file %s to %s",params,param2);
      error_code = 3;
    }
  }
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 8  OK
void cmd_copy(){
uint8_t error_code;
char s[MAX_FILENAME_LEN];
char param2[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
uint32_t result;
  set_SDLed(LED_ON);
  error_code = 0;

  check_SD();
  ToggleClock();
  sd.remove("SERIAL.P");

  //GET PARAMS (first param)
  uint8_t param_len = GetByteFromZ80_IT();
  byte ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;
  
  check_serial();
  
  ToggleClock();
  //GET PARAMS (second param)
  param_len = GetByteFromZ80_IT();
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    param2[i] = (char) asc81_to_ascii[ch];
  }
  param2[param_len] = 0;
  if (T81_dir){
    error_code = 13; // forbiden operation
  } else {
    if (params[0]!='/'){   // bug: comparaba param2[0] (el destino) al
                            // completar la ruta del ORIGEN (params);
                            // ver cmd_move, que si compara el campo que
                            // le corresponde a cada mitad
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,params);
    } else {
      strcpy(tmp,params);
    }
    complete_dir(params,tmp);

    if (param2[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,param2);
    } else {
      strcpy(tmp,param2);
    }
    complete_dir(param2,tmp);
    uint32_t i;
    boolean opened = Sfile.open(params,O_READ);
    i = Sfile.fileSize();
    if (i>(2000000)) {
      log_2("file too large: %s (%lu)",params,i);
      error_code = 5;
    } else if (!opened) {
      log_2("can not open %s",params);
      error_code = 1;
    } else if (!Dfile.open(param2,O_CREAT|O_WRITE|O_TRUNC)) {
      log_2("can not create %s", param2);
      error_code = 6;
    } else {
      i = 0;
      do {
        set_SDLed((millis() % 64)>32);
        result = Sfile.read(copy_buffer,BUFFSIZE);
        int error = Dfile.write(copy_buffer,result);
        if (error < 0) error_code = 7;
        i+=BUFFSIZE;
      } while (result==BUFFSIZE);
    }
    Sfile.close();
    Dfile.close();
  }
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// Lector de Sfile (ya abierto) para el conversor de .B81
class SdB81Reader : public B81Reader {
public:
  int getByte() override {
    if (pos >= len) {
      set_SDLed((millis() % 64)>32);
      int n = Sfile.read(copy_buffer,BUFFSIZE);
      pos = 0;
      len = n > 0 ? n : 0;
      if (len == 0) return -1;
    }
    return copy_buffer[pos++];
  }
  bool rewind() override {
    pos = len = 0;
    return Sfile.seekSet(0);
  }
private:
  int pos = 0, len = 0;
};

#define B81_ERR_FILE "/MAN/B81ERR.TXT"

// LOAD "PROG.B81": convierte el listado a .P en memoria y lo envia como si
// fuera un .P. Si no se puede, longitud 0 y estado 10 (informe P); el
// detalle queda en /MAN/B81ERR.TXT, que se ve con LOAD THEN PRINT "*B81ERR".
static void load_B81(const char* path){
  uint8_t error_code = 0;
  uint16_t n = 0;
  B81Error err;

  uint8_t* pbuf = (uint8_t*)malloc(B81_MAX_P);
  if (pbuf) {
    SdB81Reader rd;
    uint32_t st = millis();
    n = b81_to_p(rd, pbuf, err);
    log_0("B81 %s: %u bytes, %lu ms", path, n, millis() - st);
  } else {
    memset(&err, 0, sizeof(err));
    err.basicLine = -1;
    strcpy(err.msg, "OUT OF MEMORY");
  }
  Sfile.close();

  if (n) {
    if (sd.exists(B81_ERR_FILE)) sd.remove(B81_ERR_FILE);
    SendByteToZ80(n & 0xff);
    SendByteToZ80((n >> 8) & 0xff);
    for (uint16_t i=0; i<n; i++){
      set_SDLed((millis() % 64)>32);
      SendByteToZ80(pbuf[i]);
    }
  } else {
    log_0("B81 error: %s (line %d)", err.msg, err.fileLine);
    if (Dfile.open(B81_ERR_FILE, O_CREAT|O_WRITE|O_TRUNC)) {
      Dfile.print("LOAD ERROR IN B81 FILE\n");
      Dfile.print(path);
      Dfile.print("\n");
      if (err.fileLine) {
        Dfile.print("TEXT LINE ");
        Dfile.print(err.fileLine);
        if (err.basicLine >= 0) {
          Dfile.print(", BASIC LINE ");
          Dfile.print(err.basicLine);
        }
        Dfile.print("\n");
      }
      Dfile.print(err.msg);
      Dfile.print("\n");
      if (err.text[0]) {
        Dfile.print(err.text);
        Dfile.print("\n");
      }
      Dfile.close();
    }
    SendByteToZ80(0);
    SendByteToZ80(0);
    error_code = 10;
  }
  free(pbuf);

  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 9
void cmd_load(){
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
uint32_t result;
uint8_t error_code;
uint32_t i;
uint32_t fsize;
uint32_t fsize2;

  uint32_t st = millis();
  set_SDLed(LED_ON);

  check_SD();
  error_code = 0;
//  log_0("1");
  ToggleClock();
//  log_0("2");

  //GET PARAMS
  param_len = GetByteFromZ80();
//  log_0("len=%hu",param_len);
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80() & 0b01111111;
    params[i] = (char) asc81_to_ascii[ch];
    delay(10);
//    Serial.print(params[i]); Serial.println((byte) ch);
  }
  params[param_len] = 0;
//  log_0("4");

  // char* ext = get_filename_ext(params);
  // upStr(ext);
  // if (strcmp(ext,"WAV")==0) {        // WAV FILE
  //   // send file len = 0
  //   Sfile.close();
  //   if (params[0]==0x7c){
  //     log_0("stop wav player", tmp);
  //     playing_wav = false;
  //   } else if (params[0]==0x7e){
  //     log_0("continue wav player", tmp);
  //     playing_wav = true;
  //   } else {
  //     log_0("playing %s", tmp);
  //     playWavFile(tmp);
  //   }
  //   SendByteToZ80(0);
  //   SendByteToZ80(0);
  //   SendByteToZ80(error_code);  // ... and Status
  //   ToggleClock();              // Final clock toggle
  //   reset_commands();
  //   return;
  // }
  if (sd.exists("SERIAL.P")) sd.remove("SERIAL.P");

  check_serial();  
  
  if (param_len==0) {
    sprintf_P(params,PSTR("%s%03d"),params,file_counter);
    file_counter++;
  } else {
    file_counter = 0;
  }
  dbg_note_loaded(params);                  // nombre de los snapshots

  if (T81_dir){   // T81 dir
    uint32_t fpos;
    uint16_t fsize;
    
    getT81File(params, &fpos, &fsize);
    // log_1("1");
    // log_1("1. NAME= %s, POS=%lu, SIZE=%u",params,fpos,fsize);
    if (fsize == 0){
      sprintf_P(tmp,PSTR("%s.P"),params);
      getT81File(params, &fpos, &fsize);
//      log_1("2. NAME= %s, POS=%lu, SIZE=%u",params,fpos,fsize);
    }
    if (fsize == 0){
        error_code = 1;
      log_0("can't open load file");
      // send file length = 0
      SendByteToZ80(0);
      SendByteToZ80(0);
    } else {
//      Sfile.open(current_dir);
      for (int i = 0; i<10; i++){
        if (!Sfile.open(current_dir)) log_0("error openning %s",current_dir);
        else break;
        delay(10);
      }
      i = 0;
      if (Sfile.isOpen()){
        Sfile.seekSet(fpos);
        log_1("sending file");
        // send file length
        SendByteToZ80(fsize & 0xff);
        SendByteToZ80((fsize >> 8) & 0xff);
        do {
          set_SDLed((millis() % 64)>32);
          result = Sfile.read(copy_buffer,BUFFSIZE);
          for (uint16_t j=0; j<result; j++){
            SendByteToZ80(copy_buffer[j]); 
            i++;
            if (i>=fsize) break;
          }
        } while ((i < fsize) && (result==BUFFSIZE));
      }
      if (i<fsize) {
        log_1("sending file");
        error_code = 8;
        for (; i<fsize;i++){
          SendByteToZ80(0);
        }
      }
      log_0("CLOSE");
      Sfile.close();
    }
  } else {      // normal dir
  
    if (params[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,params);
    } else {
      strcpy(tmp,params);
    }
    remove_dotdirs(tmp);    // SdFat no resuelve "..": LOAD "../SCUMM.BIN"
    if (!sd.exists(tmp)) {
      log_0("file %s does not exist.\n\r",tmp);
      strcat(tmp,".P");
      log_0("trying with %s. \n\r",tmp);
    }
  
    //Sfile.open(tmp,O_READ);
    for (int i = 0; i<10; i++){
      if (!Sfile.open(tmp,O_READ)) log_0("error openning %s",tmp);
      else break;
      delay(10);
    }
    boolean opened = Sfile.isOpen();
    fsize = Sfile.fileSize();
    Sfile.seekSet(0);
    if (!opened || (fsize == 0)) {
      log_0("can't open load file");
      // send file length = 0
      SendByteToZ80(0);
      SendByteToZ80(0);
      error_code = 1;
      if (fsize>65535) error_code = 5;
    } else {
      char* ext = get_filename_ext(tmp);
      upStr(ext);
      log_2("sending file %s", tmp);
  
      if (strcmp(ext,"WAV")==0) {        // WAV FILE
        // send file len = 0
        Sfile.close();
        log_0("playing %s", tmp);
        playWavFile(tmp);
        SendByteToZ80(0);
        SendByteToZ80(0);
        SendByteToZ80(error_code);  // ... and Status
        ToggleClock();              // Final clock toggle
        reset_commands();
        return;
      }
      if (strcmp(ext,"B81")==0) {        // BASIC en texto: se convierte a .P
        load_B81(tmp);
        return;
      }
      result = Sfile.read(copy_buffer,BUFFSIZE);
      
      if ((strcmp(ext,"P")==0) || (ext[0]==0)){
        fsize2=copy_buffer[11]+256*copy_buffer[12]-16393;
        Sfile.seekSet(0);
      } else if (strcmp(ext,"81")==0){
        fsize2=copy_buffer[11]+256*copy_buffer[12]-16393;
        Sfile.seekSet(0);
      } else if (strcmp(ext,"P81")==0){
        int i;      
        for (i=0; copy_buffer[i]<80;i++); // skip fname
        i++;                              // skip last fname char
        fsize2=copy_buffer[i+11]+256*copy_buffer[i+12]-16393;
        log_1("i=%d size=%d",i,fsize2);
        Sfile.seekSet(i);
      } else if (strcmp(ext,"ROM")==0){
          digitalWrite(Z80_RESET, LOW);
          digitalWrite(FPGA_RESET, LOW);
          delay(1);
          Sfile.close();
          enableMem();
          log_1("1. NAME= %s",params);
          int status = load_ROM(tmp);
          if (status == -1) LED_error(clORANGE);
          else if (status == -2) LED_error(clBLUE);
          disableMem();
          _rst_ctrl_reg(HIGH);
          _rst_data_reg(HIGH);
          reseted = true;
          delay(1);
          digitalWrite(FPGA_RESET, HIGH);
          delay(10);
          digitalWrite(Z80_RESET, HIGH);
          reset_commands();
          return;
      } else {
        fsize2 = fsize;
        Sfile.seekSet(0);
      }
      log_0("fsize2=%u",fsize2);
      // send file length
      SendByteToZ80(fsize2 & 0xff);
      SendByteToZ80((fsize2 >> 8) & 0xff);
      i = 0;
      do {
        set_SDLed((millis() % 64)>32);
        result = Sfile.read(copy_buffer,BUFFSIZE);
        for (uint16_t j=0; j<result; j++){
          SendByteToZ80(copy_buffer[j]); 
          i++;
          if (i>=fsize2) break;
        }
      } while ((i < fsize2) && (result==BUFFSIZE));
    }
    if (i<fsize2) {
      log_0("i=%lu",i);
      error_code = 8;
      for (; i<fsize2;i++){
        SendByteToZ80(0);
      }
    }
    Sfile.close();
  }
  log_0("status=%hu",error_code);
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 10
void cmd_save(){
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
uint32_t result;
uint16_t block_size;
uint8_t error_code;

  set_SDLed(LED_ON);
  error_code = 0;
  check_SD();
  ToggleClock();

  //GET PARAMS
  uint8_t param_len = GetByteFromZ80();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;
  if (T81_dir){
    error_code = 13; // forbiden operation
  } else {
  
    if (params[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,params);
    } else {
      strcpy(tmp,params);
    }
    remove_dotdirs(tmp);

    boolean opened = Sfile.open(tmp,O_CREAT|O_WRITE|O_TRUNC);
  
    // read file length
    ToggleClock();
    uint8_t l = GetByteFromZ80();
    ToggleClock();
    uint8_t h = GetByteFromZ80();
    uint16_t proglen = h*256+l;
  
    Sfile.seekSet(0);
    if (!opened) {                 // 0 bytes es valido: fichero vacio
      log_0("can't save file");
      error_code = 1;
    };
    log_2("saving file");
    uint32_t i = 0;
    do {
      if (proglen-i > BUFFSIZE) block_size = BUFFSIZE;
      else block_size = proglen-i;
      set_SDLed((millis() % 64)>32);
      for (uint16_t j=0; j<block_size; j++){  
        ToggleClock();
        copy_buffer[j] = GetByteFromZ80();
     }
      if (error_code == 0){
        result = Sfile.write(copy_buffer,block_size);
        if (result < block_size) error_code = 7;
      }
      i+=BUFFSIZE;
    } while (i<proglen);
    Sfile.close();
  }
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

void cmd_type(){
  uint8_t error_code = 0;

  char s[MAX_FILENAME_LEN];
  char file_name[MAX_FILENAME_LEN];
  uint32_t result;
  uint32_t i;
  uint32_t fsize;
  char* spar;

  uint32_t st = millis();
  set_SDLed(LED_ON);

  check_SD();
  error_code = 0;
  ToggleClock();

  //GET PARAMS
  param_len = GetByteFromZ80();
  char ch;
  ToggleClock();
  for (uint8_t i=0; i<param_len; i++){
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
    ToggleClock();
    delay(1);
  }
  params[param_len] = 0;
  spar = &params[0];
  Serial.println(spar);

  int filetype = 0;       //ASCII file by default
  if (spar[0]=='*'){
    Serial.println("reading from MAN dir");
    spar++;
    if (spar[0]=='?') {
      Serial.println("native text");
      filetype = 1;   // zx81 native text file
      spar++;
    }
    char* fname = getfname(spar);
    strcpy(tmp,"/MAN/");
    strcat(tmp,fname);
//    sscanf(tmp,"/MAN/%s",fname);
    Serial.println(tmp);
  } else {
    if (spar[0]=='?') {
      Serial.println("native text");
      filetype = 1;   // zx81 native text file
      spar++;
    }
    if (spar[0]!='/'){
      complete_dir(tmp,current_dir);
      strcpy(tmp,current_dir);
      strcat(tmp,spar);
    } else {
      strcpy(tmp,spar);
    }
    Serial.println(tmp);
  }
  remove_dotdirs(tmp);
  if (!sd.exists(tmp)) {
    log_0("file %s does not exist.\n\r",tmp);
    strcat(tmp,".TXT");
    log_0("trying with %s. \n\r",tmp);
  }

  // for (int i = 0; i<10; i++){
     if (!Sfile.open(tmp,O_READ)) log_0("error openning %s",tmp);
  //   else break;
  //   delay(10);
  // }
  boolean opened = Sfile.isOpen();
  fsize = Sfile.fileSize();
  Sfile.seekSet(0);
  if (!opened || (fsize == 0)) {
    log_0("can't open load file");
    // send file length = 0
    error_code = 1;
    if (fsize>65535) error_code = 5;
  } else {
    Serial.print("Sending text ("); Serial.print(fsize); Serial.println(") Bytes");
    // SEND STRING
    for (int i=0; (i < fsize);i++){
      set_SDLed((millis() % 64)>32);
      ch = GetByteFromZ80_IT();    // GET_CHAR
      Serial.println(ch);
      if (ch!=GET_NEXT_CHAR){
        command_active = ch;
        Serial.println("salimos");
        Sfile.close();
        return;
      }
      ch = Sfile.read();
      Serial.print("r=");Serial.println(ch);
      // if (result <0) {
      //   result = 0;
      //   error_code = 1;
      // }      
      if (filetype==0)
        SendByteToZ80_IT(asc_to_asc81[ch]); 
      else { 
       if (ch == EOT)  ch = 0; //avoid early EOF
        SendByteToZ80_IT(ch); 
      }
      ToggleClock();       // finish command
    }
  }

  Serial.println("FIN");
  ch = GetByteFromZ80_IT();    // GET_CHAR
  if (ch!=GET_NEXT_CHAR){
    command_active = ch;
    Sfile.close();
    return;
  }
  Sfile.close();
  SendByteToZ80(EOT);        // EOT...
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

void cmd_dir_open(){
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
char dirname[MAX_FILENAME_LEN];
char wildcards[MAX_FILENAME_LEN];
int pos;
uint8_t error_code;
uint8_t c;
uint16_t nfiles;
uint16_t ndirs;
bool isdir = false;
char ascSize[0x10];
  check_SD();
  nfiles = 0;
  ndirs=0;
  error_code = 0;
  ToggleClock();
  
  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  ToggleClock();
  byte ch;
  for (uint8_t i=0; i<param_len; i++){
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
    ToggleClock();
  }
  params[param_len] = 0;

  if (T81_dir){
    if (param_len==0) strcpy(wildcards,"*");
    else strcpy(wildcards,params);
    strcpy(dirname, current_dir); 
    sprintf_P(s,PSTR("dir of \"%s%s\" is \r"), dirname,wildcards);
    
    // SEND STRING
    for (int i=0; s[i]!=0;i++){
      c = GetByteFromZ80_IT();    // GET_CHAR
      if (c!=GET_NEXT_CHAR){
        command_active = c;
        return;
      }
      SendByteToZ80_IT(inverse_video(asc_to_asc81[toupper(s[i])])); 
      ToggleClock();       // finish command
    }
    nfiles = 0;
    ndirs=0;
    bool fin = false;
    for (int i = 0; i<10; i++){
      if (!Sfile.open(dirname)) log_0("error openning %s",dirname);
      else break;
      delay(10);
    }
    Sfile.seekSet(4); // skip header
    while (!fin) {
      set_SDLed((millis() % 64)>32);
      if (Sfile.read(file_name,0x20)!= 0x20) break;
      if (Sfile.read(ascSize,0x10)!= 0x10) break; 
      uint32_t fsize = atoi(ascSize);
      if (matches(file_name,wildcards)){
       nfiles++;
       sprintf_P(s,PSTR("%-24s %7lu\r"),file_name, fsize);
        // SEND STRING
        for (int i=0; s[i]!=0;i++){
          c = GetByteFromZ80_IT();    // GET_CHAR
          if (c!=GET_NEXT_CHAR){
            command_active = c;
            Sfile.close(); 
            return;
          }
          SendByteToZ80_IT(asc_to_asc81[toupper(s[i])]); 
          ToggleClock();       // finish command
        }
      }
      fin = !Sfile.seekCur(fsize);
    }  
    Sfile.close(); 
  } else {
  
    complete_dir(s, params);
    for (int i = 0; i<10; i++){
      if (!dir.open(s)) log_0("error openning %s",s);
      else break;
      delay(10);
    }
    if (dir.isOpen())
      isdir = dir.isDir();
    else isdir = false;
    dir.close();
    if (isdir) {
       strcpy(dirname, s);
       strcpy(wildcards,"*");
    }
    else {
       sprintf_P(s, PSTR("%s%s"), current_dir, params);
       int len = strlen(s);
       // SPLIT INTO DIR AND FILENAME
      pos = 0;
      for (int i = len - 1; i >= 0; i--) {
          if (s[i] == '/') {
              pos = i + 1;
              break;
          }
      }
      memcpy(wildcards, s + pos, len - pos);
      wildcards[len - pos] = 0;
      if (pos > 0) s[pos] = 0;
      complete_dir(dirname, s);
    }
  
    set_SDLed(LED_ON);
  
    if (wildcards[0]==0) strcpy(wildcards,"*");
    for (int i = 0; i<10; i++){
      if (!dir.open(dirname)) log_0("error openning %s",dirname);
      else break;
      delay(10);
    }
    if (!dir.isOpen()){
      // Serial.println(dirname);
      log_0("dir open failed");
      error_code = 1;
    } else {
      sprintf_P(s,PSTR("dir of \"%s%s\" is \r"), dirname,wildcards);
      
      // SEND STRING
      for (int i=0; s[i]!=0;i++){
        c = GetByteFromZ80_IT();    // GET_CHAR
        if (c!=GET_NEXT_CHAR){
          command_active = c;
          return;
        }
        SendByteToZ80_IT(inverse_video(asc_to_asc81[toupper(s[i])])); 
        ToggleClock();       // finish command
      }
      
      while (Sfile.openNext(&dir, O_RDONLY)) {
        set_SDLed((millis() % 64)>32);
        Sfile.getName(file_name, MAX_FILENAME_LEN);
        if (Sfile.isDir() || matches(file_name,wildcards) || (wildcards[0]==0)){
          if (Sfile.isDir()) {
            strcat(file_name, "/");
            ndirs++;
            sprintf_P(s,PSTR("%s\r"),file_name);
          } else {
            nfiles++;
            uint32_t fsize = Sfile.fileSize();
            sprintf_P(s,PSTR("%-24s %7lu\r"),file_name, fsize);
          }
          // SEND STRING
          for (int i=0; s[i]!=0;i++){
            c = GetByteFromZ80_IT();    // GET_CHAR
            if (c!=GET_NEXT_CHAR){
              command_active = c;
              return;
            }
            SendByteToZ80_IT(asc_to_asc81[toupper(s[i])]); 
            ToggleClock();       // finish command
          }
          
        }
        Sfile.close();
      }
    }  
    dir.close();
  }
  sprintf_P(s,PSTR("Total %d dir(s), %d file(s) \r"), ndirs, nfiles);
  // SEND STRING
  for (int i=0; s[i]!=0;i++){
    c = GetByteFromZ80_IT();    // GET_CHAR
    if (c!=GET_NEXT_CHAR){
      command_active = c;
      return;
    }
    SendByteToZ80_IT(inverse_video(asc_to_asc81[toupper(s[i])])); 
    ToggleClock();       // finish command
  }

  c = GetByteFromZ80_IT();    // GET_CHAR
  if (c!=GET_NEXT_CHAR){
    command_active = c;
    return;
  }
  SendByteToZ80(EOT);        // EOT...
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = GET_NEXT_CHAR
void cmd_get_next_char(){
  SendByteToZ80(EOT);        // EOT...
  SendByteToZ80(0);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 14
void cmd_free_txt(){
char s[MAX_FILENAME_LEN];
uint32_t sdfree;
  check_SD();
  set_SDLed(LED_ON);
  if (sdtotal == 0)
    sdtotal = sd.card()->sectorCount()>>1;
  sdfree = (sd.vol()->freeClusterCount() * sd.vol()->sectorsPerCluster())>>1;
  sprintf_P(s, PSTR("SD size %" PRIu32 " KB \rFREE %" PRIu32 " KB"), sdtotal, sdfree);
  ToggleClock();
  // SEND STRING
  for (int i=0; s[i]!=0;i++){
    char c = GetByteFromZ80_IT();    // GET_CHAR
    if (c!=GET_NEXT_CHAR){
      command_active = c;
      return;
    }
    SendByteToZ80(asc_to_asc81[s[i]]); 
    ToggleClock();       // finish command
  }
  char c = GetByteFromZ80_IT();    // GET_CHAR
  if (c!=GET_NEXT_CHAR){
    command_active = c;
    return;
  }
  SendByteToZ80(EOT);        // EOT...
  SendByteToZ80(0);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND =15
void cmd_free(){
uint32_t sdtotal;
uint32_t sdfree;
  check_SD();
  set_SDLed(LED_ON);
  sdtotal = 0.000512*sd.card()->sectorCount();
  sdfree = sd.vol()->freeClusterCount() * sd.vol()->sectorsPerCluster() * 0.000512;
  SendByteToZ80(sdtotal & 0xff);
  SendByteToZ80(sdtotal >> 8 & 0xff);
  SendByteToZ80(sdtotal >> 16 & 0xff);
  SendByteToZ80(sdtotal >> 24 & 0xff);
  SendByteToZ80(sdfree & 0xff);
  SendByteToZ80(sdfree >> 8 & 0xff);
  SendByteToZ80(sdfree >> 16 & 0xff);
  SendByteToZ80(sdfree >> 24 & 0xff);
  SendByteToZ80(0);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// Abre el listado de un directorio para GETROWLEN / GETROW. Lo usan OPENDIR
// y la carga de snapshots (DIR_OPEN: el explorador necesita su listado).
// Devuelve el codigo de error (0 = bien).
uint8_t opendir_list(const char* arg){
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
char wildcards[MAX_FILENAME_LEN];
int pos;
uint8_t error_code;
bool isdir = false;
  error_code = 0;
  complete_dir(s, (char*)arg);        // (no lo modifica)
  if (dir.open(s))
    isdir = dir.isDir();
  else isdir = false;
    if (dir.isOpen()) dir.close(); 
  if (isdir) {
     strcpy(array_dirname, s);
     strcpy(wildcards,"*");
  }
  else {
     sprintf_P(s, PSTR("%s%s"), current_dir, arg);
     int len = strlen(s);
     // SPLIT INTO DIR AND FILENAME
    pos = 0;
    for (int i = len - 1; i >= 0; i--) {
        if (s[i] == '/') {
            pos = i + 1;
            break;
        }
    }
    memcpy(wildcards, s + pos, len - pos);
    wildcards[len - pos] = 0;
    if (pos > 0) s[pos] = 0;
    complete_dir(array_dirname, s);
  }

  set_SDLed(LED_ON);

  if (wildcards[0]==0) strcpy(wildcards,"*");
  if (!dir.open(array_dirname)){
    log_0("dir open failed");
    error_code = 1;
  } else {
    sprintf_P(s,PSTR("dir of \"%s%s\" is \r"), array_dirname,wildcards);

    // Sfile es un objeto GLOBAL compartido con otros comandos (p.ej.
    // cmd_copy lo usa via Sfile.open(nombre,...) para el origen). Si un
    // comando previo lo dejo sin cerrar del todo, openNext() puede
    // arrastrar estado y duplicar la entrada que ese comando toco --
    // cierre defensivo antes de enumerar, por si acaso.
    if (Sfile.isOpen()) Sfile.close();
    index_array = 0;
    while (Sfile.openNext(&dir, O_RDONLY)) {
      set_SDLed((millis() % 64)>32);
      Sfile.getName(file_name, MAX_FILENAME_LEN);
      if ((Sfile.isDir() || matches(file_name,wildcards) || (wildcards[0]==0)) && (index_array < MAX_FILE_ARRAY)){
        file_array[index_array] = Sfile.dirIndex();
        index_array++;
      }
      Sfile.close();
    }
  }
    if (dir.isOpen()) dir.close();
  dbg_note_opendir(arg, error_code == 0);   // para los snapshots (DIR_OPEN)
  return error_code;
}

// COMMAND =16
void cmd_opendir2(){
  check_SD();
  ToggleClock();

  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  byte ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;

  uint8_t error_code = opendir_list(params);
  SendByteToZ80(error_code);                // ... and Status
  // reset_commands() ANTES del ToggleClock() final (no despues, como en
  // el resto de comandos): reset_commands() es lo que pone
  // command_active=CMD_IDLE, que es la condicion que get_data_reg()
  // (COMMS.cpp) exige para aceptar un byte de comando nuevo. Con el
  // orden antiguo hay una ventana de carrera: el Z80 ve el ToggleClock
  // y puede mandar ya el siguiente comando antes de que el firmware
  // ejecute reset_commands(), y ese byte se pierde en silencio. Rara
  // vez se nota (el codigo Z80 normal deja hueco de sobra entre
  // llamadas MCU), pero con dos llamadas seguidas casi sin nada en
  // medio (p.ej. OPENDIR2 justo tras un CD) se pierde el comando.
  reset_commands();
  ToggleClock();                            // Final clock toggle
}

// COMMAND =17
void cmd_getrowlen(){
  
  uint8_t error_code;
  uint8_t h,l;
  uint8_t len;
  char file_name[MAX_FILENAME_LEN];

  error_code = 0;
  ToggleClock();
  l = GetByteFromZ80_IT();
  ToggleClock();
  h = GetByteFromZ80_IT();
  row_array = h*256+l;
  if (!dir.open(array_dirname)) {
    file_name[0]=0;
    error_code = 1;
    len = 0;
  } else {
    Sfile.open(dir,row_array);
    Sfile.getName(file_name, MAX_FILENAME_LEN);
    len = strlen(file_name);
    Sfile.close();
  }
    if (dir.isOpen()) dir.close(); 
  SendByteToZ80(len);
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}


// COMMAND =18
void cmd_getrow(){
  uint8_t h,l;
  
  uint8_t error_code;
  char file_name[MAX_FILENAME_LEN];
  uint8_t len;

  error_code = 0;
  ToggleClock();
  l = GetByteFromZ80_IT();
  ToggleClock();
  h = GetByteFromZ80_IT();
  row_array = h*256+l;
  if (row_array==0){
    strcpy(file_name,current_dir);
    error_code = 0;
    len = strlen(file_name);  
    SendByteToZ80(len);  // string len
    for (int i=0; i<len;i++){
      SendByteToZ80(asc_to_asc81[file_name[i]]);
    }
  } else if(!dir.open(array_dirname, O_RDONLY)) {
    file_name[0]=0;
    error_code = 1;
    len = 0;
  } else if (row_array > index_array) {
    // Fuera de rango: OPENDIR2 solo encontro index_array entradas para
    // ESTE directorio (indices validos de file_array: 0..index_array-1).
    // Sin este chequeo, file_array[row_array-1] leia memoria residual
    // (de una enumeracion anterior, posiblemente de otra carpeta) en
    // vez de devolver "no existe", duplicando la ultima entrada real.
    SendByteToZ80(0);  // string len
    dir.getName(file_name, MAX_FILENAME_LEN);
    error_code = 0;
  } else {
    if (Sfile.open(&dir, file_array[row_array-1], O_RDONLY)){
      Sfile.getName(file_name, MAX_FILENAME_LEN);
      if (Sfile.isDir()){
        strcpy(tmp,file_name);
        sprintf(file_name,"<%s>",tmp);
      }
      len = strlen(file_name);
      SendByteToZ80(len);  // string len
      for (int i=0; i<len;i++){
        SendByteToZ80(asc_to_asc81[file_name[i]]);
      }
      Sfile.close();
    } else {
        SendByteToZ80(0);  // string len
        dir.getName(file_name, MAX_FILENAME_LEN);
        // Serial.print("DIR: "); Serial.println(file_name);
        // Serial.print("COULD NOT OPEN FILENO "); Serial.println(file_array[row_array]);
        error_code = 0;
    }
  }
    if (dir.isOpen()) dir.close(); 
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 19
void cmd_enable_mc45() {
  log_0("MC45 ENABLED");
  send_bit_config(cfgcmd_MC45,1);
//  digitalWrite(EN_M1_NOT,HIGH);
  ToggleClock();
  
  reset_commands();
}

// COMMAND = 20
void cmd_disable_mc45() {
  log_0("MC45 DISABLED");
  send_bit_config(cfgcmd_MC45,0);
//  digitalWrite(EN_M1_NOT,LOW);
  ToggleClock();
  
  reset_commands();
}


// COMMAND = 21
void cmd_joy() {
uint8_t error_code;
  ToggleClock();
  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    params[i] = GetByteFromZ80_IT();
    //params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;

  error_code = 0;

  if (param_len!=5) error_code = 14;
  else if (!send_joycfg(params)) error_code = 14;
  else joycfg_save();                         // que siga despues de apagar (/SYS/JOYPAD.CFG)
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 22
void cmd_binary_say(){
  uint8_t error_code;
  uint8_t i;
  uint16_t value;
  uint8_t len;
  uint8_t v[256];
  
  check_SD();
  error_code = 0;
  ToggleClock();
  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  byte ch;
  Serial.println("Alophone string:");
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    Serial.println(ch);
    v[i] = ch;
  }
  v[param_len] = 0;
  v[param_len+1] = 0;

  Speech(v);
  while (voice_is_playing)idle_tasks();
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 23
void cmd_say(){
  uint8_t error_code;
  uint8_t i;
  uint8_t v[256];
  uint16_t value;
  uint8_t len;
  
  check_SD();
  error_code = 0;
  ToggleClock();
  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  byte ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    Serial.println(ch);
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;
  Serial.println(params);

  // // convert hex string to binary
  // len = param_len/2;
  // for (i=0; i<len; i++){
  //   v[i]=hexval(params[i*2])*16+hexval(params[i*2+1]);
  // }


  v[i] = 0;
  v[i+1]=0;
  bool background = params[0]=='*';
  char* param1 = background? params+1:params;
  Speech(param1);
  while (voice_is_playing && !background)idle_tasks();
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 24
void cmd_AY_set_reg(){

  uint8_t reg;
  uint16_t value;

  ToggleClock();
  reg = GetByteFromZ80_IT();  
  ToggleClock();
  value = GetByteFromZ80_IT();  

  AY_SetReg(reg, value);

  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 25
void cmd_AY_get_reg(){
  uint8_t reg;
  uint8_t value;

  ToggleClock();
  reg = GetByteFromZ80_IT();  

  if (reg <= 15)    // decimal: "015" era octal (13) y R14/R15 salian a 0
    value = ay_registers[reg];
  else 
    value = 0;

  SendByteToZ80(value);  
  ToggleClock();
  reset_commands();
}

// COMMAND = 26
void cmd_AY_play(){
  uint8_t error_code;
  uint8_t param_len;
  bool background = false;
  char* param1;
  param2[0]='\0';
  param3[0]='\0';

  error_code = 0;
  ToggleClock();
  //GET PARAM1
  param_len = GetByteFromZ80_IT();
  byte ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (unsigned char) asc81_to_ascii[ch];
    if ((ch >= 0x26) && (ch <= 0x3f)) params[i] = tolower(params[i]);
  }
  params[param_len] = 0;
  ToggleClock();
  //GET PARAM2
  param_len = GetByteFromZ80_IT();
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    param2[i] = (unsigned char) asc81_to_ascii[ch];
    if ((ch >= 0x26) && (ch <= 0x3f)) param2[i] = tolower(param2[i]);
  }
  param2[param_len] = 0;
  ToggleClock();
  //GET PARAM3
  param_len = GetByteFromZ80_IT();
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    param3[i] = (unsigned char) asc81_to_ascii[ch];
    if ((ch >= 0x26) && (ch <= 0x3f)) param3[i] = tolower(param3[i]);
  }
  if (params[0]=='*') {
    background = true;
    param1 = &params[1];
  } else {
    background = false;
    param1 = params;
  }
  param3[param_len] = 0;
  Serial.printf("Playing AY strings %s,%s,%s.\n\r",params,param2,param3);
  error_code = play_parser_start(param1,param2,param3);
  Serial.printf("error code:%d \n\r",error_code);
  while (play_parser_update()&&!background){
    if (reseted) play_parser_stop();
  }; 
  if(!reseted){ 
    SendByteToZ80(error_code);  // ... and Status
    ToggleClock();              // Final clock toggle
  }
  reset_commands();
}

// COMMAND = 27
void cmd_sel_128_chars(){
  log_2("128 chars mode selected");
//  digitalWrite(SEL_128CHARS,HIGH);
  send_bit_config(cfgcmd_128CHARS,1);
  send_bit_config(cfgcmd_256CHARS,0);  // 128C es un reseteo limpio: apaga 256C tambien
  ToggleClock();

  reset_commands();
}

// COMMAND = 28
void cmd_sel_64_chars(){
  log_2("64 chars mode selected");
//  digitalWrite(SEL_128CHARS,LOW);
  send_bit_config(cfgcmd_128CHARS,0);
  send_bit_config(cfgcmd_256CHARS,0);  // 64C es un reseteo limpio: apaga 256C tambien
  ToggleClock();
  reset_commands();
}

// COMMAND = 65 (0x41) LOAD *256C
void cmd_sel_256_chars(){
  log_2("256 chars mode selected");
  send_bit_config(cfgcmd_256CHARS,1);
  ToggleClock();
  reset_commands();
}

// COMMAND = 68 (0x44) LOAD *ROMLOCK -- bloque 0 se comporta como ROM real,
// los puertos POKE (2041-2062, 2090-2098, sprites) dejan de responder.
void cmd_romlock_on(){
  log_2("ROMLOCK enabled (block 0 ports off)");
  send_bit_config(cfgcmd_ROMLOCK,1);
  ToggleClock();
  reset_commands();
}

// COMMAND = 69 (0x45) LOAD *ROMLOCK STOP -- vuelve a la normalidad.
void cmd_romlock_off(){
  log_2("ROMLOCK disabled (block 0 ports on)");
  send_bit_config(cfgcmd_ROMLOCK,0);
  ToggleClock();
  reset_commands();
}

// COMMAND = 29
void cmd_fullpaging(){
  log_2("full paging mode selected");
  // digitalWrite(FULLPAGING,HIGH);
  send_bit_config(cfgcmd_FULLPAG,1);
  ToggleClock();
  reset_commands();
}

// COMMAND = 30
void cmd_halfpaging(){
  log_2("half paging mode selected");
//  digitalWrite(FULLPAGING,LOW);
  send_bit_config(cfgcmd_FULLPAG,0);
  ToggleClock();
  reset_commands();
}

// COMMAND = 32
void cmd_getbyte(){
  uint8_t value;
  ToggleClock();
  uint8_t reg = GetByteFromZ80_IT();  
  
  if (reg <128) value = sys_vars[reg];
  else value = EEPROM.read(reg-128);
  
  SendByteToZ80(value);  
  ToggleClock();
  reset_commands();
}

// COMMAND = 33
void cmd_setbyte(){
  ToggleClock();
  uint8_t reg = GetByteFromZ80_IT();  
  ToggleClock();
  uint8_t value = GetByteFromZ80_IT();  
  ToggleClock();
  if (reg <128) sys_vars[reg]=value;  
  else EEPROM.write(reg-128,value);

  reset_commands();
}

// COMMAND = 34
void cmd_play_VGM(){
char file_name[MAX_FILENAME_LEN];
uint32_t result;
uint8_t error_code;
uint32_t i;


  check_SD();
  error_code = 0;
  ToggleClock();

  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;

  if (params[0]!='/'){
    complete_dir(tmp,current_dir);
    strcpy(tmp,current_dir);
    strcat(tmp,params);
  } else {
    strcpy(tmp,params);
  }
  if (!sd.exists(tmp)) strcat(tmp,".vgm");

  error_code = openVGM(tmp);

  if (error_code == 0) {
    set_SDLed(LED_ON);
    playing_VGM = true;
    log_3("VGM started");
  }
  
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

// COMMAND = 35
void cmd_stop_VGM() {
uint8_t error_code;
  log_2("Stop VGM");
  if (VGMFile.isOpen()) error_code = 0;
  else error_code = 12;
  if (error_code == 0) {
    playing_VGM = false;
    // AY_stop();
    ay_emulator_init();
    log_3("VGM stopped");
    stopVGM();
    // VGMFile.close();
  }
//  SendByteToZ80(error_code);  // ... and Status
  set_SDLed(LED_OFF);
  ToggleClock();
  
  reset_commands();
}

// COMMAND = 36
void cmd_pause_VGM() {
uint8_t error_code;
  log_2("Pause VGM");
  if (VGMFile.isOpen()) error_code = 0;
  else error_code = 12;
  if (error_code == 0) {
    playing_VGM = false;
    // AY_stop();
    ay_emulator_init();
    log_3("VGM paused");
  }
//  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();
  
  set_SDLed(LED_OFF);
  reset_commands();
}

// COMMAND = 37
void cmd_cont_VGM() {
uint8_t error_code;
  log_2("Continue VGM");
  if (VGMFile.isOpen()) error_code = 0;
  else error_code = 12;
  if (error_code == 0) {
    set_SDLed(LED_ON);
    playing_VGM = true;
    log_3("VGM restarted");
  }
//  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();
  
  reset_commands();
}

// COMMAND = 38
void cmd_loop_VGM() {
  log_2("LOOP VGM");
  ToggleClock();
  VGM_mode = GetByteFromZ80_IT();
  log_2("VGM MODE = %hu",VGM_mode);
  ToggleClock();
  reset_commands();
}

// COMMAND = 40
void cmd_load_PEG(){
  ToggleClock();
  check_SD();
  uint8_t addr = GetByteFromZ80_IT();  
  ToggleClock();
  //GET PARAM1
  uint8_t param_len = GetByteFromZ80_IT()/2;
  log_1("PEG: addr=%hu,len=%hu",addr,param_len);
  for (uint8_t i=addr; i<addr+param_len; i++){
    ToggleClock();
    uint16_t vl = GetByteFromZ80_IT();
    ToggleClock();
    uint16_t vh = GetByteFromZ80_IT();
    PEG_mem[i] = vh*256+vl;
//    sprintf(tmp,"%04x ", PEG_mem[i]);
//    Serial.print(tmp);
//    if ((i % 8) == 7) Serial.println();
  }
  ToggleClock();
  reset_commands();
}

// COMMAND = 41
void cmd_play_PEG(){
uint8_t error_code;
  ToggleClock();
  uint8_t thread = GetByteFromZ80_IT() % NUM_THREADS;  
  ToggleClock();
  uint8_t addr = GetByteFromZ80_IT();  
  ToggleClock();
  PEG_addr[thread] = addr;
  PEG_pc[thread] = addr;
  playing_PEG[thread] = true;
  reset_commands();
}

// COMMAND = 42
void cmd_stop_PEG(){
  ToggleClock();
  uint8_t thread = GetByteFromZ80_IT() % NUM_THREADS; 
  PEG_pc[thread] = PEG_addr[thread];
  ToggleClock();
  playing_PEG[thread] = false;
  reset_commands();
}

// COMMAND = 43
void cmd_pause_PEG(){
  ToggleClock();
  uint8_t thread = GetByteFromZ80_IT() % NUM_THREADS;  
  ToggleClock();
  playing_PEG[thread] = false;
  reset_commands();
}

// COMMAND = 44
void cmd_cont_PEG(){
  ToggleClock();
  uint8_t thread = GetByteFromZ80_IT() % NUM_THREADS;  
  ToggleClock();
  playing_PEG[thread] = true;
  reset_commands();
}

// COMMAND = 45
void cmd_sdload_PEG(){
char s[MAX_FILENAME_LEN];
char file_name[MAX_FILENAME_LEN];
uint32_t result;
uint8_t error_code;
uint32_t i;
uint32_t fsize;

  uint32_t st = millis();
  set_SDLed(LED_ON);
  check_SD();

  error_code = 0;
  ToggleClock();

  //GET PARAMS
  uint8_t param_len = GetByteFromZ80();
  char ch;
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    ch = GetByteFromZ80();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;
  if (param_len==0) {
    sprintf_P(params,PSTR("%s%03d"),params,file_counter);
    file_counter++;
  } else {
    file_counter = 0;
  }

  ToggleClock();
  uint8_t addr = GetByteFromZ80();

  if (params[0]!='/'){
    complete_dir(tmp,current_dir);
    strcpy(tmp,current_dir);
    strcat(tmp,params);
  } else {
    strcpy(tmp,params);
  }
  if (!sd.exists(tmp)) strcat(tmp,".PEB");
  
  boolean opened = Sfile.open(tmp,O_READ);
  fsize = Sfile.fileSize();
  Sfile.seekSet(0);
  if (!opened || (fsize>512) || (fsize == 0)) {
    log_0("can't open load file");
    error_code = 1;
    if (fsize>512) error_code = 5;
  } else {
    char* ext = get_filename_ext(tmp);
    upStr(ext);
    log_2("sending file");
    result = Sfile.read((PEG_mem+addr),fsize);
  }
  if (result<fsize) {
    error_code = 8;
  }
  Sfile.close();
//  for (uint8_t i=addr; i<((fsize/2)+addr); i++){
//    log_0("DIR:%02X VAL:%02X",i,PEG_mem[i]);
//  }
  SendByteToZ80(error_code);  // ... and Status
  ToggleClock();              // Final clock toggle
  reset_commands();
}

void cmd_enable_ich_table(){
//  log_0("ICH_TABLE_ENABLED");
//  digitalWrite(INT_CHR_TABLE,HIGH);
//  ToggleClock();
 
//  reset_commands();
}

void cmd_disable_ich_table(){
//  log_0("ICH_TABLE_DISABLED");
//  digitalWrite(INT_CHR_TABLE,LOW);
//  ToggleClock();
 
//  reset_commands();
}

void cmd_enable_48K(){
  log_2("STD_48K_ENABLED");
//  digitalWrite(STD_48K,LOW); // active low
  send_bit_config(cfgcmd_MODE48K,0);
  ToggleClock();
 
  reset_commands();
}

void cmd_disable_48K(){
  log_2("STD_48K_DISABLED");
//  digitalWrite(STD_48K,HIGH); // active low
  send_bit_config(cfgcmd_MODE48K,1);
  ToggleClock();
 
  reset_commands();
}

void cmd_rtc(){
  char date_time [23];
  uint8_t error = 0;

  ToggleClock();
  //GET PARAMS
  uint8_t param_len = GetByteFromZ80_IT();
  log_2("LEN=%d", param_len);
  if (param_len==0) { // returns date time
    rtc_get_time(date_time);
    log_2("DATE/TIME: %s", date_time);
    for (int i=0; i<strlen(date_time);i++){
      uint8_t v=(asc_to_asc81[date_time[i]]);
      // Antes: SendByteToZ80(v); delay(1); -> 22 ms con el loop() parado por cada lectura del reloj (22 caracteres). SendByteToZ80 ya espera
      // el reconocimiento del Z80; la version _IT sigue atendiendo idle_tasks() (VGM, WAV...) mientras espera, y los 10 us finales son los de SendByteToZ80.
      SendByteToZ80_IT(v);
      delayMicroseconds(10);
//      Serial.println(v);
    }
  } else {
    char ch;
    for (uint8_t i=0; i<param_len; i++){
      ToggleClock();
      ch = GetByteFromZ80_IT();
      params[i] = (char) asc81_to_ascii[ch];
    }

    params[param_len]=0;
    // "yyyy-mm-dd hh:mm:ss.cc"
    log_2("PARAMS: %s", params);

    bool done = false;

  //  if (param_len == 22) { // set date time
    int year,month,day,hours,minutes,seconds,hundredths;
    int n = sscanf(params,"%04d-%02d-%02d %02d:%02d:%02d.%02d",&year,&month,&day,&hours,&minutes,&seconds,&hundredths);
    log_2("RTC n=%d", n);

    year %=100; // only two digits

    if ((n==7)&&(isDate(year,month,day))&&(isTime(hours,minutes,seconds,hundredths))){
      rtc.setHours(hours);
      rtc.setMinutes(minutes);
      rtc.setSeconds(seconds);
      rtc.setTime(hours, minutes, seconds); // Actualiza la hora

      rtc.setDay(day);
      rtc.setMonth(month);
      rtc.setYear(year);
      rtc.setDate(day, month, year); // Actualiza la fecha

      log_1("✅ Reloj actualizado a %s", params);
      done = true;
    } 
    if ((n==3)&&(isDate(year,month,day))){
      rtc.setDay(day);
      rtc.setMonth(month);
      rtc.setYear(year);
      rtc.setDate(day, month, year); // Actualiza la fecha
      done = true;
    }
    if (!done){
      int n = sscanf(params,"%02d:%02d:%02d.%02d",&hours,&minutes,&seconds,&hundredths);
      if ((n==4)&&(isTime(hours,minutes,seconds,hundredths))){
        rtc.setHours(hours);
        rtc.setMinutes(minutes);
        rtc.setSeconds(seconds);
        rtc.setTime(hours, minutes, seconds); // Actualiza la hora
        done = true;
      } else if ((n==3)&&(isTime(hours,minutes,seconds,0))){
        rtc.setHours(hours);
        rtc.setMinutes(minutes);
        rtc.setSeconds(seconds);
        rtc.setTime(hours, minutes, seconds); // Actualiza la hora
        done = true;
      } else if ((n==2)&&(isTime(hours,minutes,0,0))){
        rtc.setHours(hours);
        rtc.setMinutes(minutes);
        rtc.setSeconds(0);
        rtc.setTime(hours, minutes, 0); // Actualiza la hora
        done = true;
      }
    }
  if (!done) error = 3;
 }

  log_2("fin");
  SendByteToZ80(error); // ... and Status
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera -- este comando se llamara
  // muy seguido (cada refresco del listado, para el reloj en pantalla).
  reset_commands();
  ToggleClock();       // Final clock toggle
}

#define NTP_CFG_PATH       "/SYS/NTP.CFG"
#define NTP_SYNC_FLAG_PATH "/SYS/NTP_SYNC_NOW.FLAG"

// Actualiza (o anade si no existe) una linea "KEY=valor" en /SYS/NTP.CFG,
// preservando el resto del fichero tal cual (formato compartido con el
// ESP32, ver WIFI_PROTOCOL.h). Crea el fichero si no existia.
bool ntp_cfg_write_field(const char* key, const char* value) {
  char buf[256];
  int len = 0;

  FsFile f = sd.open(NTP_CFG_PATH, O_RDONLY);
  if (f) {
    len = f.read(buf, sizeof(buf) - 1);
    if (len < 0) len = 0;
    f.close();
  }
  buf[len] = 0;

  char keyPrefix[16];
  snprintf(keyPrefix, sizeof(keyPrefix), "%s=", key);
  size_t keyLen = strlen(keyPrefix);

  char outBuf[256];
  int outPos = 0;
  bool found = false;
  int pos = 0;

  while (pos < len) {
    int lineStart = pos;
    int lineEnd = lineStart;
    while (lineEnd < len && buf[lineEnd] != '\n') lineEnd++;
    int lineLen = lineEnd - lineStart;

    if ((size_t)lineLen >= keyLen && strncmp(&buf[lineStart], keyPrefix, keyLen) == 0) {
      outPos += snprintf(&outBuf[outPos], sizeof(outBuf) - outPos, "%s%s\n", keyPrefix, value);
      found = true;
    } else if (lineLen > 0) {
      memcpy(&outBuf[outPos], &buf[lineStart], lineLen);
      outPos += lineLen;
      outBuf[outPos++] = '\n';
    }
    pos = lineEnd + 1;
  }

  if (!found) {
    outPos += snprintf(&outBuf[outPos], sizeof(outBuf) - outPos, "%s%s\n", keyPrefix, value);
  }

  FsFile wf;
  if (!wf.open(NTP_CFG_PATH, O_WRONLY | O_CREAT | O_TRUNC)) return false;
  wf.write((const uint8_t*)outBuf, outPos);
  wf.close();
  return true;
}

// LOAD *SUMMER [STOP] - interruptor manual de horario de verano (DST). El
// ESP32 lo lee de /SYS/NTP.CFG al sincronizar via NTP (ver sync_time_from_ntp
// en Wifi_module_01.ino) - no hay deteccion automatica de zona horaria/DST.
void cmd_enable_dst(){
  ntp_cfg_write_field("DST", "1");
  ToggleClock();
  reset_commands();
}

void cmd_disable_dst(){
  ntp_cfg_write_field("DST", "0");
  ToggleClock();
  reset_commands();
}

// LOAD *NTP="<server>" - ajusta el servidor NTP en /SYS/NTP.CFG. Mismo
// patron que cmd_rtc/cmd_say: longitud + bucle de caracteres en el buffer
// compartido `params[]`.
void cmd_ntp_setserver(){
  ToggleClock();
  uint8_t param_len = GetByteFromZ80_IT();
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    byte ch = GetByteFromZ80_IT();
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;
  uint8_t error = (param_len == 0 || !ntp_cfg_write_field("SERVER", params)) ? 3 : 0;
  SendByteToZ80(error);
  ToggleClock();
  reset_commands();
}

// LOAD *NTP [+|-]<n> - ajusta el offset UTC (horas, con signo) en
// /SYS/NTP.CFG. Mismo patron que cmd_getbyte: un byte de entrada, un byte
// de estado de salida.
void cmd_ntp_setoffset(){
  ToggleClock();
  int8_t offset = (int8_t) GetByteFromZ80_IT();
  char valstr[8];
  snprintf(valstr, sizeof(valstr), "%d", offset);
  uint8_t error = ntp_cfg_write_field("UTCOFFSET", valstr) ? 0 : 2;
  SendByteToZ80(error);
  ToggleClock();
  reset_commands();
}

// LOAD *NTP (a secas) - fuerza una sincronizacion NTP inmediata. El STM32 no
// puede iniciar comunicacion con el ESP32 (que es SIEMPRE el iniciador segun
// WIFI_PROTOCOL.h), asi que se limita a dejar un fichero-bandera vacio que
// el ESP32 comprueba periodicamente en su loop() y borra tras sincronizar.
// Sin respuesta de estado - mismo patron "fire and forget" que RAM48/MC45.
void cmd_ntp_sync(){
  FsFile f;
  if (f.open(NTP_SYNC_FLAG_PATH, O_WRONLY | O_CREAT | O_TRUNC)) f.close();
  ToggleClock();
  reset_commands();
}

void cmd_bat(){
  float bat = get_battery_level();
  int parte_entera = bat;
  int parte_decimal = ((bat-parte_entera)*1000.0);
  char sbat[6];
  sprintf(sbat,"%d.%d",parte_entera,parte_decimal);
  for (int i=0; i<5;i++){
    Serial.println(i);
    SendByteToZ80(asc_to_asc81[sbat[i]]); 
  }
  Serial.println("fin");
  SendByteToZ80(0x00); // ... and Status
  ToggleClock();       // Final clock toggle
  reset_commands();
}

// =====================================================================
//  Acceso aleatorio a fichero (CP/M-SD81).  Comandos 0x35-0x39 (53-57).
//  Handshake: igual que el resto de comandos. Un ToggleClock por byte,
//  desfasado: el ToggleClock inicial confirma el byte de comando; cada
//  ToggleClock posterior confirma el byte anterior; el ultimo byte
//  recibido lo confirma el SendByteToZ80/ToggleClock final.
//  El nombre llega en ASCII PURO (no codigo ZX81): NO usar asc81_to_ascii.
//  Estado: 0x00 OK, 0x01 lectura corta/EOF (solo fread), 0xFF error.
// =====================================================================

// Imagen virtual (comando 76, cmd_f_open_img): un .BMP convertido a .I16 en memoria que ocupa
// uno de los 4 handles. fseek / fread / fstat / fclose la tratan como un fichero de solo lectura
// de BMP_I16_SIZE bytes; solo puede haber una abierta (16 KB de RAM). En f_path[] va vacia, asi
// que los snapshots (MCUSTATE.cpp) no la guardan.
static uint8_t* img_buf = nullptr;
static uint8_t  img_h = 0xFF;
static uint32_t img_pos = 0;
static inline bool is_img(uint8_t h){ return img_buf && h == img_h; }

// Cierra el handle i, real o virtual (lo usan tambien el reset y la carga de snapshots)
void f_handle_close(uint8_t i){
  if (i >= 4) return;
  if (is_img(i)){
    free(img_buf);
    img_buf = nullptr;
    img_h = 0xFF;
  } else {
    f_handle[i].close();
  }
  f_opened[i] = false;
}

// fopen comun:  cmd + len(1) + nombre -> handle (0..3 / 0xFF)
//   convert=false -> nombre en ASCII puro (cliente CP/M)
//   convert=true  -> nombre en codigo ZX81 (modo nativo): se traduce a ASCII
//   create=false  -> solo abre ficheros que ya existen (fopen)
//   create=true   -> crea el fichero, o lo deja vacio si ya existia (fcreate)
static void do_f_open(bool convert, bool create = false){
  uint8_t handle = 0xFF;
  check_SD();
  set_SDLed(LED_ON);
  ToggleClock();                          // ACK del byte de comando

  uint8_t name_len = GetByteFromZ80_IT(); // longitud del nombre
  for (uint8_t i=0; i<name_len; i++){
    ToggleClock();                        // confirma byte anterior
    uint8_t b = GetByteFromZ80_IT();
    params[i] = convert ? (char)asc81_to_ascii[b] : (char)b;
  }
  params[name_len] = 0;

  // ruta relativa al directorio actual del SD (salvo ruta absoluta)
  if (params[0]!='/'){
    strcpy(tmp,current_dir);
    strcat(tmp,params);
  } else {
    strcpy(tmp,params);
  }

  int h;
  if (create && T81_dir){                  // un .T81 es de solo lectura
    log_0("fcreate: %s dentro de un T81",tmp);
  } else if (create || sd.exists(tmp)){    // fopen NO crea si no existe
    h = -1;
    for (int i=0; i<4; i++) if (!f_opened[i]){ h=i; break; }
    // fopen equivale a "r+b"; fcreate a "w+b"
    if (h>=0 && (create ? f_handle[h].open(tmp, O_RDWR|O_CREAT|O_TRUNC)
                        : f_handle[h].open(tmp, O_RDWR))){
      f_opened[h] = true;
      strcpy(f_path[h], tmp);              // para los snapshots (FILE_HANDLE)
      handle = (uint8_t) h;
    }
  } else {
    log_0("fopen: %s no existe",tmp);
  }

  SendByteToZ80(handle);                   // confirma ultimo byte + envia handle
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera.
  reset_commands();
  ToggleClock();                           // toggle final
}

// COMMAND = 53 (0x35) fopen ASCII (cliente CP/M)
void cmd_f_open(){ do_f_open(false); }

// COMMAND = 58 (0x3A) fopen ZX81 (modo nativo): nombre en codigo ZX81
void cmd_f_open_zx81(){ do_f_open(true); }

// COMMAND = 71 (0x47) fcreate ASCII y 72 (0x48) fcreate ZX81: como fopen,
// pero crean el fichero o lo vacian si ya existia. Junto con fwrite, para
// guardar ficheros de cualquier tamaño (SAVE se queda en 64 KB).
void cmd_f_create(){ do_f_open(false, true); }
void cmd_f_create_zx81(){ do_f_open(true, true); }

// COMMAND = 54 (0x36) fseek:  cmd + handle(1) + offset(4 LE) -> status
void cmd_f_seek(){
  uint8_t status = 0xFF;
  ToggleClock();                           // ACK
  uint8_t h = GetByteFromZ80_IT();         // handle
  uint32_t off = 0;
  for (uint8_t i=0; i<4; i++){
    ToggleClock();                         // confirma byte anterior
    uint8_t b = GetByteFromZ80_IT();
    off |= ((uint32_t)b) << (8*i);         // little-endian
  }
  if (is_img(h)){
    if (off <= BMP_I16_SIZE){ img_pos = off; status = 0x00; }
  } else if (h<4 && f_opened[h]){
    status = f_handle[h].seekSet(off) ? 0x00 : 0xFF;
  }
  SendByteToZ80(status);                    // confirma ultimo byte + status
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera (F_SEEK+F_READ se llaman muy
  // seguidos, p.ej. desde el visor hexadecimal, y con el orden antiguo se
  // podia perder el siguiente comando).
  reset_commands();
  ToggleClock();                            // toggle final
}

// COMMAND = 55 (0x37) fread:  cmd + handle(1) + count(2 LE) -> count bytes + status
// IMPORTANTE: enviar SIEMPRE count bytes (rellenar con 0) seguidos del status.
void cmd_f_read(){
  uint8_t status = 0xFF;
  ToggleClock();                           // ACK
  uint8_t h  = GetByteFromZ80_IT();        // handle
  ToggleClock();
  uint8_t cl = GetByteFromZ80_IT();        // count lo
  ToggleClock();
  uint8_t ch = GetByteFromZ80_IT();        // count hi
  uint16_t count = ((uint16_t)ch<<8) | cl;

  set_SDLed(LED_ON);
  // lectura en bloque (evita el read() byte a byte que puede desalinear el buffer interno)
  int32_t got = 0;
  if (is_img(h)){
    if (count>0 && count<=BUFFSIZE && img_pos<BMP_I16_SIZE){
      got = BMP_I16_SIZE - img_pos;
      if (got > count) got = count;
      memcpy(copy_buffer, img_buf + img_pos, got);
      img_pos += got;
    }
  } else if (h<4 && f_opened[h] && count>0 && count<=BUFFSIZE){
    got = f_handle[h].read(copy_buffer, count);
    if (got < 0) got = 0;
  }
  // rellenar con ceros si lectura corta
  if ((uint16_t)got < count)
    memset(copy_buffer + got, 0, count - (uint16_t)got);

  for (uint16_t i=0; i<count; i++)
    SendByteToZ80(copy_buffer[i]);          // confirma anterior + envia dato

  if (h>=4 || !f_opened[h]) status = 0xFF;
  else status = ((uint16_t)got==count) ? 0x00 : 0x01;

  SendByteToZ80(status);                    // confirma ultimo byte + status
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera.
  reset_commands();
  ToggleClock();                            // toggle final
}

// COMMAND = 56 (0x38) fwrite:  cmd + handle(1) + count(2 LE) + count bytes -> status
// count como mucho BUFFSIZE (512); si es mayor, status 0xFF y no se escribe nada.
void cmd_f_write(){
  uint8_t status = 0xFF;
  ToggleClock();                           // ACK
  uint8_t h  = GetByteFromZ80_IT();        // handle
  ToggleClock();
  uint8_t cl = GetByteFromZ80_IT();        // count lo
  ToggleClock();
  uint8_t ch = GetByteFromZ80_IT();        // count hi
  uint16_t count = ((uint16_t)ch<<8) | cl;

  // recibir todos los bytes en copy_buffer antes de escribir en bloque. Mas
  // de BUFFSIZE no caben: se reciben igual (para no perder el paso con el
  // Z80), pero se descartan y se devuelve error.
  for (uint16_t i=0; i<count; i++){
    ToggleClock();                         // confirma byte anterior
    uint8_t b = GetByteFromZ80_IT();
    if (i < BUFFSIZE) copy_buffer[i] = b;
  }
  set_SDLed(LED_ON);
  if (h<4 && f_opened[h] && !is_img(h) && count<=BUFFSIZE){      // la imagen virtual es de solo lectura
    int32_t written = (count>0) ? f_handle[h].write(copy_buffer, count) : count;
    if (written == (int32_t)count){
      f_handle[h].sync();
      status = 0x00;
    }
  }

  SendByteToZ80(status);                    // confirma ultimo byte + status
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera.
  reset_commands();
  ToggleClock();                            // toggle final
}

// COMMAND = 57 (0x39) fclose:  cmd + handle(1) -> status
void cmd_f_close(){
  uint8_t status = 0xFF;
  ToggleClock();                           // ACK
  uint8_t h = GetByteFromZ80_IT();         // handle
  if (h<4 && f_opened[h]){
    f_handle_close(h);
    status = 0x00;
  }
  SendByteToZ80(status);                    // confirma handle + status
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera -- F_CLOSE va seguido casi
  // siempre de un GETROW (repintar el listado al salir de un visor), el
  // caso de dos llamadas seguidas casi sin hueco que describe ese
  // comentario.
  reset_commands();
  ToggleClock();                            // toggle final
}

// COMMAND = 59 (0x3B) fstat:  cmd + handle(1) -> tamaño(4 LE) + fecha(2,
// formato FAT de SdFat) + hora(2, formato FAT) + status. El handle debe
// estar ya abierto con CMD_f_open. Pensado para el visor de texto del
// explorador, que asi conoce el tamaño exacto en vez de tener que
// adivinarlo con el relleno de ceros de CMD_f_read.
void cmd_f_stat(){
  uint8_t status = 0xFF;
  uint32_t fsize = 0;
  uint16_t fdate = 0, ftime = 0;
  ToggleClock();                           // ACK
  uint8_t h = GetByteFromZ80_IT();         // handle
  if (is_img(h)){
    fsize = BMP_I16_SIZE;                     // sin fecha: no es un fichero de la SD
    status = 0x00;
  } else if (h<4 && f_opened[h]){
    fsize = f_handle[h].fileSize();
    if (f_handle[h].getCreateDateTime(&fdate, &ftime)) status = 0x00;
  }
  SendByteToZ80((uint8_t)(fsize & 0xFF));         // confirma handle + tamaño byte0 (LSB)
  SendByteToZ80((uint8_t)((fsize>>8) & 0xFF));
  SendByteToZ80((uint8_t)((fsize>>16) & 0xFF));
  SendByteToZ80((uint8_t)((fsize>>24) & 0xFF));   // byte3 (MSB)
  SendByteToZ80((uint8_t)(fdate & 0xFF));
  SendByteToZ80((uint8_t)((fdate>>8) & 0xFF));
  SendByteToZ80((uint8_t)(ftime & 0xFF));
  SendByteToZ80((uint8_t)((ftime>>8) & 0xFF));
  SendByteToZ80(status);                    // confirma ultimo byte + status
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera.
  reset_commands();
  ToggleClock();                            // toggle final
}

// COMMAND = 76 (0x4C) fopen de una imagen BMP o JPG como .I16:
//   cmd + len(1) + nombre ASCII + fit(1) -> handle (0..3) o codigo de error
// Convierte el .BMP (BMP.cpp) o el .JPG baseline (JPG.cpp) -- se distingue por los dos primeros
// bytes del fichero, no por la extension --: escala a 160x100 y reduce a 256 colores, y deja el
// resultado en un handle virtual que se lee con fseek / fread / fstat y se cierra con fclose,
// como si fuera un .I16 de BMP_I16_SIZE bytes (el formato del visor PHOTO). fit: 0 estira, 1
// conserva la proporcion y rellena de negro, 2 conserva la proporcion y recorta. La conversion
// tarda (se lee el fichero dos veces): el handle llega al terminar. Solo se mantiene una imagen
// abierta a la vez. Un JPG se decodifica ya reducido (JPG.cpp) y respeta la orientacion EXIF.
//   0..3  handle
//   0xFF  no se puede abrir (no existe)
//   0xFE  imagen que no se puede convertir (detalle en /MAN/BMPERR.TXT: LOAD THEN PRINT "*BMPERR")
//   0xFD  sin memoria
//   0xFC  no hay handle libre, o ya hay una imagen abierta
class SdBmpReader : public BmpReader {
public:
  explicit SdBmpReader(FsFile& f) : f_(f) {}
  uint32_t size() override { return f_.fileSize(); }
  bool seek(uint32_t pos) override { return f_.seekSet(pos); }
  int read(uint8_t* dst, int n) override {
    set_SDLed((millis() % 64) > 32);
    int r = f_.read(dst, n);
    return r > 0 ? r : 0;
  }
private:
  FsFile& f_;
};

#define BMP_ERR_FILE "/MAN/BMPERR.TXT"

void cmd_f_open_img(){
  uint8_t result = 0xFF;
  BmpError err;
  err.msg[0] = 0;
  check_SD();
  set_SDLed(LED_ON);
  ToggleClock();                          // ACK del byte de comando

  uint8_t name_len = GetByteFromZ80_IT();
  for (uint8_t i=0; i<name_len; i++){
    ToggleClock();                        // confirma byte anterior
    uint8_t b = GetByteFromZ80_IT();
    if (i < MAX_PARAM_LEN-1) params[i] = (char)b;
  }
  params[name_len < MAX_PARAM_LEN-1 ? name_len : MAX_PARAM_LEN-1] = 0;
  ToggleClock();
  uint8_t fit = GetByteFromZ80_IT();

  if (params[0]!='/') snprintf(tmp, MAX_FILENAME_LEN, "%s%s", current_dir, params);
  else snprintf(tmp, MAX_FILENAME_LEN, "%s", params);

  int h = -1;
  for (int i=0; i<4; i++) if (!f_opened[i]){ h=i; break; }
  FsFile f;
  if (img_buf || h < 0){
    result = 0xFC;
    strcpy(err.msg, h < 0 ? "NO FREE FILE HANDLE" : "AN IMAGE IS ALREADY OPEN");
  } else if (!sd.exists(tmp) || !f.open(tmp, O_RDONLY)){
    log_0("fopen_img: %s no existe", tmp);
  } else {
    uint8_t magic[2] = {0, 0};
    f.read(magic, 2);
    bool isJpg = magic[0] == 0xFF && magic[1] == 0xD8;
    bool isBmp = magic[0] == 'B' && magic[1] == 'M';
    if (!isJpg && !isBmp){
      result = 0xFE;
      strcpy(err.msg, "NOT A BMP OR JPG FILE");
      log_0("IMG %s: %s", tmp, err.msg);
    } else {
      uint8_t* img = (uint8_t*)malloc(BMP_I16_SIZE);
      void* w = malloc(isJpg ? sizeof(JpgWork) : sizeof(BmpWork));
      if (img && w){
        SdBmpReader rd(f);
        uint32_t st = millis();
        bool ok = isJpg ? jpg_to_i16(rd, fit, img, *(JpgWork*)w, err)
                        : bmp_to_i16(rd, fit, img, *(BmpWork*)w, err);
        log_0("%s %s: %s, %lu ms", isJpg ? "JPG" : "BMP", tmp, ok ? "ok" : err.msg, millis() - st);
        if (ok){
          img_buf = img;
          img = nullptr;
          img_h = (uint8_t)h;
          img_pos = 0;
          f_opened[h] = true;
          f_path[h][0] = 0;                 // no va a los snapshots
          result = (uint8_t)h;
        } else {
          result = 0xFE;
        }
      } else {
        result = 0xFD;
        strcpy(err.msg, "OUT OF MEMORY");
      }
      if (w) free(w);
      if (img) free(img);
    }
    f.close();
  }

  if (result == 0xFF){
    // no existe: como fopen, sin informe
  } else if (result < 4){
    if (sd.exists(BMP_ERR_FILE)) sd.remove(BMP_ERR_FILE);
  } else if (Dfile.open(BMP_ERR_FILE, O_CREAT|O_WRITE|O_TRUNC)){
    Dfile.print("ERROR IN BMP FILE\n");
    Dfile.print(tmp);
    Dfile.print("\n");
    Dfile.print(err.msg);
    Dfile.print("\n");
    Dfile.close();
  }

  SendByteToZ80(result);                  // confirma el ultimo byte + handle o error
  // reset_commands() ANTES del ToggleClock() final: ver comentario en cmd_opendir2
  reset_commands();
  ToggleClock();                          // toggle final
}

// --- Puente de red (BBS/telnet) --------------------------------------------
// El MCU es aqui un tubo tonto: lee y escribe en los dos buffers circulares
// que comparte con el modulo WiFi (ver WIFI_HANDLER.cpp). El socket, el
// destino y los comandos AT viven en el ESP32, asi que desde el Z80 esto se
// parece a un puerto serie con un modem ya conectado delante.
//
// Contrato completo (y el codigo Z80 de referencia) en
// claude/planning/net_bridge_emulator.md -- el emulador implementa lo mismo.

// 66 (0x42) NET_READ
//   Z80 -> MCU:  max
//   MCU -> Z80:  count, data[count], avail, status
// Con max=0 no transfiere nada y sirve de "¿hay algo?" barato: avail dice
// cuantos quedan y status refresca el estado de la conexion.
void cmd_net_read(){
  ToggleClock();                            // ACK
  uint8_t max = GetByteFromZ80_IT();

  uint16_t n = net_bridge_read(copy_buffer, max);
  if (n > 0) LAT_NET_READ();                // medidas de latencia (LATSTATS.h)
  SendByteToZ80((uint8_t)n);                // confirma 'max' + envia count
  for (uint16_t i=0; i<n; i++)
    SendByteToZ80(copy_buffer[i]);

  uint16_t avail = net_bridge_available();
  SendByteToZ80((avail > 255) ? 255 : (uint8_t)avail);
  SendByteToZ80(net_bridge_status());
  // reset_commands() ANTES del ToggleClock() final: ver comentario en
  // cmd_opendir2 sobre la ventana de carrera.
  reset_commands();
  ToggleClock();                            // toggle final
}

// 67 (0x43) NET_WRITE
//   Z80 -> MCU:  count, data[count]
//   MCU -> Z80:  accepted, status
// `accepted` puede ser MENOR que count si el buffer de salida esta lleno: el
// Z80 tiene que reenviar el resto, no darlo por enviado.
void cmd_net_write(){
  ToggleClock();                            // ACK
  uint8_t count = GetByteFromZ80_IT();

  for (uint16_t i=0; i<count; i++){
    ToggleClock();                          // confirma byte anterior
    copy_buffer[i] = GetByteFromZ80_IT();
  }

  uint16_t accepted = (count > 0) ? net_bridge_write(copy_buffer, count) : 0;
  if (accepted > 0) LAT_NET_WRITE();        // medidas de latencia (LATSTATS.h)
  SendByteToZ80((uint8_t)accepted);         // confirma ultimo byte + accepted
  SendByteToZ80(net_bridge_status());
  reset_commands();
  ToggleClock();                            // toggle final
}

// --- Carga de snapshots .Z81 -----------------------------------------------
// COMMAND = 75 (0x4B) LOAD *Z81 "fichero.Z81" con el monitor del depurador
// Z80 -> MCU: 75, longitud, nombre (como CMD_load). MCU -> Z80: estado
// (0 = lanzar la trampa: el MCU lo carga al parar; 1 no existe el fichero,
// 2 sin [MEMORY], 3 fichero mal hecho, 10 = no se puede cargar ahora: sin
// el monitor /SYS/DEBUG.BIN, con el depurador parado o con un snapshot o una
// carga en curso) y el modo de interrupcion (IM). Lee el fichero entero
// antes de contestar (ver dbg_z81_prepare). Hasta la v1.6 habia ademas un
// cargador propio, el comando 70, para cuando no habia monitor; se quito.
void cmd_loadZ81dbg(){
  char file_name[MAX_FILENAME_LEN];

  set_SDLed(LED_ON);
  check_SD();
  ToggleClock();
  param_len = GetByteFromZ80();
  for (uint8_t i=0; i<param_len; i++){
    ToggleClock();
    char ch = GetByteFromZ80() & 0b01111111;
    params[i] = (char) asc81_to_ascii[ch];
  }
  params[param_len] = 0;
  if (params[0]!='/'){
    strcpy(file_name,current_dir);
    strcat(file_name,params);
  } else {
    strcpy(file_name,params);
  }

  uint8_t im = 1;
  uint8_t st = dbg_z81_prepare(file_name, &im);
  if (st) log_0("LOAD *Z81 (monitor): %s, error %d", file_name, st);
  set_SDLed(LED_OFF);
  SendByteToZ80(st);
  SendByteToZ80(im);
  reset_commands();
  ToggleClock();
}

// reserved codes for future
void cmd_spare(){
  log_0("Command not recognized: %s",command_active);
  ToggleClock();
  SendByteToZ80(1);  // ... and Status
  reset_commands();
}

// 77 (0x4D) MOUSE: el raton Bluetooth (lo alimenta el ESP32 con CMD_MOUSE; ver MOUSE.h y claude/planning/raton_bluetooth.md)
//   Z80 -> MCU:  op
//   op 0  LEER     MCU -> Z80:  x, y, botones, dx, dy, rueda, estado      (7 bytes)
//        x (0..255) e y (0..191): posicion absoluta; botones: bit0 izq, bit1 der, bit2 centro;
//        dx, dy y rueda: lo movido DESDE LA LECTURA ANTERIOR (con signo, saturado a -128..127; se ponen a cero al leer);
//        estado: bit0 = ha llegado algo del raton desde que arranco el MCU, bit1 = hay datos nuevos desde la lectura anterior.
//   op 1  CENTRAR  MCU -> Z80:  estado     (pone el cursor en el centro)
//   op 2  CONFIG   Z80 -> MCU:  max_x, max_y, div     MCU -> Z80:  estado     (rango de la pantalla y cuentas del raton por pixel; 0 = no cambiar)
//   op 3  BLE ORDEN  Z80 -> MCU:  orden, argumento     MCU -> Z80:  0 = aceptada, 0x80 = orden no valida
//        orden: 1 pair (argumento = segundos de la ventana, 0 = 60), 2 connect, 3 forget, 4 on, 5 off. La recoge el ESP32 en ~0,5 s.
//   op 4  BLE ESTADO  MCU -> Z80:  estado, segundos     estado: bit0 conectado, bit1 emparejando, bit2 activado, bit3 hay raton guardado, bit7 el ESP32 ya contesto
//   op 5  BLE TEXTO   MCU -> Z80:  16 caracteres ZX81 (CONNECTED, PAIRING 45S, SEARCHING, DISABLED, NO MOUSE, NO WIFI MODULE) y un estado = 0
//   Cualquier otro op: estado = 0x80.
// Handshake como NET_READ/NET_WRITE: un ToggleClock por byte recibido (o el SendByteToZ80 que lo confirma) y el toggle final.
static int8_t sat8(int16_t v) { return v < -128 ? -128 : (v > 127 ? 127 : (int8_t)v); }

void cmd_mouse(){
  ToggleClock();                            // ACK del comando
  uint8_t op = GetByteFromZ80_IT();

  if (op == 0) {
    const MouseState m = mouse_get();
    int16_t dx, dy;
    mouse_take_motion(&dx, &dy);
    const int16_t wheel = mouse_wheel_take();
    const uint8_t status = (m.frames ? 1 : 0) | (mouse_take_new() ? 2 : 0);
    SendByteToZ80((uint8_t)m.x);            // confirma 'op' + primer byte
    SendByteToZ80((uint8_t)m.y);
    SendByteToZ80(m.buttons);
    SendByteToZ80((uint8_t)sat8(dx));
    SendByteToZ80((uint8_t)sat8(dy));
    SendByteToZ80((uint8_t)sat8(wheel));
    SendByteToZ80(status);
  } else if (op == 1) {
    mouse_center();
    SendByteToZ80(mouse_get().frames ? 1 : 0);
  } else if (op == 2) {
    ToggleClock();                          // confirma 'op'
    uint8_t max_x = GetByteFromZ80_IT();
    ToggleClock();
    uint8_t max_y = GetByteFromZ80_IT();
    ToggleClock();
    uint8_t div = GetByteFromZ80_IT();
    mouse_config(max_x, max_y, div);
    SendByteToZ80(mouse_get().frames ? 1 : 0);   // confirma el ultimo byte + estado
  } else if (op == 3) {                     // BLE: dejar una orden para el ESP32 (se entrega en su siguiente CMD_BLE, ~0,5 s)
    ToggleClock();                          // confirma 'op'
    uint8_t order = GetByteFromZ80_IT();
    ToggleClock();
    uint8_t arg = GetByteFromZ80_IT();
    SendByteToZ80(mouse_ble_order(order, arg) ? 0 : 0x80);   // confirma el ultimo byte + resultado
  } else if (op == 4) {                     // BLE: estado que cuenta el ESP32
    SendByteToZ80(mouse_ble_state());       // confirma 'op' + estado (BLE_ST_*; bit7 = el ESP32 ya contesto alguna vez)
    SendByteToZ80(mouse_ble_pair_left());   // segundos que quedan de la ventana de emparejado
  } else if (op == 5) {                     // BLE: el estado como TEXTO de 16 caracteres ZX81 (LOAD *MOUSE TO A$), mas un byte de estado = 0
    char txt[17];
    ble_text(BLE_DEV_MOUSE, txt);           // MOUSE.cpp: el mismo texto de siempre (es el comun con el op 5 del comando 78)
    for (uint8_t i = strlen(txt); i < 16; i++) txt[i] = ' ';
    for (uint8_t i = 0; i < 16; i++) SendByteToZ80(asc_to_asc81[(uint8_t)txt[i]]);   // el primero confirma 'op'
    SendByteToZ80(0);                       // estado
  } else {
    SendByteToZ80(0x80);
  }
  // reset_commands() ANTES del ToggleClock() final: ver comentario en cmd_opendir2 sobre la ventana de carrera.
  reset_commands();
  ToggleClock();                            // toggle final
}

// 78 (0x4E) BTDEV: el teclado y el gamepad Bluetooth (los alimenta el ESP32 con CMD_KEYB, CMD_PAD y CMD_BLE; ver PAD.h, MOUSE.h y
// claude/planning/teclado_gamepad_plan.md). Mismo handshake que el 77 (cmd_mouse).
//   Z80 -> MCU:  op
//   op 0  PAD LEER   MCU -> Z80:  botones lo, botones hi, cruceta, lx, ly, rx, ry, lt, rt, estado     (10 bytes)
//        botones: bit0 A, 1 B, 2 X, 3 Y, 4 LB, 5 RB, 6 LT, 7 RT, 8 SELECT, 9 START, 10 L3, 11 R3, 12 HOME; cruceta: bit0 arriba, 1 abajo, 2 izq, 3 der;
//        ejes con signo (-127..127, hacia abajo positivo), gatillos 0..255; todo a cero si no hay mando.
//        estado: bit0 conectado (trama hace < 300 ms), bit1 ha cambiado algo desde la lectura anterior.
//   op 1  PAD TECLAS   Z80 -> MCU:  n, n codigos     MCU -> Z80:  estado
//        la tecla de cada boton, del bit 0 al n-1 (los demas no cambian); n = 0 vuelve a los de por defecto. Codigos en PAD.h: los caracteres
//        ZX81 de LOAD *JOY, 0 = ninguna, 128 = ESPACIO, 19 ("<") o 118 = NEW LINE, 23 ("*") = SHIFT, 255 = el fuego de LOAD *JOY.
//        Por defecto A y B = 255, START = 19.
//   op 2  PAD COMO TECLAS   Z80 -> MCU:  0/1     MCU -> Z80:  estado     (activado por defecto)
//   op 3  BLE ORDEN   Z80 -> MCU:  dispositivo, orden, argumento     MCU -> Z80:  0 aceptada / 0x80 no valida
//        dispositivo: 0 raton, 1 teclado, 2 gamepad; orden: 1 pair (argumento = segundos, 0 = los de por defecto), 2 connect, 3 forget, 4 on, 5 off,
//        y para el teclado 6 modo texto, 7 modo juego. La recoge el ESP32 en su siguiente CMD_BLE (una pendiente por dispositivo).
//   op 4  BLE ESTADO   Z80 -> MCU:  dispositivo     MCU -> Z80:  estado, segundos     (los bits del op 4 del 77; 0, 0 si el dispositivo no vale)
//   op 5  BLE TEXTO    Z80 -> MCU:  dispositivo     MCU -> Z80:  16 caracteres ZX81 y un estado (0; 0x80 si el dispositivo no vale)
//        CONNECTED, PAIRING 45S, PASSKEY 123456 (el teclado espera que se teclee esa clave), SEARCHING, DISABLED, NO MOUSE / NO KEYBOARD /
//        NO GAMEPAD, NO WIFI MODULE
//   op 6  TECLADO MODO   Z80 -> MCU:  0 texto / 1 juego     MCU -> Z80:  estado     (deja la orden 6/7 del teclado para el ESP32)
//        255 = solo consultar (no manda nada): MCU -> Z80 los flags de la ultima trama del teclado: bit0 conectado, bit1 modo juego,
//        bit2 distribucion US (un ESP32 viejo no manda el bit2); 0 si no hay teclado. Un STM32 viejo contesta bit7 = no valido.
//   op 7  PAD TECLAS con direcciones (LOAD *PAD "cadena")   Z80 -> MCU:  n (0-17), n codigos     MCU -> Z80:  estado
//        en el orden ARRIBA, ABAJO, IZQUIERDA, DERECHA, A, B, X, Y, LB, RB, LT, RT, SELECT, START, L3, R3, HOME; los que pasan de n no cambian;
//        n = 0 vuelve a los de por defecto (direcciones y botones). Codigos del op 1; 255 en una direccion = esa direccion de LOAD *JOY.
//        Por defecto las direcciones son 255, asi que sin configurar el mando va como LOAD *JOY.
//   op 8  TECLADO DISTRIBUCION   Z80 -> MCU:  0 espanola / 1 US     MCU -> Z80:  estado     (deja la orden 8/9 del teclado para el ESP32,
//        que la guarda en su NVS). 255 = solo consultar, igual que en el op 6.
//   op 9  JOY LEER   MCU -> Z80:  5 caracteres ZX81 y un estado (0)     las teclas del joystick DB9 (LOAD *JOY / comando 21) en su orden:
//        ARRIBA, ABAJO, IZQUIERDA, DERECHA, FUEGO; 0 = ESPACIO, nunca con el bit 7. Un STM32 viejo contesta 0x80 (y el toggle final): el bit 7
//        del primer byte dice que no lo sabe leer. Lo usan LOAD *JOY y LOAD *JOY TO A$ de la ROM.
//   op 10 PAD TECLAS LEER   MCU -> Z80:  n (17), los n codigos del op 7 y un estado (bit0 = mando conectado)
//        en el orden del op 7 (ARRIBA, ABAJO, IZQUIERDA, DERECHA, A, B, X, Y, LB, RB, LT, RT, SELECT, START, L3, R3, HOME) y con sus codigos
//        (0 ninguna, 128 ESPACIO, 255 como LOAD *JOY...). El primer byte es n y no un codigo porque los codigos pueden llevar el bit 7:
//        un STM32 viejo contesta 0x80 (y el toggle final).
//   Cualquier otro op: 0x80.
//   "estado" de los ops 1, 2, 6, 7 y 8: bit0 = el mando (1, 2, 7) o el teclado (6, 8) esta conectado; bit7 = algun parametro no valido.
void cmd_btdev(){
  ToggleClock();                            // ACK del comando
  uint8_t op = GetByteFromZ80_IT();

  if (op == 0) {
    const PadState p = pad_get();
    const uint8_t status = (pad_connected() ? 1 : 0) | (pad_take_new() ? 2 : 0);
    SendByteToZ80((uint8_t)(p.buttons & 0xFF));   // confirma 'op' + primer byte
    SendByteToZ80((uint8_t)(p.buttons >> 8));
    SendByteToZ80(p.dpad);
    SendByteToZ80((uint8_t)p.lx);
    SendByteToZ80((uint8_t)p.ly);
    SendByteToZ80((uint8_t)p.rx);
    SendByteToZ80((uint8_t)p.ry);
    SendByteToZ80(p.lt);
    SendByteToZ80(p.rt);
    SendByteToZ80(status);
  } else if (op == 1) {
    ToggleClock();                          // confirma 'op'
    uint8_t n = GetByteFromZ80_IT();
    uint8_t codes[PAD_NBUTTONS];
    for (uint8_t i = 0; i < n; i++) {       // se leen todos aunque sobren, para no perder el paso del handshake
      ToggleClock();
      uint8_t c = GetByteFromZ80_IT();
      if (i < PAD_NBUTTONS) codes[i] = c;
    }
    bool ok = n <= PAD_NBUTTONS;
    if (n == 0) pad_keys_defaults();
    else if (!pad_set_keys(n > PAD_NBUTTONS ? PAD_NBUTTONS : n, codes)) ok = false;
    joycfg_save();                          // que siga despues de apagar (/SYS/JOYPAD.CFG)
    SendByteToZ80((pad_connected() ? 1 : 0) | (ok ? 0 : 0x80));   // confirma el ultimo byte + estado
  } else if (op == 2) {
    ToggleClock();                          // confirma 'op'
    uint8_t on = GetByteFromZ80_IT();
    if (on <= 1) pad_keys_enable(on == 1);
    SendByteToZ80((pad_connected() ? 1 : 0) | (on <= 1 ? 0 : 0x80));
  } else if (op == 3) {                     // BLE: dejar una orden para el ESP32
    ToggleClock();                          // confirma 'op'
    uint8_t dev = GetByteFromZ80_IT();
    ToggleClock();
    uint8_t order = GetByteFromZ80_IT();
    ToggleClock();
    uint8_t arg = GetByteFromZ80_IT();
    SendByteToZ80(ble_order(dev, order, arg) ? 0 : 0x80);   // confirma el ultimo byte + resultado
  } else if (op == 4) {                     // BLE: estado que cuenta el ESP32
    ToggleClock();                          // confirma 'op'
    uint8_t dev = GetByteFromZ80_IT();
    SendByteToZ80(ble_state(dev));          // confirma 'dev' + estado (0 si no vale)
    SendByteToZ80(ble_pair_left(dev));
  } else if (op == 5) {                     // BLE: el estado como texto de 16 caracteres ZX81, mas un byte de estado
    ToggleClock();                          // confirma 'op'
    uint8_t dev = GetByteFromZ80_IT();
    char txt[17];
    ble_text(dev, txt);
    for (uint8_t i = strlen(txt); i < 16; i++) txt[i] = ' ';
    for (uint8_t i = 0; i < 16; i++) SendByteToZ80(asc_to_asc81[(uint8_t)txt[i]]);   // el primero confirma 'dev'
    SendByteToZ80(dev < BLE_NDEV ? 0 : 0x80);
  } else if (op == 6) {                     // modo del teclado: la orden 6/7 para el ESP32
    ToggleClock();                          // confirma 'op'
    uint8_t mode = GetByteFromZ80_IT();
    if (mode == 255) { SendByteToZ80(keyb_flags() & 0x07); reset_commands(); ToggleClock(); return; }   // solo consultar
    bool ok = mode <= 1 && ble_order(BLE_DEV_KEYB, mode ? BLE_ORD_KB_GAME : BLE_ORD_KB_TEXT, 0);
    SendByteToZ80((keyb_connected() ? 1 : 0) | (ok ? 0 : 0x80));
  } else if (op == 8) {                     // distribucion del teclado: la orden 8/9 para el ESP32
    ToggleClock();                          // confirma 'op'
    uint8_t lay = GetByteFromZ80_IT();
    if (lay == 255) { SendByteToZ80(keyb_flags() & 0x07); reset_commands(); ToggleClock(); return; }   // solo consultar
    bool ok = lay <= 1 && ble_order(BLE_DEV_KEYB, lay ? BLE_ORD_KB_US : BLE_ORD_KB_ES, 0);
    SendByteToZ80((keyb_connected() ? 1 : 0) | (ok ? 0 : 0x80));
  } else if (op == 7) {                     // teclas del mando, direcciones incluidas
    ToggleClock();                          // confirma 'op'
    uint8_t n = GetByteFromZ80_IT();
    uint8_t codes[PAD_NDIRS + PAD_ALL_BUTTONS];
    for (uint8_t i = 0; i < n; i++) {       // se leen todos aunque sobren, para no perder el paso del handshake
      ToggleClock();
      uint8_t c = GetByteFromZ80_IT();
      if (i < sizeof codes) codes[i] = c;
    }
    bool ok = n <= sizeof codes;
    if (!pad_set_all(n > sizeof codes ? sizeof codes : n, codes)) ok = false;
    joycfg_save();                          // que siga despues de apagar (/SYS/JOYPAD.CFG)
    SendByteToZ80((pad_connected() ? 1 : 0) | (ok ? 0 : 0x80));   // confirma el ultimo byte + estado
  } else if (op == 10) {                    // teclas del mando, en el orden del op 7
    uint8_t codes[PAD_NDIRS + PAD_ALL_BUTTONS];
    pad_get_all(codes);
    SendByteToZ80(sizeof codes);            // confirma 'op': n = 17
    for (uint8_t i = 0; i < sizeof codes; i++) SendByteToZ80(codes[i]);
    SendByteToZ80(pad_connected() ? 1 : 0); // estado
  } else if (op == 9) {                     // teclas del joystick DB9 (las de LOAD *JOY)
    for (uint8_t i = 0; i < 5; i++) SendByteToZ80(joy_codes[i] & 0x7F);   // el primero confirma 'op'
    SendByteToZ80(0);                       // estado
  } else {
    SendByteToZ80(0x80);
  }
  // reset_commands() ANTES del ToggleClock() final: ver comentario en cmd_opendir2 sobre la ventana de carrera.
  reset_commands();
  ToggleClock();                            // toggle final
}

command_handler commands[] = {
  cmd_nop,              //0
  cmd_ver,              //1
  cmd_pwd,              //2
  cmd_cd,               //3
  cmd_del,              //4
  cmd_mkdir,            //5
  cmd_rmdir,            //6
  cmd_move,             //7
  cmd_copy,             //8
  cmd_load,             //9
  cmd_save,             //10
  cmd_type,            //11
  cmd_dir_open,         //12
  cmd_get_next_char,    //13
  cmd_free_txt,         //14
  cmd_free,             //15
  cmd_opendir2,         //16
  cmd_getrowlen,        //17
  cmd_getrow,           //18
  cmd_enable_mc45,      //19
  cmd_disable_mc45,     //20
  cmd_joy,              //21
  cmd_spare,            //22 (0x16) -- reserved for the documented but never
                         // implemented BINARY_SAY MCU command; do not reuse
                         // (see cmd_binary_say note near cmd_say if it's ever
                         // added for real -- the emulator already treats 0x16
                         // as CMD_binary_say, so this slot must match it).
  cmd_say,              //23
  cmd_AY_set_reg,       //24   
  cmd_AY_get_reg,       //25
  cmd_AY_play,          //26
  cmd_sel_128_chars,    //27
  cmd_sel_64_chars,     //28
  cmd_fullpaging,       //29
  cmd_halfpaging,       //30
  cmd_get_fpga_version, //31 (0x1F)
  cmd_getbyte,          //32
  cmd_setbyte,          //33
  
  cmd_play_VGM,         //34
  cmd_stop_VGM,         //35
  cmd_pause_VGM,        //36
  cmd_cont_VGM,         //37
  cmd_loop_VGM,         //38
  
  cmd_spare,
  
  cmd_load_PEG,         //40
  cmd_play_PEG,         //41
  cmd_stop_PEG,         //42
  cmd_pause_PEG,        //43
  cmd_cont_PEG,         //44
  cmd_sdload_PEG,       //45
  
  cmd_enable_ich_table, //46
  cmd_disable_ich_table,//47
  cmd_enable_48K,   //48
  cmd_disable_48K,  //49
  cmd_rtc,              //50
  cmd_spare,            //51
  cmd_bat,              //52
  cmd_f_open,           //53
  cmd_f_seek,           //54
  cmd_f_read,           //55
  cmd_f_write,          //56
  cmd_f_close,          //57
  cmd_f_open_zx81,      //58 (0x3A) fopen con nombre en codigo ZX81
  cmd_f_stat,           //59 (0x3B) fstat: tamaño + fecha/hora de creacion
  cmd_enable_dst,       //60 (0x3C) LOAD *SUMMER
  cmd_disable_dst,      //61 (0x3D) LOAD *SUMMER STOP
  cmd_ntp_setserver,    //62 (0x3E) LOAD *NTP="<server>"
  cmd_ntp_setoffset,    //63 (0x3F) LOAD *NTP [+|-]<n>
  cmd_ntp_sync,         //64 (0x40) LOAD *NTP (fuerza sincronizacion)
  cmd_sel_256_chars,    //65 (0x41) LOAD *256C
  cmd_net_read,         //66 (0x42) puente de red: leer lo recibido
  cmd_net_write,        //67 (0x43) puente de red: enviar
  cmd_romlock_on,       //68 (0x44) LOAD *ROMLOCK
  cmd_romlock_off,      //69 (0x45) LOAD *ROMLOCK STOP
  cmd_spare,            //70 (0x46) libre (era el LOAD *Z81 sin monitor; se quito en la v1.7)
  cmd_f_create,         //71 (0x47) fcreate: crea/vacia y abre, nombre ASCII
  cmd_f_create_zx81,    //72 (0x48) fcreate con nombre en codigo ZX81
  cmd_dbg_break,        //73 (0x49) depurador: el programa se ha parado (DEBUGGER.cpp)
  cmd_dbg_poll,         //74 (0x4A) depurador: resultado y siguiente peticion
  cmd_loadZ81dbg,       //75 (0x4B) LOAD *Z81 con el monitor del depurador
  cmd_f_open_img,       //76 (0x4C) fopen de un BMP convertido a .I16 (BMP.cpp)
  cmd_mouse,            //77 (0x4D) el raton Bluetooth: leer, centrar, configurar (ver cmd_mouse)
  cmd_btdev,            //78 (0x4E) el teclado y el gamepad Bluetooth (ver cmd_btdev)
  cmd_spare             // usado como terminador, dejar siempre aqui un spare
};
