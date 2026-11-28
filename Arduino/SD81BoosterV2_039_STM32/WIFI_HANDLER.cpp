#include "WIFI_HANDLER.h"
#include "MOUSE.h"
#include "PAD.h"
#include "WIFI_PROTOCOL.h"
#include "SD_handle.h"
#include "GLOBALS.h"
#include "RTC.h"
#include "DEBUGGER.h"
#include "COMMS.h"                         // vkeys_set (el teclado virtual de la web)
#include "LATSTATS.h"

// Todas las peticiones las inicia el ESP32; el STM32 solo responde. Handles
// propios (independientes de f_handle[]/f_opened[], que usa el interprete de
// comandos BASIC existente - no deben competir por los mismos slots).

#define WIFI_SERIAL             Serial1
#define WIFI_BAUD                921600
#define WIFI_FRAME_TIMEOUT_MS    200    // margen maximo entre bytes de una misma trama
#define WIFI_NUM_HANDLES         2

static FsFile wifi_handle[WIFI_NUM_HANDLES];
static bool   wifi_handle_used[WIFI_NUM_HANDLES];

static uint8_t rx_payload[WIFI_PROTO_MAX_FRAME_PAYLOAD];
static uint8_t tx_payload[WIFI_PROTO_MAX_FRAME_PAYLOAD];

// --- Puente de red (BBS/telnet) --------------------------------------------
// Dos buffers circulares y nada mas: aqui no se interpreta NADA de lo que
// pasa. El socket, el destino y los comandos AT viven en el ESP32; el STM32
// es un tubo entre el UART y los comandos MCU del Z80 (66/67).
#define NET_BUF_SIZE   2048            // potencia de 2: la mascara sale gratis
#define NET_BUF_MASK   (NET_BUF_SIZE-1)

static uint8_t  net_rx_buf[NET_BUF_SIZE];   // ESP32 -> Z80
static uint16_t net_rx_head = 0, net_rx_tail = 0;
static uint8_t  net_tx_buf[NET_BUF_SIZE];   // Z80 -> ESP32
static uint16_t net_tx_head = 0, net_tx_tail = 0;

static uint8_t  net_status = NET_ST_IDLE;

// Secuencia alternante, un bit por sentido. `net_seq_in` es la ultima
// secuencia ACEPTADA del ESP32; `net_seq_out` la de los datos que estamos
// ofreciendo y que aun no nos han confirmado.
//
// net_seq_in arranca en true a proposito, al CONTRARIO del primer valor que
// mandara el ESP32 (false): si empezara igual, la primera trama con datos se
// tomaria por un reintento y se descartaria. El mismo cuidado hay que tenerlo
// en el otro extremo (ver seq_in_last en el ESP32).
static bool net_seq_in  = true;
static bool net_seq_out = false;
// Bytes de net_tx que ya viajaron en la trama anterior y siguen sin ack: no
// se descartan hasta que el ESP32 los confirma, para que un reintento por
// timeout los vuelva a ofrecer intactos.
static uint16_t net_tx_inflight = 0;

static inline uint16_t net_rx_used() { return (uint16_t)((net_rx_head - net_rx_tail) & NET_BUF_MASK); }
static inline uint16_t net_rx_free() { return (uint16_t)(NET_BUF_MASK - net_rx_used()); }
static inline uint16_t net_tx_used() { return (uint16_t)((net_tx_head - net_tx_tail) & NET_BUF_MASK); }
static inline uint16_t net_tx_free() { return (uint16_t)(NET_BUF_MASK - net_tx_used()); }

void wifi_handler_init() {
  WIFI_SERIAL.setRx(UART_RX);
  WIFI_SERIAL.setTx(UART_TX);
  WIFI_SERIAL.begin(WIFI_BAUD);
  for (int i = 0; i < WIFI_NUM_HANDLES; i++) wifi_handle_used[i] = false;
  log_1("WiFi handler listo en UART1 (%d baud)", WIFI_BAUD);
}

static int wifi_read_byte(uint32_t timeout_ms) {
  uint32_t start = millis();
  while (!WIFI_SERIAL.available()) {
    if (millis() - start > timeout_ms) return -1;
  }
  return WIFI_SERIAL.read();
}

static void wifi_send_frame(uint8_t cmd, const uint8_t* payload, uint16_t len) {
  static uint8_t buf[3 + WIFI_PROTO_MAX_FRAME_PAYLOAD];
  buf[0] = cmd;
  buf[1] = (uint8_t)(len & 0xFF);
  buf[2] = (uint8_t)(len >> 8);
  if (len > 0) memcpy(&buf[3], payload, len);
  uint8_t crc = wifi_proto_crc8(buf, 3 + len);
  WIFI_SERIAL.write(WIFI_PROTO_SOF);
  WIFI_SERIAL.write(buf, 3 + len);
  WIFI_SERIAL.write(crc);
}

static void send_status_only(uint8_t cmd, uint8_t status) {
  tx_payload[0] = status;
  wifi_send_frame(cmd, tx_payload, 1);
}

