# Ratón Bluetooth: qué tiene que hacer el emulador

El ratón real (BLE en el ESP32, integrado en el STM32 y copiado a la FPGA) no existe en el emulador. Sugerencia: leer el ratón del PC (posición y botones sobre la ventana del emulador),
integrarlo como lo haría el MCU y responder por las **dos vías** con la misma posición. El ratón del PC hace de ratón BLE y siempre está «conectado».

Con la ROM nueva (`z80rom/SDBOOST.ROM`) los comandos `LOAD *MOUSE ...` de BASIC solo usan el protocolo del comando 77 de abajo: el emulador **no necesita código propio** para ellos.

## Estado interno

- `x` 0..255, `y` 0..191: posición absoluta. Por defecto `max_x` = 255, `max_y` = 191, y empieza en el centro.
- Movimiento del ratón del PC: se divide por `div` (por defecto 4 cuentas por píxel; el resto fraccionario se arrastra al siguiente movimiento) y se recorta a `0..max`.
- `botones`: bit0 izquierdo, bit1 derecho, bit2 central.
- `rueda`, `rawx`, `rawy`: contadores de **8 bits que dan la vuelta** (la rueda y el movimiento en píxeles sin recortar). El Z80 resta la lectura anterior.
- `seq`: se incrementa con cada actualización (movimiento, botón, centrar o configurar).
- Para el comando 77 op 0, además: `dx`, `dy` y rueda acumulados desde la lectura anterior, que se ponen a cero al leer.

## Vía 1: puerto de la FPGA (para juegos, sin esperas)

Es el puerto del depurador `$3FEF`, **índice 20** (`EXAMPLES/MOUSE/mouseport.inc`):

- `OUT $3FEF,$24` elige el ratón, pone el puntero a 0 y toma una **foto** de 8 bytes.
- Cada `IN $3FEF` devuelve el siguiente byte; el puntero avanza al **acabar** el `IN`. Otro `OUT $24` vuelve a empezar.
- Los demás índices del puerto no cambian.

| Byte | Contenido |
|---|---|
| 0 | x |
| 1 | y |
| 2 | botones |
| 3 | rueda (8 bits, da la vuelta) |
| 4 | rawx (8 bits, da la vuelta) |
| 5 | rawy (8 bits, da la vuelta) |
| 6 | seq |
| 7 | estado: bit0 conectado |

## Vía 2: comando 77 (0x4D) `MOUSE` del MCU

```
Z80 -> MCU:  77, op
op 0  LEER       MCU -> Z80:  x, y, botones, dx, dy, rueda, estado    (7 bytes)
op 1  CENTRAR    MCU -> Z80:  estado
op 2  CONFIG     Z80 -> MCU:  max_x, max_y, div     MCU -> Z80:  estado
op 3  ORDEN BLE  Z80 -> MCU:  orden, argumento      MCU -> Z80:  0 = aceptada, 0x80 = orden no valida
op 4  ESTADO BLE MCU -> Z80:  estado, segundos
op 5  TEXTO BLE  MCU -> Z80:  16 caracteres ZX81, y un byte de estado = 0
otro op:         MCU -> Z80:  0x80
```

- Op 0: `dx`, `dy`, `rueda` son lo movido **desde la lectura anterior**, con signo y saturado a -128..127, y **se ponen a cero al leer**. `estado`: bit0 = ha llegado algo del ratón desde que arrancó (en el emulador, siempre 1), bit1 = hay datos nuevos desde la lectura anterior (se borra al leer).
- Op 2: `max_x`, `max_y` y `div` a 0 = no cambiar. En el emulador basta con guardar `max_x`, `max_y` y `div`.
- Op 1 y op 2 responden `estado` con bit0 = 1.

### Ops 3, 4 y 5: la parte BLE (se puede simular)

En el emulador no hay emparejado real, así que basta con:

| Op | Qué hacer en el emulador |
|---|---|
| 3 | Aceptar y no hacer nada: responder 0. Órdenes: 1 emparejar (argumento = segundos, 0 = 60), 2 conectar, 3 olvidar, 4 activar, 5 parar. Fuera de 1..5, responder 0x80 |
| 4 | Responder **`0x8D`** (bit0 conectado, bit2 activado, bit3 hay ratón guardado, bit7 «el módulo WiFi ya contestó») y **0** segundos |
| 5 | Responder `CONNECTED` rellenado con espacios hasta **16 caracteres ZX81**, y un último byte 0 |

Significado de los bits de `estado` del op 4 (por si se quiere simular más): bit0 conectado, bit1 emparejando (ventana abierta), bit2 activado, bit3 hay ratón guardado, bit7 el módulo ya contestó (con bit7 a 0 el resto no vale).
Textos reales del op 5 (todos de 16 caracteres, rellenos con espacios): `CONNECTED`, `PAIRING 45S` (los segundos que quedan), `SEARCHING`, `DISABLED`, `NO MOUSE`, `NO WIFI MODULE`.

Códigos ZX81 de esos caracteres: espacio = 0, `0`..`9` = 28..37, `A`..`Z` = 38..63 (no es ASCII).

### BASIC con la ROM nueva

| Comando | Orden (op 3) |
|---|---|
| `LOAD *MOUSE THEN NEW` | 1 emparejar |
| `LOAD *MOUSE THEN RUN` | 2 conectar |
| `LOAD *MOUSE THEN CLEAR` | 3 olvidar |
| `LOAD *MOUSE THEN STOP` / `LOAD *MOUSE STOP` | 5 parar |
| `LOAD *MOUSE` / `LOAD *MOUSE TO A$` | op 5, muestra / guarda el texto |

### Handshake

El mismo de `NET_READ`/`NET_WRITE`: un cambio de reloj por byte, desfasado; el último byte lo confirma el cambio final. Cuentas de cada op (el MCU confirma con un cambio de reloj por byte recibido, o con el `SendByteToZ80` siguiente):

- Op 3: el Z80 manda comando, op, orden y argumento, y recibe 1 byte de resultado.
- Op 4: manda comando y op, y recibe 2 bytes.
- Op 5: manda comando y op, y recibe 16 bytes de texto y 1 byte de estado (el que lee `ReportStatus` en la ROM).

Referencia en el firmware: `Arduino/SD81BoosterV2_039_STM32/COMMANDS.cpp`, `cmd_mouse`; y en la ROM, `CmdMOUSE` en `z80rom/sdhandler.inc.asm`.

## Pruebas

- `EXAMPLES/MOUSE/MOUSETEST.B81` + `MOUSETEST.BIN`: paint por el puerto (izquierdo dibuja, derecho borra, una tecla sale). Usa el comando 77 solo para configurar y centrar.
- `EXAMPLES/MOUSE/MOUSEBLE.B81` + `MOUSEBLE.BIN`: menú de BASIC con las órdenes y el estado (ops 3 y 4 por `USR`).
- `LOAD *MOUSE` y `LOAD *MOUSE TO A$` con la ROM nueva: debe salir `CONNECTED`.
