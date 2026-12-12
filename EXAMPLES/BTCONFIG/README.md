# BTCONFIG: configurar el ratón, el teclado y el mando Bluetooth y el joystick DB9

Programa en ensamblador (`btconfig.asm`) que configura desde el propio ZX81 los dispositivos BLE del módulo WiFi (comandos 77 y 78 del MCU) y las teclas del joystick DB9 (comando 21, el de `LOAD *JOY`).

Pantalla en **Superfast HiRes Spectrum** (`POKE 2045,172`, 256x192) con color Chroma81: arriba cuatro pestañas con icono (MOUSE, KEYBOARD, GAMEPAD, JOYSTICK). Todos los textos de pantalla están en inglés y debajo el panel de la elegida.

## Cargarlo

Copia `BTCONFIG.BIN` y `BTCONFIG.B81` a la misma carpeta de la SD, carga el `.B81` y `RUN`. En el emulador están en `TOOLS\BTCONFIG` (los copia `compila.bat`).

## Manejo

| Tecla / ratón | Qué hace |
|---|---|
| 1-4 o clic en la pestaña | cambia de pestaña |
| 5 / 6 / 7 / 8 (con o sin SHIFT) | mueve la selección |
| ENTER o clic en un botón | lo ejecuta |
| ESPACIO | sale al BASIC |
| N / J (en una casilla del mando) | la deja sin tecla / como `LOAD *JOY` |

El ratón es opcional: sin ratón, todo se maneja con el teclado.

**Cambiar una tecla** (mando y joystick): ENTER o clic en la casilla (se pone en magenta) y pulsa la tecla del ZX81. SHIFT sola, al soltarla, es SHIFT. En el mando, la línea de abajo tiene además los botones NONE y JOY para el ratón. Un clic fuera de ellos cancela. Cada cambio se manda al momento: en el mando, el op 7 hasta la casilla cambiada, y en el joystick, el comando 21 con las 5. Al arrancar el programa no manda ninguna configuración (el firmware la guarda en `/SYS/JOYPAD.CFG`): solo lee.

## Pestañas

- **MOUSE, KEYBOARD y GAMEPAD.** Arriba, el STATUS (el texto del op 5, que el firmware ya da en inglés, refrescado cada medio segundo: CONNECTED, PAIRING 45S, PASSKEY 123456, SEARCHING, DISABLED, NO MOUSE/KEYBOARD/GAMEPAD, NO WIFI MODULE). Mientras se ve la clave del teclado (PASSKEY), al lado salen los segundos que quedan para teclearla (op 4, "25S"); en PAIRING ya van en el texto: en verde si está conectado, en amarillo si está emparejando o no hay módulo WiFi. Debajo, los botones PAIR (60 s), CONNECT, FORGET, ENABLE y DISABLE, que son las órdenes 1-5 del op 3. El ratón usa el op 3 del comando 77 y los otros dos, el del 78.
- **MOUSE.** Prueba en directo: la posición X/Y y los botones L, M y R.
- **KEYBOARD.** MODE TEXT / GAME (op 6) y LAYOUT ES / US (op 8). Cada medio segundo se consulta el estado real (op 6 con 255), así que también se ve el cambio hecho con CTRL+ALT+ESPACIO:
  - La fila 16 dice KEYBOARD CONNECTED o KEYBOARD NOT CONNECTED.
  - El modo y la distribución puestos se ven con la tinta en rojo. Sin teclado conectado no se marca nada.
  - Con un firmware que no sabe consultar (contesta bit7) se queda marcado lo último que mandó el programa.
- **GAMEPAD.**
  - AS KEYS YES / NO (op 2) y DEFAULT (op 7 con n = 0).
  - La tecla de cada una de las 17 posiciones, en el orden del op 7.
  - El botón o la dirección que se pulsa en el mando se ve en rojo (op 0), para saber cuál es cuál.
  - Mientras estás en esta pestaña el mando **no pulsa teclas**, para que START (NEW LINE) no active botones. Al salir de la pestaña o del programa vuelve a quedar como diga YES / NO.
  - Valores: `JOY` = como `LOAD *JOY`, `---` = ninguna, `SPC` = espacio, `ENT` = NEW LINE, `SHF` = SHIFT.
- **JOYSTICK.** Las 5 teclas de `LOAD *JOY`: UP, DOWN, LEFT, RIGHT y FIRE. Se leen con el op 9 del comando 78 al entrar en la pestaña y cada medio segundo, así que también se ven los cambios hechos con `LOAD *JOY` desde fuera. El `.` no vale (el firmware no lo acepta en el joystick).

## Limitaciones

Las teclas del mando se leen con el op 10 del comando 78 al entrar en la pestaña GAMEPAD. Con un STM32 que no lo tiene (contesta 0x80), el programa enseña los valores de fábrica (direcciones y A/B como `LOAD *JOY`, START = NEW LINE) y después lo último que ha mandado; en ese caso, al cambiar una casilla, el op 7 lleva las anteriores con esos valores supuestos (las de detrás no se tocan) y puede pisar lo guardado en `JOYPAD.CFG`.

Con un STM32 que no tiene el op 9, el joystick hace lo mismo: empieza con 7 6 5 8 ESPACIO y enseña lo último mandado.

El modo y la distribución del teclado sí se leen, pero hace falta firmware nuevo: el STM32 con la consulta (op 6 / op 8 con 255) y el ESP32 que manda la distribución (bit2 de los flags de CMD_KEYB). Con un STM32 viejo se ve lo último mandado; con un ESP32 viejo la distribución sale siempre ES. Al cambiar una tecla del joystick se mandan las 5.

## Ficheros

| Fichero | Qué es |
|---|---|
| `btconfig.asm` | el programa (usa `..\MOUSE\mouselib.inc` para el ratón y el cursor por sprite) |
| `icons.inc` | los 4 iconos de 32x24 (lo genera `gen_icons.py`; no se edita a mano) |
| `gen_icons.py` | dibuja los iconos y escribe `icons.inc` (`python gen_icons.py`) |
| `BTCONFIG.B81` | cargador: `CLEAR 24575`, `LOAD FAST "BTCONFIG.BIN" CODE 24576`, `FAST`, `RAND USR 24576`, `SLOW` |
| `compila.bat` | ensambla con pasmo, comprueba el tamaño y copia el programa al emulador |

Memoria:
- `$6000-$71F0`: programa (por debajo de 32768).
- `$7E00`: buzón del ratón.
- `$A000-$BAFF`: pantalla (bitmap y atributos).

Corre con DI y no toca IX, IY, I ni los registros alternativos. Necesita la ROM sin `LOAD *ROMLOCK`, porque el cursor escribe en los registros de sprite.

## Sin probar

Solo está ensamblado: falta probarlo en el emulador y en la placa.