// Lee una trama completa ya con el SOF consumido por el llamador. Devuelve
// false si hay timeout o CRC invalido (en CRC invalido ya responde
// CMD_FRAME_ERROR ella misma, para que el ESP32 reenvie).
static bool wifi_read_frame(uint8_t* cmd_out, uint8_t* payload_out, uint16_t* len_out) {
  int cmd    = wifi_read_byte(WIFI_FRAME_TIMEOUT_MS);
  int len_lo = wifi_read_byte(WIFI_FRAME_TIMEOUT_MS);
  int len_hi = wifi_read_byte(WIFI_FRAME_TIMEOUT_MS);
  if (cmd < 0 || len_lo < 0 || len_hi < 0) return false;

  uint16_t len = (uint16_t)len_lo | ((uint16_t)len_hi << 8);
  if (len > WIFI_PROTO_MAX_FRAME_PAYLOAD) return false; // trama absurda, se descarta

  static uint8_t crcbuf[3 + WIFI_PROTO_MAX_FRAME_PAYLOAD];
  crcbuf[0] = (uint8_t)cmd;
  crcbuf[1] = (uint8_t)len_lo;
  crcbuf[2] = (uint8_t)len_hi;
  for (uint16_t i = 0; i < len; i++) {
    int b = wifi_read_byte(WIFI_FRAME_TIMEOUT_MS);
    if (b < 0) return false;
    crcbuf[3 + i] = (uint8_t)b;
  }

  int crc_byte = wifi_read_byte(WIFI_FRAME_TIMEOUT_MS);
  if (crc_byte < 0) return false;

  if ((uint8_t)crc_byte != wifi_proto_crc8(crcbuf, 3 + len)) {
    wifi_send_frame(CMD_FRAME_ERROR, NULL, 0);
    return false;
  }

  *cmd_out = (uint8_t)cmd;
  memcpy(payload_out, &crcbuf[3], len);
  *len_out = len;
  return true;
}

static bool extract_path(const uint8_t* payload, uint16_t len, char* out_path) {
  if (len < 1) return false;
  uint8_t path_len = payload[0];
  if (len < (uint16_t)(1 + path_len)) return false;
  uint8_t n = path_len < (WIFI_PROTO_MAX_PATH - 1) ? path_len : (WIFI_PROTO_MAX_PATH - 1);
  memcpy(out_path, &payload[1], n);
  out_path[n] = 0;
  return true;
}

static int alloc_handle() {
  for (int i = 0; i < WIFI_NUM_HANDLES; i++) if (!wifi_handle_used[i]) return i;
  return -1;
}

// LIST_DIR por paginas: cada peticion trae el indice de la primera entrada
// que quiere (start_index, un byte). Abrir el directorio y saltar
// start_index entradas en cada pagina hacia el listado cuadratico (una
// carpeta de 300 ficheros eran decenas de miles de openNext) y, al pasar de
// 255, el ESP32 volvia a pedir la 0 y el listado no acababa nunca. Ahora el
// directorio se queda abierto entre paginas (el cursor) y se sigue donde se
// quedo si la peticion es la siguiente (start_index el esperado, modulo 256)
// o se repite la anterior (un reintento del ESP32: se vuelve al principio de
// esa pagina). Cualquier otra cosa empieza de cero, como antes.
#define LIST_CURSOR_MS  5000      // un listado abandonado se cierra solo

static FsFile   ls_dir;           // el cursor
static char     ls_path[WIFI_PROTO_MAX_PATH];
static uint8_t  ls_next;          // start_index de la pagina siguiente
static uint8_t  ls_last;          // start_index de la ultima pagina servida
static uint32_t ls_last_pos;      // posicion del directorio al empezarla
static uint32_t ls_t;

static void list_cursor_close(){ if (ls_dir) ls_dir.close(); }

static void handle_list_dir(const uint8_t* payload, uint16_t len) {
  char path[WIFI_PROTO_MAX_PATH];
  if (len < 2 || !extract_path(payload, len - 1, path)) {
    log_1("WIFI LIST_DIR: extract_path failed");
    send_status_only(CMD_LIST_DIR, ST_IO_ERROR);
    return;
  }
  uint8_t start_index = payload[len - 1];
  log_3("WIFI LIST_DIR: path=%s start_index=%d", path, start_index);

  bool same = ls_dir && millis() - ls_t < LIST_CURSOR_MS && !strcmp(path, ls_path);
  if (same && start_index == ls_next) {
    // la siguiente: el cursor ya esta ahi
  } else if (same && start_index == ls_last) {
    ls_dir.seekSet(ls_last_pos);          // reintento: la misma pagina otra vez
  } else {
    list_cursor_close();
    ls_dir = sd.open(path);
    if (!ls_dir || !ls_dir.isDir()) {
      log_1("WIFI LIST_DIR: not a directory or doesn't exist: %s", path);
      list_cursor_close();
      send_status_only(CMD_LIST_DIR, ST_NOT_FOUND);
      return;
    }
    strcpy(ls_path, path);
    FsFile entry;
    for (uint8_t k = 0; k < start_index && entry.openNext(&ls_dir, O_RDONLY); k++) entry.close();
  }
  ls_last = start_index;
  ls_last_pos = ls_dir.curPosition();

  uint16_t pos = 3;   // 0=status, 1=entry_count, 2=has_more, filled in at the end
  uint8_t count = 0;
  bool has_more = false;
  char name[64];
  FsFile entry;

  // tantas entradas como quepan en la trama (antes, 4 por pagina)
  for (;;) {
    uint32_t here = ls_dir.curPosition();
    if (!entry.openNext(&ls_dir, O_RDONLY)) break;
    entry.getName(name, sizeof(name));
    uint8_t name_len = (uint8_t)strlen(name);
    uint32_t size = entry.size();
    uint8_t flags = entry.isDir() ? WIFI_PROTO_FLAG_DIR : 0;
    entry.close();

    if (pos + 1 + name_len + 4 + 1 > WIFI_PROTO_MAX_FRAME_PAYLOAD) {
      ls_dir.seekSet(here);               // no cabe: sera la primera de la siguiente
      has_more = true;
      break;
    }
    tx_payload[pos++] = name_len;
    memcpy(&tx_payload[pos], name, name_len); pos += name_len;
    memcpy(&tx_payload[pos], &size, 4); pos += 4;
    tx_payload[pos++] = flags;
    count++;
  }

  if (!has_more) list_cursor_close();      // se acabo: el siguiente listado empieza de cero
  ls_next = start_index + count;
  ls_t = millis();
  log_3("WIFI LIST_DIR: count=%d has_more=%d", count, has_more);

  tx_payload[0] = ST_OK;
  tx_payload[1] = count;
  tx_payload[2] = has_more ? 1 : 0;
  wifi_send_frame(CMD_LIST_DIR, tx_payload, pos);
}

