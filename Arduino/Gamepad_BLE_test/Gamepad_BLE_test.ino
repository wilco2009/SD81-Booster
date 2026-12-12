// Gamepad_BLE_test - prueba aislada de conexion BLE HID con un gamepad en un ESP32-C3 (misma API de BLE que MOUSE_BLE.cpp).
// No toca Wifi_module_01. Abre el monitor serie a 115200.
//
// 1) Escanea 10 s y lista TODO lo conectable que anuncia (direccion, nombre, appearance, HID si/no, RSSI).
// 2) Elige el mando: el que contenga TARGET_NAME (si se define), si no el HID con mejor RSSI. Tambien se puede escribir por el serie
//    la direccion (aa:bb:cc:dd:ee:ff) de uno de la lista para conectar a ese.
// 3) Conecta, cifra (bonding), lee el Report Map y se suscribe a todos los informes de entrada, imprimiendolos en hexadecimal.
#include <BLEDevice.h>
#include <BLEScan.h>
#include <BLEAdvertisedDevice.h>
#include <BLEClient.h>
#include <BLERemoteService.h>
#include <BLERemoteCharacteristic.h>
#include <BLERemoteDescriptor.h>
#include <BLESecurity.h>
#include <vector>

#define TARGET_NAME ""            // p. ej. "Shanwan" (sin distinguir mayusculas); vacio = el HID mas cercano
#define SCAN_S 10

struct Seen { BLEAddress addr; uint8_t type; String name; int rssi; bool hid; bool has_app; uint16_t app; };
static std::vector<Seen> seen;

class AdvCb : public BLEAdvertisedDeviceCallbacks {
  void onResult(BLEAdvertisedDevice d) override {
    if (!d.isConnectable()) return;
    for (auto& s : seen) if (s.addr.equals(d.getAddress())) { if (d.haveName() && !s.name.length()) s.name = d.getName(); return; }
    Seen s{d.getAddress(), d.getAddressType(), d.haveName() ? String(d.getName()) : String(""), d.haveRSSI() ? d.getRSSI() : 0,
           d.isAdvertisingService(BLEUUID((uint16_t)0x1812)), d.haveAppearance(), d.haveAppearance() ? d.getAppearance() : (uint16_t)0};
    seen.push_back(s);
  }
};
static AdvCb advCb;

static void hex(const uint8_t* d, size_t n) { for (size_t i = 0; i < n; i++) Serial.printf("%02X ", d[i]); }

static void scan() {
  seen.clear();
  BLEScan* sc = BLEDevice::getScan();
  sc->setAdvertisedDeviceCallbacks(&advCb, false, true);
  sc->setActiveScan(true);
  sc->setInterval(100);
  sc->setWindow(50);
  Serial.printf("\n--- Escaneando %d s (pon el mando en modo emparejado) ---\n", SCAN_S);
  sc->start(SCAN_S, false);
  sc->clearResults();
  for (auto& s : seen)
    Serial.printf("%s  tipo %u  rssi %4d  HID %s  appearance %s%04X  \"%s\"\n", s.addr.toString().c_str(), s.type, s.rssi, s.hid ? "SI" : "no",
                  s.has_app ? "0x" : "-", s.app, s.name.c_str());
  Serial.printf("(%u dispositivos conectables)\n", (unsigned)seen.size());
}

static int pick(const String& want_addr) {
  int best = -1, brssi = -1000;
  String t = TARGET_NAME;
  t.toLowerCase();
  for (size_t i = 0; i < seen.size(); i++) {
    Seen& s = seen[i];
    if (want_addr.length()) { if (want_addr.equalsIgnoreCase(s.addr.toString().c_str())) return i; continue; }
    String n = s.name;
    n.toLowerCase();
    bool ok = t.length() ? (n.indexOf(t) >= 0) : s.hid;
    if (ok && s.rssi > brssi) { brssi = s.rssi; best = i; }
  }
  return best;
}

static void run(const Seen& s) {
  Serial.printf("\nConectando a %s \"%s\"...\n", s.addr.toString().c_str(), s.name.c_str());
  BLEClient* c = BLEDevice::createClient();
  if (!c->connect(s.addr, s.type, 10000)) { Serial.println("NO CONECTA"); return; }
  Serial.println("Conectado. Cifrando...");
  Serial.printf("secureConnection: %s\n", c->secureConnection() ? "OK" : "no completo (se sigue)");

  BLERemoteService* hid = c->getService(BLEUUID((uint16_t)0x1812));
  if (!hid) { Serial.println("SIN servicio HID (0x1812)"); c->disconnect(); return; }

  BLERemoteCharacteristic* rm = hid->getCharacteristic(BLEUUID((uint16_t)0x2A4B));
  if (rm) {
    String m = rm->readValue();
    Serial.printf("Report Map (%u bytes):\n", (unsigned)m.length());
    hex((const uint8_t*)m.c_str(), m.length());
    Serial.println();
  } else Serial.println("Sin Report Map");

  std::map<uint16_t, BLERemoteCharacteristic*>* cm = nullptr;
  hid->getCharacteristics(&cm);
  int nsub = 0;
  if (cm) for (auto& kv : *cm) {
    BLERemoteCharacteristic* ch = kv.second;
    uint16_t u = 0;
    for (uint16_t cand : {0x2A4D, 0x2A22, 0x2A33}) if (ch->getUUID().equals(BLEUUID(cand))) u = cand;   // Report / Boot kbd in / Boot mouse in
    if (!u || !ch->canNotify()) continue;
    uint8_t rid = 0, rtype = 0;
    BLERemoteDescriptor* rr = ch->getDescriptor(BLEUUID((uint16_t)0x2908));
    if (rr) { String v = rr->readValue(); if (v.length() >= 2) { rid = (uint8_t)v[0]; rtype = (uint8_t)v[1]; } }
    if (u == 0x2A4D && rtype != 1) continue;                                    // solo informes de entrada
    Serial.printf("Suscrito a 0x%04X (id %u, tipo %u)\n", u, rid, rtype);
    if (ch->subscribe(true, [u, rid](BLERemoteCharacteristic*, uint8_t* d, size_t n, bool) {
          Serial.printf("[%lu ms] 0x%04X id%u (%u B): ", (unsigned long)millis(), u, rid, (unsigned)n); hex(d, n); Serial.println();
        }, true)) nsub++;
  }
  Serial.printf("%d informes suscritos. Pulsa botones / mueve la cruceta y los sticks.\n", nsub);
  while (c->isConnected()) delay(500);
  Serial.println("Desconectado.");
}

void setup() {
  Serial.begin(115200);
  delay(1500);
  BLEDevice::init("SD81-gamepad-test");
  BLESecurity::setAuthenticationMode(true, false, true);
  BLESecurity::setCapability(ESP_IO_CAP_NONE);
  BLESecurity::setInitEncryptionKey(ESP_BLE_ENC_KEY_MASK | ESP_BLE_ID_KEY_MASK);
  BLESecurity::setRespEncryptionKey(ESP_BLE_ENC_KEY_MASK | ESP_BLE_ID_KEY_MASK);
}

void loop() {
  scan();
  String want;
  Serial.println("Escribe una direccion de la lista para conectar a esa (o espera 5 s para la eleccion automatica).");
  uint32_t t0 = millis();
  while (millis() - t0 < 5000) {
    if (Serial.available()) { want = Serial.readStringUntil('\n'); want.trim(); break; }
    delay(20);
  }
  int i = pick(want);
  if (i >= 0) run(seen[i]); else Serial.println("No hay candidato (ningun HID anunciado). Escribe la direccion a mano.");
  delay(2000);
}
