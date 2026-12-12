// Gamepad_BLE_megadrive - un ESP32-C3 se anuncia como gamepad BLE (HID) y lee un mando de Mega Drive (DB9) conectado a sus pines.
// Sirve para probar el lado receptor (el ESP32 del SD81 / Gamepad_BLE_test) sin comprar un mando BLE.
// Librerias: "ESP32-BLE-Gamepad" 0.8.0 (lemmingDev) y "NimBLE-Arduino".
//
// Cableado (mando Mega Drive; todo a 3,3 V, NUNCA 5 V a los pines del C3):
//   pin 5 (+5 V) -> 3V3      pin 8 (GND) -> GND
//   pin 1 Arriba -> GPIO0    pin 2 Abajo -> GPIO1   pin 3 Izquierda -> GPIO3   pin 4 Derecha -> GPIO4
//   pin 6 B/A    -> GPIO5    pin 9 C/Start -> GPIO6  pin 7 SELECT (TH) <- GPIO7
// Las lineas se leen con pull-up interno (pulsado = 0). Con SELECT=1 salen B y C; con SELECT=0, A y Start.
// Los botones X, Y, Z y MODE del mando de 6 botones no se leen.
#include <BleGamepad.h>

static const uint8_t P_UP = 0, P_DOWN = 1, P_LEFT = 3, P_RIGHT = 4, P_BA = 5, P_CSTART = 6, P_TH = 7;

BleGamepad pad("SD81 MD Pad", "SD81", 100);

void setup() {
  Serial.begin(115200);
  const uint8_t in[] = {P_UP, P_DOWN, P_LEFT, P_RIGHT, P_BA, P_CSTART};
  for (uint8_t p : in) pinMode(p, INPUT_PULLUP);
  pinMode(P_TH, OUTPUT);
  digitalWrite(P_TH, HIGH);

  BleGamepadConfiguration cfg;
  cfg.setAutoReport(false);
  cfg.setButtonCount(4);                 // 1 = B, 2 = C, 3 = A, 4 = Start
  cfg.setHatSwitchCount(1);              // la cruceta
  cfg.setIncludeXAxis(false); cfg.setIncludeYAxis(false); cfg.setIncludeZAxis(false);
  cfg.setIncludeRxAxis(false); cfg.setIncludeRyAxis(false); cfg.setIncludeRzAxis(false);
  cfg.setIncludeSlider1(false); cfg.setIncludeSlider2(false);
  pad.begin(&cfg);
  Serial.println("Anunciando como \"SD81 MD Pad\" (gamepad BLE)");
}

static int hat(bool u, bool d, bool l, bool r) {
  if (u && r) return HAT_UP_RIGHT;
  if (d && r) return HAT_DOWN_RIGHT;
  if (d && l) return HAT_DOWN_LEFT;
  if (u && l) return HAT_UP_LEFT;
  if (u) return HAT_UP;
  if (r) return HAT_RIGHT;
  if (d) return HAT_DOWN;
  if (l) return HAT_LEFT;
  return HAT_CENTERED;
}

void loop() {
  digitalWrite(P_TH, HIGH);
  delayMicroseconds(20);
  const bool u = !digitalRead(P_UP), d = !digitalRead(P_DOWN), l = !digitalRead(P_LEFT), r = !digitalRead(P_RIGHT);
  const bool b = !digitalRead(P_BA), c = !digitalRead(P_CSTART);
  digitalWrite(P_TH, LOW);
  delayMicroseconds(20);
  const bool a = !digitalRead(P_BA), st = !digitalRead(P_CSTART);
  digitalWrite(P_TH, HIGH);

  static uint8_t last = 0xFF;
  const uint8_t now = (u << 0) | (d << 1) | (l << 2) | (r << 3) | (b << 4) | (c << 5) | (a << 6) | (st << 7);
  if (pad.isConnected() && now != last) {
    pad.setHat1(hat(u, d, l, r));
    b ? pad.press(BUTTON_1) : pad.release(BUTTON_1);
    c ? pad.press(BUTTON_2) : pad.release(BUTTON_2);
    a ? pad.press(BUTTON_3) : pad.release(BUTTON_3);
    st ? pad.press(BUTTON_4) : pad.release(BUTTON_4);
    pad.sendReport();
    Serial.printf("U%d D%d L%d R%d  B%d C%d A%d S%d\n", u, d, l, r, b, c, a, st);
  }
  last = now;
  delay(5);
}