static void handle_stat(const uint8_t* payload, uint16_t len) {
  char path[WIFI_PROTO_MAX_PATH];
  if (!extract_path(payload, len, path)) { send_status_only(CMD_STAT, ST_IO_ERROR); return; }

  FsFile f = sd.open(path, O_RDONLY);
  if (!f) { send_status_only(CMD_STAT, ST_NOT_FOUND); return; }

  uint32_t size = f.size();
  uint8_t flags = f.isDir() ? WIFI_PROTO_FLAG_DIR : 0;
  f.close();

  tx_payload[0] = ST_OK;
  memcpy(&tx_payload[1], &size, 4);
  tx_payload[5] = flags;
  wifi_send_frame(CMD_STAT, tx_payload, 6);
}

// Nombre fijo usado por el ESP32 para auto-actualizar su propio firmware
// desde la SD (ver Wifi_module_01.ino, FW_UPDATE_PATH). READ_OPEN/DELETE
// sobre este path no llevan ninguna marca especial en el protocolo - se
// reconoce aqui solo para informar al usuario por la consola y el LED del
// STM32 (los que de verdad ve un usuario normal, no el Monitor Serie del
// ESP32, que no va a tener conectado).
// En la raiz de la SD, no en /SYS - misma convencion que firmware.bin (STM32)
// y SD81.MCS (FPGA), los otros dos ficheros de auto-actualizacion.
#define ESP32_FW_PATH "/ESP32FW.BIN"
// Hasta la v1.6 se llamaba ESP32_FW.BIN, y el ZX81 no tiene "_": no se podia borrar desde el
// ZX81 uno que se hubiera quedado a medias. Un ESP32 viejo sigue pidiendo el nombre de
// antes: si en la SD solo esta el nuevo, se le sirve ese (y su DELETE borra ese)
#define ESP32_FW_OLD_PATH "/ESP32_FW.BIN"

// Si el ESP32 (de antes) pide el nombre viejo y solo esta el nuevo, lo cambia por el nuevo
static void esp32_fw_alias(char* path) {
  if (strcmp(path, ESP32_FW_OLD_PATH) != 0) return;
  if (sd.exists(ESP32_FW_OLD_PATH) || !sd.exists(ESP32_FW_PATH)) return;
  strcpy(path, ESP32_FW_PATH);
}

static bool is_esp32_fw(const char* path) {
  return strcmp(path, ESP32_FW_PATH) == 0 || strcmp(path, ESP32_FW_OLD_PATH) == 0;
}

// Si el ESP32 falla a mitad de la actualizacion (imagen corrupta, error de
// escritura, etc.) nunca llega a pedir DELETE - el fichero se queda en la
// SD para reintentar en el siguiente arranque, pero el STM32 no tiene
// ninguna otra señal de que ha terminado (con error). Sin esto, el LED se
// quedaria parpadeando rosa para siempre. Timeout: si no llega la
// confirmacion de exito (DELETE) en este plazo, se asume fallo.
#define ESP32_UPDATE_TIMEOUT_MS  60000
static bool esp32_update_in_progress = false;
static uint32_t esp32_update_start_ms = 0;

static void handle_read_open(const uint8_t* payload, uint16_t len) {
  char path[WIFI_PROTO_MAX_PATH];
  if (!extract_path(payload, len, path)) { send_status_only(CMD_READ_OPEN, ST_IO_ERROR); return; }

  int h = alloc_handle();
  if (h < 0) { send_status_only(CMD_READ_OPEN, ST_NO_HANDLE_FREE); return; }

  esp32_fw_alias(path);
  if (!wifi_handle[h].open(path, O_RDONLY)) {
    send_status_only(CMD_READ_OPEN, ST_NOT_FOUND);
    return;
  }
  wifi_handle_used[h] = true;

  // Solo se dispara aqui, DESPUES de confirmar que el fichero existe de
  // verdad - el ESP32 pide READ_OPEN de este path en TODOS los arranques
  // (exista o no la actualizacion), asi que disparar esto antes de saber
  // si realmente se abrio encenderia el LED en cada arranque normal.
  if (is_esp32_fw(path)) {
    Serial.println("Updating ESP32 firmware from the SD card...");
    set_blinking(clPINK, 4);
    esp32_update_in_progress = true;
    esp32_update_start_ms = millis();
  }

  uint32_t size = wifi_handle[h].size();
  tx_payload[0] = ST_OK;
  tx_payload[1] = (uint8_t)h;
  memcpy(&tx_payload[2], &size, 4);
  wifi_send_frame(CMD_READ_OPEN, tx_payload, 6);
}

