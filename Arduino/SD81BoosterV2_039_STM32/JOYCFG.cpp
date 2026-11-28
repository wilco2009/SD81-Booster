// JOYCFG: guardar y recuperar las teclas del joystick DB9 y del mando BLE (ver JOYCFG.h)
#include <Arduino.h>
#include <SdFat.h>
#include "GLOBALS.h"                // log_0, log_1
#include "SD_handle.h"
#include "COMMS.h"                  // joy_codes, send_joycfg
#include "PAD.h"
#include "JOYCFG.h"

#define JOYCFG_PATH  "/SYS/JOYPAD.CFG"
#define PAD_NCODES   (PAD_NDIRS + PAD_ALL_BUTTONS)   // 17

static int hexdig(char c) {
  if (c >= '0' && c <= '9') return c - '0';
  if (c >= 'A' && c <= 'F') return c - 'A' + 10;
  if (c >= 'a' && c <= 'f') return c - 'a' + 10;
  return -1;
}

// "KEY=" seguido de exactamente n bytes en hexadecimal (detras, solo espacios o \r) -> out. false si no es asi.
static bool parse_line(const char* line, const char* key, uint8_t n, uint8_t* out) {
  const size_t kl = strlen(key);
  if (strncmp(line, key, kl) != 0 || line[kl] != '=') return false;
  const char* p = line + kl + 1;
  for (uint8_t i = 0; i < n; i++) {
    const int h = hexdig(p[0]);
    const int l = h < 0 ? -1 : hexdig(p[1]);
    if (h < 0 || l < 0) return false;
    out[i] = (uint8_t)(h * 16 + l);
    p += 2;
  }
  while (*p == ' ' || *p == '\r') p++;
  return *p == 0;
}

void joycfg_load() {
  FsFile f = sd.open(JOYCFG_PATH, O_RDONLY);
  if (!f) { log_1("JOYPAD.CFG: no esta, teclas de fabrica"); return; }
  char line[96];
  while (f.available()) {
    int n = 0, c;
    while ((c = f.read()) >= 0 && c != '\n') if (n < (int)sizeof line - 1) line[n++] = (char)c;
    line[n] = 0;
    uint8_t codes[PAD_NCODES];
    if (parse_line(line, "JOY", 5, codes)) {
      char joy[5];
      memcpy(joy, codes, 5);
      if (!send_joycfg(joy)) log_0("JOYPAD.CFG: JOY no valido, se queda el de fabrica");
    } else if (parse_line(line, "PAD", PAD_NCODES, codes)) {
      if (!pad_set_all(PAD_NCODES, codes)) log_0("JOYPAD.CFG: algun codigo de PAD no valido (queda sin tecla)");
    } else if (line[0] && line[0] != '\r') {
      log_0("JOYPAD.CFG: linea no valida: %s", line);
    }
  }
  f.close();
}

bool joycfg_save() {
  uint8_t pad[PAD_NCODES];
  pad_get_all(pad);
  char buf[16 + 2 * (5 + PAD_NCODES)];
  int p = snprintf(buf, sizeof buf, "JOY=");
  for (uint8_t i = 0; i < 5; i++) p += snprintf(buf + p, sizeof buf - p, "%02X", joy_codes[i]);
  p += snprintf(buf + p, sizeof buf - p, "\nPAD=");
  for (uint8_t i = 0; i < PAD_NCODES; i++) p += snprintf(buf + p, sizeof buf - p, "%02X", pad[i]);
  p += snprintf(buf + p, sizeof buf - p, "\n");
  FsFile f;
  if (!f.open(JOYCFG_PATH, O_WRONLY | O_CREAT | O_TRUNC)) { log_0("JOYPAD.CFG: no se puede escribir"); return false; }
  const bool ok = f.write((const uint8_t*)buf, p) == (size_t)p;
  f.close();
  return ok;
}
