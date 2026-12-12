# Ratón USB directo en el STM32 (opción apuntada para uso futuro; 8 de noviembre de 2026)

Estado: **solo estudio, nada implementado**. Se descartó de momento en favor de estudiar el ratón Bluetooth vía ESP32 (ver `raton_bluetooth.md` si se crea).

## Hallazgos del esquemático (`Circuit/zx80 SD_12 (smd) build006.9(STM32).sch`)

- **No hay CH340G** en la placa, aunque el README y el manual (`MANUAL/ES`, línea ~601 y ~2420) lo mencionan: parecen texto heredado de una versión anterior (**por corregir**).
- El USB-C (J3) va directo al USB nativo del STM32F407: D+ → R23 (22 Ω) → PA12, D- → R26 (22 Ω) → PA11.
- El monitor serie es el CDC nativo: `Serial.begin()` + `while(!Serial)` en `SD81BoosterV2_039_STM32.ino`; el jumper `WAIT_SERIAL` (PB7) salta la espera.
- **R22 (1k5)** es un pull-up fijo de D+ a VCC (pull-up de dispositivo full-speed). En modo host estorba (el host necesita pull-downs de 15 kΩ).
- VBUS entra por D2 (1N5819) hacia VCC: solo entrada. **La placa no puede alimentar un periférico por VBUS.**
- CC1/CC2 sin resistencias Rd en el esquemático.
- JP7 es BOOT0 (DFU de ROM); usa los mismos D+/D-.
- **PA9 y PA10 están ocupados por la UART del módulo WiFi** (`UART_TX`/`UART_RX`, Serial1 a 921600): no se pueden usar como VBUS sensing (PA9) ni ID (PA10) del OTG.

## Qué haría falta

Hardware:
- Interruptor de potencia de 5 V (TPS2051 / AP2171 o similar) de VCC a VBUS, activado por un GPIO solo en modo ratón; siempre apagado en modo consola (evita realimentar el PC).
- Aislar R22 en modo host (MOSFET pequeño o salida de colector abierto controlada por GPIO).
- Rd de 5,1 kΩ en CC1/CC2 (recomendable) y adaptador/cable OTG USB-C → USB-A hembra.
- GPIO candidatos (**sin verificar en el esquemático**): `PC13` (`SPARE`) para el interruptor de VBUS; `PB6` (`SCL`, «unconnected») para el pull-up de D+. Opcional: entrada de overcurrent.

Firmware:
- USB Host OTG FS + clase HID (middleware USBH de ST) en lugar de CDC; no pueden convivir: hay que parar `Serial` antes de arrancar el host.
- Sin PA9/PA10: `vbus_sensing_enable = DISABLE` (`NOVBUSSENS`) y modo host forzado (`USB_OTG_FS->GUSBCFG |= USB_OTG_GUSBCFG_FHMOD`); solo PA11/PA12 como AF10.
- El modo lo decide solo el firmware (no hay detección automática): jumper en arranque o comando del ZX81.

## Opciones de conmutación

| Opción | Esfuerzo | Notas |
|---|---|---|
| A. Jumper de modo (consola/ratón) | Medio | Lo más seguro. Necesita interruptor de VBUS y aislar R22. |
| B. Comando del ZX81 (`LOAD *MOUSE` / `LOAD *MOUSE STOP`) | Medio-alto | Misma electrónica, más un GPIO y gestión del cambio en caliente. **Arrancar siempre en modo consola** para no perder el DFU ni el log. |
| C. Ratón vía módulo WiFi/ESP32 (BLE) | Bajo | Estudiada aparte. No usa el USB-C. |

Recomendación si se retoma: **B con arranque en consola**.