static void handle_read_chunk(const uint8_t* payload, uint16_t len) {
  if (len < 5) { send_status_only(CMD_READ_CHUNK, ST_IO_ERROR); return; }
  uint8_t h = payload[0];
  uint32_t offset; memcpy(&offset, &payload[1], 4);

  if (h >= WIFI_NUM_HANDLES || !wifi_handle_used[h]) {
    send_status_only(CMD_READ_CHUNK, ST_BAD_HANDLE);
    return;
  }

  wifi_handle[h].seekSet(offset);
  int n = wifi_handle[h].read(&tx_payload[3], WIFI_PROTO_CHUNK_SIZE);
  if (n < 0) n = 0;
  uint16_t n16 = (uint16_t)n;
  bool eof = (offset + n16) >= wifi_handle[h].size();

  tx_payload[0] = ST_OK;
  memcpy(&tx_payload[1], &n16, 2);
  tx_payload[3 + n16] = eof ? 1 : 0;
  wifi_send_frame(CMD_READ_CHUNK, tx_payload, 3 + n16 + 1);
}

static void handle_read_close(const uint8_t* payload, uint16_t len) {
  if (len < 1) { send_status_only(CMD_READ_CLOSE, ST_IO_ERROR); return; }
  uint8_t h = payload[0];
  if (h >= WIFI_NUM_HANDLES || !wifi_handle_used[h]) {
    send_status_only(CMD_READ_CLOSE, ST_BAD_HANDLE);
    return;
  }
  wifi_handle[h].close();
  wifi_handle_used[h] = false;
  send_status_only(CMD_READ_CLOSE, ST_OK);
}

static void handle_write_open(const uint8_t* payload, uint16_t len) {
  char path[WIFI_PROTO_MAX_PATH];
  if (!extract_path(payload, len, path)) { send_status_only(CMD_WRITE_OPEN, ST_IO_ERROR); return; }

  int h = alloc_handle();
  if (h < 0) { send_status_only(CMD_WRITE_OPEN, ST_NO_HANDLE_FREE); return; }

  if (!wifi_handle[h].open(path, O_WRONLY | O_CREAT | O_TRUNC)) {
    send_status_only(CMD_WRITE_OPEN, ST_IO_ERROR);
    return;
  }
  wifi_handle_used[h] = true;

  tx_payload[0] = ST_OK;
  tx_payload[1] = (uint8_t)h;
  wifi_send_frame(CMD_WRITE_OPEN, tx_payload, 2);
}

static void handle_write_chunk(const uint8_t* payload, uint16_t len) {
  if (len < 3) { send_status_only(CMD_WRITE_CHUNK, ST_IO_ERROR); return; }
  uint8_t h = payload[0];
  uint16_t dlen; memcpy(&dlen, &payload[1], 2);

  if (h >= WIFI_NUM_HANDLES || !wifi_handle_used[h]) {
    send_status_only(CMD_WRITE_CHUNK, ST_BAD_HANDLE);
    return;
  }
  if ((uint16_t)(3 + dlen) > len) { send_status_only(CMD_WRITE_CHUNK, ST_IO_ERROR); return; }

  size_t written = wifi_handle[h].write(&payload[3], dlen);
  send_status_only(CMD_WRITE_CHUNK, (written == dlen) ? ST_OK : ST_IO_ERROR);
}

static void handle_write_close(const uint8_t* payload, uint16_t len) {
  if (len < 1) { send_status_only(CMD_WRITE_CLOSE, ST_IO_ERROR); return; }
  uint8_t h = payload[0];
  if (h >= WIFI_NUM_HANDLES || !wifi_handle_used[h]) {
    send_status_only(CMD_WRITE_CLOSE, ST_BAD_HANDLE);
    return;
  }

  wifi_handle[h].sync();
  uint32_t total = wifi_handle[h].size();
  wifi_handle[h].close();
  wifi_handle_used[h] = false;

  tx_payload[0] = ST_OK;
  memcpy(&tx_payload[1], &total, 4);
  wifi_send_frame(CMD_WRITE_CLOSE, tx_payload, 5);
}

// Igual que el sync() de dentro de handle_write_close, pero sin cerrar el
// handle - para escritores de larga duracion (p.ej. el log del ESP32, ver
// SD_LOG.cpp) que quieren que el fichero sea legible por otros de forma
// periodica sin perder el progreso reabriendo (WRITE_OPEN siempre trunca).
static void handle_write_sync(const uint8_t* payload, uint16_t len) {
  if (len < 1) { send_status_only(CMD_WRITE_SYNC, ST_IO_ERROR); return; }
  uint8_t h = payload[0];
  if (h >= WIFI_NUM_HANDLES || !wifi_handle_used[h]) {
    send_status_only(CMD_WRITE_SYNC, ST_BAD_HANDLE);
    return;
  }
  wifi_handle[h].sync();
  send_status_only(CMD_WRITE_SYNC, ST_OK);
}

