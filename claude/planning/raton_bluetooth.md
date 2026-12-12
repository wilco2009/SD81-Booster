# Ratón Bluetooth LE vía ESP32 (estado a 9 de noviembre de 2026)

Cadena: ratón BLE → ESP32 (cliente BLE HID, NimBLE del core 3.3.10) → UART 921.600 → STM32 (`CMD_MOUSE`, posición absoluta) → Z80 por el **puerto de la FPGA** (índice 20 de `$3FEF`, para los juegos: sin esperas) o por el **comando 77 del MCU** (probado: sirve para configurar y para programas sencillos).

## Hecho y probado en la placa

- `MOUSE_BLE.cpp/.h` (ESP32): escaneo, conexión, emparejado con bonding en la NVS, lectura del *Report Map* (0x2A4B) para localizar X, Y, rueda y botones, suscripción a los informes
  de entrada (con el *Report Reference* 0x2908 para el ID), respaldo al informe *boot* (0x2A33). Envío desde una tarea propia (prioridad 5) con mutex sobre la UART.
- `MOUSE.cpp/.h` (STM32): integra dx/dy en (x, y) recortada a 0..255 × 0..191, divisor 4, conserva el resto sub-píxel; botones y rueda.
- `CMD_MOUSE` = 0x15 (`WIFI_PROTOCOL.h`, idéntico en los dos proyectos).
- Consola web (`/debug`): `esp ble`, `esp ble on|off|forget|reset`. `on/off` se guarda en la NVS.

Primera prueba (Logitech M240, informes con ID 2, X 12 bits en el bit 16, Y 12 bits en el bit 28, con rueda):

| | |
|---|---|
| Notificaciones | 353 |
| Tramas al STM32 | 353 ok, 0 fallos |
| Latencia notificación BLE → respuesta del STM32 | media **738 µs**, máxima 5,3 ms |

Es lo previsto en la prueba sintética: lo que cuenta es el intervalo de conexión BLE del propio ratón (unos 7,5-30 ms); el tramo ESP32 → STM32 no pesa.

## Emparejado (hecho, sin probar en la placa)

El ratón se **memoriza** (dirección en la NVS del ESP32 + claves en el almacén de la pila BLE) y se reconecta solo al encender. Órdenes de la consola web:

| Orden | Qué hace |
|---|---|
| `esp ble pair [s]` | abre una **ventana de emparejado** (60 s por defecto, de 10 a 300). Solo dentro de ella se acepta un ratón nuevo (el HID más cercano, con preferencia a los que se anuncian como ratón). Sustituye al guardado: lo desconecta, olvida su dirección y sus claves, y al emparejar el nuevo cierra la ventana |
| `esp ble connect` | conecta ya con el guardado (y activa el módulo) |
| `esp ble forget` | desconecta, borra la dirección guardada y todas las claves |
| `esp ble on` / `off` | activa / para el módulo (se guarda). Con `on` solo se conecta al guardado; sin ninguno guardado avisa de que hace falta `pair` |
| `esp ble` | estado, incluida la ventana de emparejado que queda |

Fuera de la ventana, el escaneo descarta todo lo que no sea la dirección guardada: un móvil, un teclado o el ratón de al lado ya no se emparejan solos.
Riesgo por comprobar: un ratón que use **direcciones privadas resolubles** (RPA) cambiaría de dirección y no coincidiría con la guardada; el M240 usa dirección fija. Si algún ratón lo hace, habrá que comparar por la dirección de identidad.

## Pendiente

1. **Emparejado desde BASIC** (hecho, sin probar en la placa): comando 77 del MCU, op 3 (orden: 1 pair, 2 connect, 3 forget, 4 on, 5 off) y op 4 (estado y segundos de ventana). El STM32 no puede iniciar tramas: deja la orden pendiente y el ESP32 la recoge con la trama nueva `CMD_BLE` (0x16), que manda cada ~0,5 s (y en cuanto cambia su estado) llevando su estado; `mouse_ble_console()` ejecuta la orden. Ejemplo para BASIC con dos `USR`: `EXAMPLES/MOUSE/MOUSEBLE.B81`. `LOAD *MOUSE THEN NEW` (emparejar), `THEN RUN` (conectar), `THEN CLEAR` (desemparejar), `THEN STOP` / `STOP` (desconectar) están en la ROM (`z80rom/sdhandler.inc.asm`, `CmdMOUSE`; ROM regenerada, sin probar en la placa). `LOAD *MOUSE [TO A$]` devuelve el estado como texto de 16 caracteres (op 5 del comando 77).
2. **Estado conectado hacia el STM32** (hecho con lo anterior): el bit "conectado" de la FPGA (índice 20, byte 7) es ahora el real si el ESP32 contesta `CMD_BLE`; si no, sigue siendo "ha llegado algo desde el arranque". Falta mandar el nombre del ratón.
3. **Lectura desde el Z80: hechas la fase 1 (comando 77, probada) y la fase 2 (puerto de la FPGA, `sim_int 0.21`), esta última sin probar en la placa** (ver abajo).
4. Sensibilidad y rango configurables (`mouse_config()` existe; el comando 77 op 2 la llama; falta una clave de un fichero `.CFG`).
5. Reconexión tras reiniciar el ratón o salirse de alcance: probada solo la primera conexión.
6. Coexistencia WiFi/BLE bajo carga (MQTT, telnet, descargas): sin medir con ratón real.
7. Antes de una release: `ESP_MOUSE_TEST` (MOUSE_TEST.h), `ESP_DIAG` (DIAG.h) y `LAT_STATS` (LATSTATS.h, STM32) a 0 (hecho el 10/11/2026). **`ESP_MOUSE_BLE` (MOUSE_BLE.h) se queda a 1: es el interruptor de la función entera**, no una opción de depuración; a 0 el firmware no lleva ratón (`MOUSE_BLE.cpp` entero dentro de `#if`). Ver `log_cfg.md`.

## Lectura desde el Z80

- **Puerto de la FPGA (para los juegos)**: el STM32 empuja el estado a la FPGA cuando cambia (como mucho cada 8 ms) con dos órdenes del canal de configuración (14 y 15, `mouse_regs.v`), y el Z80 lo lee **sin esperar**: `OUT ($3FEF),$24` (elige el índice 20 del depurador y toma una foto) y 8 `IN`, uno por byte.
  Los bytes: x, y, botones, rueda, rawx, rawy, seq, estado. `rawx`, `rawy` y la rueda son contadores de 8 bits que dan la vuelta: restando la lectura anterior sale el movimiento relativo sin las pérdidas del recorte a la pantalla; `seq` cambia con cada paquete del MCU. Coste: unos 100 µs, como leer el teclado.
  Código: `EXAMPLES/MOUSE/mouseport.inc` (`mp_read`). Test de la FPGA: `tb_dbg.v` (ModelSim, "TODO OK").
  Por qué el índice 20 y no un puerto propio: el decodificador de `$3FEF` ya existe y no gasta otro puerto del mapa. Hay que hacer `OUT` antes de los `IN`, pero son microsegundos. Si algún día hiciera falta, se puede mover a un puerto de 8 bits propio.
- **Comando 77 del MCU** (`EXAMPLES/MOUSE/README.md`): `op 0` lee x, y, botones, dx, dy, rueda y estado; `op 1` centra; `op 2` configura rango y sensibilidad. Con espera activa (cada lectura ~0,3 ms): vale para configurar y para programas sencillos. Falta el `LOAD *MOUSE` de la ROM (`z80rom/`) y la parte del emulador (`raton_mcu_emulador.md`, que también debe implementar el índice 20).