static void handle_delete(const uint8_t* payload, uint16_t len) {
  char path[WIFI_PROTO_MAX_PATH];
  if (!extract_path(payload, len, path)) { send_status_only(CMD_DELETE, ST_IO_ERROR); return; }

  esp32_fw_alias(path);
  FsFile f = sd.open(path, O_RDONLY);
  bool exists = (bool)f;
  bool is_dir = exists && f.isDir();
  if (exists) f.close();

  if (!exists) { send_status_only(CMD_DELETE, ST_NOT_FOUND); return; }

  bool ok = is_dir ? sd.rmdir(path) : sd.remove(path);
  if (ok && is_esp32_fw(path)) {
    Serial.println("ESP32 firmware update completed successfully.");
    set_blinking_off();
    set_status_led_ok();
    esp32_update_in_progress = false;
  }
  send_status_only(CMD_DELETE, ok ? ST_OK : ST_IO_ERROR);
}

static void handle_mkdir(const uint8_t* payload, uint16_t len) {
  char path[WIFI_PROTO_MAX_PATH];
  if (!extract_path(payload, len, path)) { send_status_only(CMD_MKDIR, ST_IO_ERROR); return; }
  bool ok = sd.mkdir(path);
  send_status_only(CMD_MKDIR, ok ? ST_OK : ST_IO_ERROR);
}

// El ESP32 ya calcula la hora local final (UTC + UTCOFFSET + DST, ver
// /SYS/NTP.CFG en WIFI_PROTOCOL.h) - aqui solo se ajusta el RTC, igual que
// hace el comando BASIC "LOAD *RTC=" en COMMANDS.cpp.
static void handle_set_time(const uint8_t* payload, uint16_t len) {
  if (len < 6) { send_status_only(CMD_SET_TIME, ST_IO_ERROR); return; }

  int year = payload[0], month = payload[1], day = payload[2];
  int hours = payload[3], minutes = payload[4], seconds = payload[5];

  if (!isDate(year, month, day) || !isTime(hours, minutes, seconds, 0)) {
    send_status_only(CMD_SET_TIME, ST_IO_ERROR);
    return;
  }

  rtc.setHours(hours);
  rtc.setMinutes(minutes);
  rtc.setSeconds(seconds);
  rtc.setTime(hours, minutes, seconds);

  rtc.setDay(day);
  rtc.setMonth(month);
  rtc.setYear(year);
  rtc.setDate(day, month, year);

  log_1("Reloj actualizado via NTP (WiFi) a %02d/%02d/%02d %02d:%02d:%02d",
        day, month, year, hours, minutes, seconds);

  send_status_only(CMD_SET_TIME, ST_OK);
}

// /SYS/WIFI.CFG ya no tiene un comando dedicado (era CMD_GET_WIFI_CFG,
// retirado por una condicion de carrera SD dificil de depurar entre esta
// funcion y la ISR get_ctrl_reg - ver memoria del proyecto). Se sirve como
// un fichero de texto mas via los comandos genericos READ_OPEN/READ_CHUNK/
// READ_CLOSE, ya manejados por handle_read_open/handle_read_chunk mas
// arriba en este fichero - el ESP32 lo descarga y lo interpreta el mismo.

// --- API para los comandos MCU del Z80 (fase 2) -----------------------------
// De momento solo las usa el modo de prueba de aqui abajo; cmd_net_read /
// cmd_net_write colgaran de estas mismas funciones sin tocar nada del UART.

uint16_t net_bridge_read(uint8_t* dst, uint16_t max) {
  uint16_t n = net_rx_used();
  if (n > max) n = max;
  for (uint16_t i = 0; i < n; i++) {
    dst[i] = net_rx_buf[net_rx_tail];
    net_rx_tail = (uint16_t)((net_rx_tail + 1) & NET_BUF_MASK);
  }
  return n;
}

uint16_t net_bridge_write(const uint8_t* src, uint16_t len) {
  uint16_t n = net_tx_free();
  if (n > len) n = len;
  for (uint16_t i = 0; i < n; i++) {
    net_tx_buf[net_tx_head] = src[i];
    net_tx_head = (uint16_t)((net_tx_head + 1) & NET_BUF_MASK);
  }
  return n;   // puede ser < len: el llamante decide si reintenta el resto
}

uint16_t net_bridge_available() { return net_rx_used(); }
uint8_t  net_bridge_status()    { return net_status; }

// --- NET_POLL ---------------------------------------------------------------
// req:  flags(1B), status(1B), len(1B), data(len)     <- del socket al Z80
// resp: flags(1B), rx_free(1B), len(1B), data(len)    <- del Z80 al socket
//
// El `status` viaja en la PETICION, no en la respuesta: quien conoce el estado
// del socket es el ESP32. El STM32 solo lo memoriza para poder contestarselo
// al Z80 cuando pregunte con los comandos MCU.
static void handle_net_poll(const uint8_t* payload, uint16_t len) {
  LAT_POLL_SCOPE();                         // medidas de latencia (LATSTATS.h): nada si LAT_STATS = 0
  if (len < 3) return;                      // trama corta: ni respondemos, que reintente
  uint8_t  in_flags = payload[0];
  net_status         = payload[1];
  uint16_t in_len   = payload[2];
  if ((uint16_t)(3 + in_len) > len) return;
  if (in_len > WIFI_PROTO_NET_CHUNK) return;

  bool in_seq = (in_flags & WIFI_PROTO_NET_SEQ) != 0;
  bool in_ack = (in_flags & WIFI_PROTO_NET_ACK) != 0;

  // 1) Datos entrantes: solo se consumen si la secuencia CAMBIO. Si el ESP32
  //    esta reintentando (misma secuencia), los bytes ya estan en el buffer y
  //    volver a meterlos los duplicaria.
  //
  //    OJO: cuando in_len==0 NO se toca net_seq_in. Antes se sincronizaba
  //    aqui igual ("no hay nada, pero me quedo con tu bit"), y eso causaba
  //    un bloqueo real: durante los sondeos vacios de antes de que exista
  //    ningun dato, las dos partes convergian a secuencia 0 sin que hubiera
  //    pasado nada -- y como el PRIMER mensaje de verdad tambien sale con
  //    secuencia 0 (net_seq_out nunca se ha tocado todavia), el receptor lo
  //    confundia con el mismo "0" que ya tenia sincronizado del silencio y
  //    lo descartaba como duplicado para siempre, sin ACK posible. La
  //    secuencia solo tiene sentido cuando hay datos que aceptar o
  //    rechazar; en una trama vacia no hay nada que decidir, asi que no se
  //    toca el rastreador.
  if (in_len > 0 && in_seq != net_seq_in) {
    // O caben TODOS o no se acepta ninguno: si nos quedaramos con parte y aun
    // asi avanzasemos la secuencia, el ESP32 los daria por entregados y el
    // resto se perderia en silencio. Al no moverla, reintenta los mismos
    // bytes. El credito de rx_free deberia hacer que esto no pase nunca.
    if (in_len <= net_rx_free()) {
      for (uint16_t i = 0; i < in_len; i++) {
        net_rx_buf[net_rx_head] = payload[3 + i];
        net_rx_head = (uint16_t)((net_rx_head + 1) & NET_BUF_MASK);
      }
      net_seq_in = in_seq;
      LAT_NET_IN();
    }
  }

  // 2) El ack del ESP32 confirma lo que le ofrecimos en la trama anterior.
  //    Hasta ese momento sigue en el buffer, intacto para un reintento.
  if (net_tx_inflight > 0 && in_ack == net_seq_out) {
    net_tx_tail = (uint16_t)((net_tx_tail + net_tx_inflight) & NET_BUF_MASK);
    net_tx_inflight = 0;
    net_seq_out = !net_seq_out;
  }

  // 3) Ofrecer lo siguiente. Si hay algo en vuelo sin confirmar, se reofrece
  //    EXACTAMENTE lo mismo, con la misma secuencia.
  uint16_t out_len;
  if (net_tx_inflight > 0) {
    out_len = net_tx_inflight;
  } else {
    out_len = net_tx_used();
    if (out_len > WIFI_PROTO_NET_CHUNK) out_len = WIFI_PROTO_NET_CHUNK;
    net_tx_inflight = out_len;
    if (out_len > 0) LAT_NET_OFFER();
  }

  tx_payload[0] = (uint8_t)((net_seq_out ? WIFI_PROTO_NET_SEQ : 0) |
                            (net_seq_in  ? WIFI_PROTO_NET_ACK : 0));
  uint16_t freeb = net_rx_free() >> 4;                 // en trozos de 16 bytes
  tx_payload[1] = (freeb > 255) ? 255 : (uint8_t)freeb;
  tx_payload[2] = (uint8_t)out_len;
  for (uint16_t i = 0; i < out_len; i++)
    tx_payload[3 + i] = net_tx_buf[(uint16_t)((net_tx_tail + i) & NET_BUF_MASK)];

  wifi_send_frame(CMD_NET_POLL, tx_payload, (uint16_t)(3 + out_len));
}

// --- Modo de prueba de la fase 1 (sin Z80) ----------------------------------
// Hace de Z80 simulado para poder validar el transporte antes de que existan
// los comandos MCU 66/67: contra un servidor de eco, cierra el lazo completo
// (STM32 -> UART -> ESP32 -> socket -> vuelta) y todo se ve en el log serie.
// Poner a 1 para probar; quitar cuando la fase 2 este en marcha.
#define NET_BRIDGE_TEST   0

#if NET_BRIDGE_TEST
static void net_bridge_test_tick() {
  static uint32_t last = 0;
  static uint16_t n = 0;

  uint8_t buf[64];
  uint16_t got = net_bridge_read(buf, sizeof(buf) - 1);
  if (got > 0) {
    buf[got] = 0;
    log_1("NET rx (%u): %s", got, (char*)buf);
  }

  if (net_bridge_status() != NET_ST_CONNECTED) return;
  if (millis() - last < 3000) return;
  last = millis();

  char msg[40];
  int len = snprintf(msg, sizeof(msg), "SD81 TEST %u\r\n", n++);
  uint16_t sent = net_bridge_write((const uint8_t*)msg, (uint16_t)len);
  if (sent != (uint16_t)len) log_1("NET tx lleno: %u de %u", sent, len);
}
#endif

// CMD_DBG: la consola del depurador desde la web (ver WIFI_PROTOCOL.h)
static void handle_dbg(const uint8_t* payload, uint16_t len) {
  if (len < 6) return;                        // trama corta: que reintente
  uint8_t id = payload[0];
  uint32_t seq;
  memcpy(&seq, &payload[1], 4);
  uint8_t cl = payload[5];
  if ((uint16_t)(6 + cl) > len || cl > WIFI_PROTO_DBG_CMD) return;
  char line[WIFI_PROTO_DBG_CMD + 1];
  memcpy(line, &payload[6], cl);
  line[cl] = 0;
  dbg_web_exec(id, line);
  uint32_t from;
  uint16_t n = dbg_out_read(seq, &tx_payload[10], WIFI_PROTO_DBG_OUT, &from);
  uint16_t ver = dbg_view_ver();
  tx_payload[0] = ST_OK;
  tx_payload[1] = dbg_web_state();
  memcpy(&tx_payload[2], &from, 4);
  memcpy(&tx_payload[6], &ver, 2);
  tx_payload[8] = (uint8_t)(n & 0xFF);
  tx_payload[9] = (uint8_t)(n >> 8);
  wifi_send_frame(CMD_DBG, tx_payload, 10 + n);
}

// CMD_DBG_VIEW: un trozo de la vista estructurada del depurador
static void handle_dbg_view(const uint8_t* payload, uint16_t len) {
  if (len < 1) return;
  uint16_t ver, total;
  uint16_t n = dbg_view_read(payload[0], &tx_payload[6], WIFI_PROTO_DBG_OUT, &ver, &total);
  tx_payload[0] = ST_OK;
  memcpy(&tx_payload[1], &ver, 2);
  memcpy(&tx_payload[3], &total, 2);
  tx_payload[5] = (uint8_t)n;
  wifi_send_frame(CMD_DBG_VIEW, tx_payload, 6 + n);
}

// CMD_DBG_CAP: la captura de la pantalla del programa (ver WIFI_PROTOCOL.h)
static void handle_dbg_cap(const uint8_t* payload, uint16_t len) {
  if (len < 3) return;
  uint16_t arg = payload[1] | (payload[2] << 8);
  uint8_t state = 0;
  uint16_t total = 0, n = 0;
  if (payload[0] == 1) {
    uint8_t r = dbg_cap_start((uint8_t)arg);
    state = r == 0 ? 1 : (r == 1 ? 4 : 1);   // ocupado: ya hay una en curso
    arg = 0;
  } else {
    n = dbg_cap_read(arg, &tx_payload[7], WIFI_PROTO_CAP_CHUNK, &state, &total);
  }
  tx_payload[0] = ST_OK;
  tx_payload[1] = state;
  memcpy(&tx_payload[2], &total, 2);
  memcpy(&tx_payload[4], &arg, 2);
  tx_payload[6] = (uint8_t)n;
  wifi_send_frame(CMD_DBG_CAP, tx_payload, 7 + n);
}

// CMD_DBG_KEYS: el teclado virtual de la web (ver WIFI_PROTOCOL.h)
static void handle_dbg_keys(const uint8_t* payload, uint16_t len) {
  if (len < 8) return;
  vkeys_set(payload);
  tx_payload[0] = ST_OK;
  wifi_send_frame(CMD_DBG_KEYS, tx_payload, 1);
}

// CMD_MOUSE: movimientos y botones del raton BLE, acumulados por el ESP32 (ver WIFI_PROTOCOL.h). Aqui solo se integran en la posicion (MOUSE.cpp)
static void handle_mouse(const uint8_t* payload, uint16_t len) {
  if (len < 6) return;                        // trama corta: que reintente
  int16_t dx, dy;
  memcpy(&dx, &payload[1], 2);
  memcpy(&dy, &payload[3], 2);
  mouse_apply(dx, dy, (int8_t)payload[5], payload[0]);
  const MouseState m = mouse_get();
  tx_payload[0] = ST_OK;
  memcpy(&tx_payload[1], &m.x, 2);
  memcpy(&tx_payload[3], &m.y, 2);
  tx_payload[5] = m.buttons;
  wifi_send_frame(CMD_MOUSE, tx_payload, 6);
}

// CMD_MOUSE_TEST: prueba sintetica de latencia del raton BLE (ver WIFI_PROTOCOL.h). Solo contesta con sus propios tiempos;
// el ESP32 mide la ida y vuelta. gap_us = lo que tardo loop() en volver a wifi_handler_poll() (cota de lo que espero la trama).
static void handle_mouse_test(const uint8_t* payload, uint16_t len, uint32_t gap_us, uint32_t sof_us) {
  if (len < 8) return;
  tx_payload[0] = ST_OK;
  tx_payload[1] = payload[0];
  tx_payload[2] = payload[1];
  uint32_t proc_us = micros() - sof_us;
  memcpy(&tx_payload[3], &gap_us, 4);
  memcpy(&tx_payload[7], &proc_us, 4);
  wifi_send_frame(CMD_MOUSE_TEST, tx_payload, 11);
}

// CMD_BLE: el ESP32 cuenta el estado de sus dispositivos BLE y recoge una orden pendiente del Z80 (ver WIFI_PROTOCOL.h).
// req viejo (2 B): solo el raton; req nuevo (9 B): raton, teclado, gamepad y la clave. La respuesta lleva siempre el 4o byte (dispositivo):
// un ESP32 viejo lo ignora, y a el solo se le entregan ordenes del raton (las del teclado y el gamepad se quedan esperando).
static void handle_ble(const uint8_t* payload, uint16_t len) {
  if (len < 2) return;                        // trama corta: que reintente
  uint8_t max_dev = BLE_DEV_MOUSE;
  if (len >= 9) {
    ble_set_state(BLE_DEV_MOUSE, payload[0], payload[1]);
    ble_set_state(BLE_DEV_KEYB,  payload[2], payload[3]);
    ble_set_state(BLE_DEV_PAD,   payload[4], payload[5]);
    ble_set_passkey((uint32_t)payload[6] | ((uint32_t)payload[7] << 8) | ((uint32_t)payload[8] << 16));
    max_dev = BLE_DEV_PAD;
  } else {
    ble_set_state(BLE_DEV_MOUSE, payload[0], payload[1]);
    ble_set_state(BLE_DEV_KEYB, 0, 0);        // un ESP32 viejo no sabe de teclados ni de mandos: "NO KEYBOARD" / "NO GAMEPAD"
    ble_set_state(BLE_DEV_PAD, 0, 0);
    ble_set_passkey(0);
  }
  uint8_t order, arg, dev;
  ble_take_order(max_dev, &order, &arg, &dev);
  tx_payload[0] = ST_OK;
  tx_payload[1] = order;
  tx_payload[2] = arg;
  tx_payload[3] = dev;
  wifi_send_frame(CMD_BLE, tx_payload, 4);
}

// CMD_KEYB: la matriz del teclado BLE, ya traducida por el ESP32 (ver WIFI_PROTOCOL.h). Va al teclado virtual (PAD.cpp, COMMS.cpp)
static void handle_keyb(const uint8_t* payload, uint16_t len) {
  if (len < 9) return;                        // trama corta: que reintente
  keyb_apply(payload);
  send_status_only(CMD_KEYB, ST_OK);
}

// CMD_PAD: el estado del gamepad BLE (ver WIFI_PROTOCOL.h). Se guarda para el comando 78 y, si esta activado, se convierte a teclas (PAD.cpp)
static void handle_pad(const uint8_t* payload, uint16_t len) {
  if (len < 10) return;                       // trama corta: que reintente
  pad_apply(payload);
  send_status_only(CMD_PAD, ST_OK);
}

void wifi_handler_poll() {
#if NET_BRIDGE_TEST
  net_bridge_test_tick();
#endif

  if (esp32_update_in_progress && (millis() - esp32_update_start_ms > ESP32_UPDATE_TIMEOUT_MS)) {
    Serial.println("ESP32 firmware update timed out - assuming it failed.");
    set_blinking_off();
    set_status_LED(clYELLOW);
    esp32_update_in_progress = false;
  }

  // Tiempo desde la vuelta anterior (para CMD_MOUSE_TEST): tambien cuenta las vueltas que salen aqui sin datos
  static uint32_t prev_poll_us = 0;
  const uint32_t poll_us = micros();
  const uint32_t gap_us = poll_us - prev_poll_us;
  prev_poll_us = poll_us;

  if (!WIFI_SERIAL.available()) return;
  if (WIFI_SERIAL.read() != WIFI_PROTO_SOF) return;   // resincroniza byte a byte si hay ruido

  uint8_t cmd;
  uint16_t len;
  if (!wifi_read_frame(&cmd, rx_payload, &len)) return;

  switch (cmd) {
    case CMD_PING:         tx_payload[0] = VERSION; wifi_send_frame(CMD_PING, tx_payload, 1); break;
    case CMD_LIST_DIR:     handle_list_dir(rx_payload, len); break;
    case CMD_STAT:         handle_stat(rx_payload, len); break;
    case CMD_READ_OPEN:    handle_read_open(rx_payload, len); break;
    case CMD_READ_CHUNK:   handle_read_chunk(rx_payload, len); break;
    case CMD_READ_CLOSE:   handle_read_close(rx_payload, len); break;
    case CMD_WRITE_OPEN:   handle_write_open(rx_payload, len); break;
    case CMD_WRITE_CHUNK:  handle_write_chunk(rx_payload, len); break;
    case CMD_WRITE_CLOSE:  handle_write_close(rx_payload, len); break;
    case CMD_DELETE:       handle_delete(rx_payload, len); break;
    case CMD_MKDIR:        handle_mkdir(rx_payload, len); break;
    case CMD_SET_TIME:     handle_set_time(rx_payload, len); break;
    case CMD_WRITE_SYNC:   handle_write_sync(rx_payload, len); break;
    case CMD_NET_POLL:     handle_net_poll(rx_payload, len); break;
    case CMD_DBG:          handle_dbg(rx_payload, len); break;
    case CMD_DBG_VIEW:     handle_dbg_view(rx_payload, len); break;
    case CMD_DBG_CAP:      handle_dbg_cap(rx_payload, len); break;
    case CMD_DBG_KEYS:     handle_dbg_keys(rx_payload, len); break;
    case CMD_MOUSE_TEST:   handle_mouse_test(rx_payload, len, gap_us, poll_us); break;
    case CMD_MOUSE:        handle_mouse(rx_payload, len); break;
    case CMD_BLE:          handle_ble(rx_payload, len); break;
    case CMD_KEYB:         handle_keyb(rx_payload, len); break;
    case CMD_PAD:          handle_pad(rx_payload, len); break;
    default: break;   // comando desconocido: se ignora
  }
}
