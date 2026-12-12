# Manual de usuario: lo que falta añadir o corregir

Lista viva (empezada el 14 de octubre de 2026). Se tacha lo que se hace en los dos manuales
(`MANUAL/ES/SD81_Manual_ES.docx` y `MANUAL/EN/SD81_Manual_EN.docx`: docx primero, ver la nota de memoria
`reference_manual_docx`). Cada punto lleva dónde iría y de qué depende.

## Hecho el 17 de octubre de 2026 (ES y EN, `.docx` y `.md`)

| # | Qué se hizo | Dónde quedó |
|---|---|---|
| 1, 2 | Comandos AT de red (MQTT, SHA-256, HMAC, aleatorios), estados y errores, `/SYS/NET.CFG` | Apéndice M nuevo (Red para programadores) |
| 3 | Juegos por turnos en red: cómo se juega (sala, código, volver, sala llena, relojes), el 4 en raya, el ajedrez, NETCHAT; y la librería `net.inc` / el controlador `game.inc` | sección **9.9** (usuario) y Apéndice M (programadores) |
| 4 | `snap` guarda las mapeadas más las escritas desde el último reset; `snap -a`, todas | Apéndices K y L |
| 5 | CP/M y el depurador | subsección «CP/M y el depurador» al final del Apéndice I, y una limitación en el L |
| 6 | `LOAD *Z81` sin el comando 70: exige el monitor; sin él, informe P | 7.7 (texto y aviso), sección 14 (fila P), tabla de comandos del MCU (el 70 pasa a ser el 75) |
| 7 | Web del depurador: abrirla con la IP, aviso rojo, botones Symbols y Trace, `sym !`, símbolos que no se releen solos | Apéndice L (Desde el navegador, Símbolos y la tabla de la consola) |
| 8 | `ESP32FW.BIN` (sin guion bajo), compatibilidad con módulos viejos y actualización conjunta | 9.7 |
| 9 | **Scrabble en red** | pasado al manual el 5 de noviembre (ver más abajo) |

## Hecho el 5 de noviembre de 2026 (ES y EN, `.docx` y `.md`, con el índice actualizado con Word)

| Qué se hizo | Dónde quedó |
|---|---|
| **Scrabble en red** (inglés y castellano): cómo se juega, tabla de avisos, reparto y valores de las fichas, diccionarios (no incluidos, con los enlaces), `SCRABBLE.SAV`; captura `scrabble_game.png` | sección 9.9 |
| **SPORTS** (Tennis, Hockey, Squash y Practice, en tiempo real) | sección 9.9 |
| La sección 9.9 pasa a llamarse **«Juegos en red»** (SPORTS no es por turnos) y las carpetas de los juegos son `SD81/NETGAMES/` (el manual decía `SD81/TOOLS/`) | 9.9 |
| `game.inc` con jugadas de longitud variable y estado grande (`G_MOVE_VAR`, `G_BIG`), el Scrabble como ejemplo, la capa sin esperas `netq.inc` y `EXAMPLES/NETLAT` | Apéndice M |
| El Scrabble usa tres sprites y hace parpadear el cursor con la máscara a 0 | Apéndice H |
| El joystick ya no pausa el depurador (FPGA `sim_int` rev 0.18) | Apéndices K y L |
| **Scroll por hardware** (HiRes nativo y Spectrum): puerto `$3FEF`, región, búferes, órdenes del motor | Apéndice F, «Scroll por hardware»; una nota en el Apéndice L |
| **Modo 160x100 a 256 colores**, **paleta de 16 colores**, **modo 160x200 a 4 bpp** (ventana, sprites y texto 40x25) y **visor de imágenes** (`.I16`, BMP por el comando 76, PHOTO e IMGVIEW) | Apéndice F (cuatro secciones nuevas) y la tabla de POKEs (2045 = 175 y 176, 2063-2071, 2099) |
| `.BMP` y `.I16` en el explorador | Apéndice J (fila nueva de la tabla de extensiones) |
| `LOAD`, `SAVE` y `LOAD THEN PRINT` resuelven `..` en las rutas | 8.2 |
| Tabla de comandos del MCU: 13, 31, 60-64, 71-72, 73-74 y 76, y una nota con los códigos reservados (22, 39, 51, 70) y los desactivados (46, 47) | 15.5 |

Los cinco apartados que dependen de la FPGA nueva (scroll, 256 colores, paleta de 16, 160x200 y visor) llevan la frase «Esta función necesita la FPGA de la próxima
versión (todavía sin publicar)»: **quitarla al publicar la FPGA**. El `PONG` de `EXAMPLES/NETGAME` no va al manual: es el antecesor del Tennis de SPORTS y una prueba de latencia.

## Hecho el 7 de noviembre de 2026 (ES y EN, `.docx` y `.md`, índice actualizado con Word)

- Apéndice H: los dos formatos de sprite (`POKE 2130`, página 0 = A), el formato B con hoja (`POKE 2129`, máscara en los dos formatos, color transparente en los bits 4-7 de `POKE 2103`), los sprites extra (`POKE 2131`), el límite de tiempo por línea, `LOAD *SPRPAGE` y `LOAD *SPRBASE`, la prioridad de los extra y los ejemplos SPRDBUF y SPRXTRA. Tabla de direcciones hasta 2131.
- Apéndice F: sprites en el 160x100, apartado nuevo «Scroll en anillo de los modos de 160 píxeles» (`POKE 2072-2075`, ejemplos SCRL160 y SPRXTRA), filas nuevas en la tabla de POKEs y los límites de los dos modos corregidos.
- Rangos de `LOAD *ROMLOCK` corregidos (7.5, la orden 68 y el Apéndice F): 2041-2075, 2090-2099 y los sprites 2100-2131. La captura de la web dibuja los dos formatos y los extra, sin el límite de tiempo.

## Release v1.8.0 (7 de noviembre de 2026, ES y EN)

- Fila 1.8 del historial (STM32 2.8, ROM 1.9, FPGA 1.7, WiFi 1.5); fuera los seis avisos «necesita la FPGA de la próxima versión».
- JPG en el visor (Apéndice F, título «PHOTO, IMGVIEW, BMP y JPG»), en el comando 76 y en la tabla del explorador.
- Ayuda de la SD: `SPRPAGE.txt` y `SPRBASE.txt`, citadas en `HELP.txt`.

## Hecho el 9 de diciembre de 2026 (ES y EN, `.docx` y `.md`, índice actualizado con Word)

| Qué se hizo | Dónde quedó |
|---|---|
| **Ratón, teclado y mando Bluetooth** (emparejado, órdenes, estados, modos texto/juego, distribución ES/US, traducción de teclas, `LOAD *PAD "cadena"`, botones del Luna, consola web `esp ble`, problemas frecuentes) | sección **9.10** nueva (9.10.1 a 9.10.5) |
| `LOAD *JOY` / `LOAD *JOY TO J$` y `/SYS/JOYPAD.CFG` | 9.6 (dos párrafos al final) |
| Ayuda de la SD `KEYB.txt`, `PAD.txt`, `MOUSE.txt` | 9.5 (párrafo tras `*` + nombre) y 9.10 |
| Filas 77 (ratón) y 78 (teclado y mando) | tabla de comandos del MCU, 15.5 |
| Puerto del ratón (índice 20), comando 77 y comando 78 (ops 0-10, códigos de tecla) | **Apéndice N** nuevo |
| **Segmentos CS/DS/ES/SS** (modelo, registros `$C0EF-$C4EF`, registro 12 / índice 21 de `$3FEF`, qué va por cada segmento, reglas, SEGTEST) | **Apéndice O** nuevo y una frase en 15.3 |
| **Sprites en 70 y 80 columnas** (280 px, X 32-311) | Apéndice H, apartado nuevo; quitada la frase «no implementados» del Apéndice L |
| **ESTELA**, **SOLITARIO** y **SCUMM** (Maniac Mansion, Zak, Monkey Island: teclas, texto arriba/abajo, ratón, marrón EGA, guardado, menú de Monkey) | secciones **13.7**, **13.8** y **13.9**; dos líneas de ESTELA en los Apéndices F y H |

## Hecho el 12 de diciembre de 2026 (ES y EN, `.docx` y `.md`, índice actualizado con Word)

| Qué se hizo | Dónde quedó |
|---|---|
| Modo guion del emulador (`EIGHTYONE_TEST`, órdenes, modo interactivo, ejemplo) | Apéndice K, apartado nuevo «Modo guion: pruebas automáticas» |
| Snapshots del emulador: `FULLPAG`, `MC45` y segmentos | Apéndice K, «Snapshots» |
| Quitada la frase de que el emulador no tiene el scroll en anillo (ya lo tiene) | 13.7 |
| Capturas del emulador: SPORTS (9.9), ESTELA (13.7 y Apéndice F), SOLITARIO (13.8), Maniac, Zak y Monkey (13.9), explorador (J), emulador (K) y depurador (L); los PNG, en `DOC/img` | — |

## Pendiente

- Capturas que faltan: la figura del mando con los nombres de los botones (9.10.4), los modos 160x200 y `DOC/img/scrabble_start.png`. `POKE 2072-2075` en los snapshots: sin comprobar.
- SCUMM: cómo se arranca ya está en 13.9 (`LOAD FAST "ZAK.B81" THEN GOTO 1` o desde el explorador). El `4/10` sale al cargar en una orden y lanzar con `RUN` en otra. `SPORTS.B81` hace lo mismo y en una línea arranca, pero 9.9 habla de «su programa .P»: comprobar qué fichero lleva Software.zip y ajustar el texto.
- **Supuestos de las secciones nuevas que hay que confirmar al empaquetar:** carpetas `SD81/GAMES/ESTELA` y `SD81/GAMES/SOLITARIO` en Software.zip (donde las copia `compila.bat`); versión mínima de ESTELA = FPGA 1.7 (la de la 1.8); SCUMM descrito como «datos no distribuidos, se convierten en el PC» (13.9).
- **Comprobar al empaquetar la release que lleva el ratón y los segmentos:** versiones mínimas (STM32 con comandos 77/78, ROM con `LOAD *MOUSE/*KEYB/*PAD/*JOY`, FPGA `sim_int` 0.21 para el índice 20 y 0.22 para los segmentos, WiFi con `CMD_BLE`); copiar a Software.zip `EXAMPLES/MOUSE` (`MOUSETEST`, `MOUSEBLE`), `SPR80`, `SEGTEST`, `BTCONFIG`, `ESTELA`, `SOLITARIO`; y la fila nueva del historial (ES y EN) con las versiones de cada parte.
- El filtro de dispositivos del ratón acepta cualquier HID (teclados y mandos BLE incluidos, aunque luego no se interpretan como ratón): decidir si se endurece antes de decirlo en el manual. Un ratón con dirección privada resoluble (RPA) cambiaría de dirección y no reconectaría: sin probar.
- Si cambia el aspecto del 4 en raya tras probarlo en el emulador, rehacer la captura (`DOC/img/connect4_win.png`).
- Falta un ejemplo `EXAMPLES/PADTEST` (leer el op 0 del comando 78) y mencionarlo en el Apéndice N.
- Monkey Island: pendientes de decidir y documentar KABOOM (explosión del cañón, hoy no se dibuja) y las tipografías grandes de títulos y diálogos (`InitCharset`; detalle en `SCUMM/V4/PLAN_M3.md`, M3-8).
- Para las **notas de la release** (no van al manual): el tempo del VGM (la música iba lenta por retrasos acumulados, arreglado), el sondeo del ESP32 cada 3 ms con datos y 15 ms en reposo, y los comandos 66 y 67 sin log por USB.

## Para cada release

- Fila nueva en el historial de versiones (ES y EN), con la versión de cada parte (STM32, ROM, FPGA, WiFi).
- Los WAV de 32 bits por muestra se corrigieron (antes sonaban mal); basta con las notas de la release.

## Cómo se toca

Flujo docx primero con la skill `docx` (no Opus), en ES y EN a la vez, y regenerar los `.md` que
acompañan a cada manual. Antes de dar un punto por hecho, buscarlo en el manual (`pandoc … -t plain`)
y comprobar que los dos idiomas coinciden.

- (2026-12-03, Monkey Island) Ratón: pulsar los dos botones a la vez salta la escena (ESC, como ScummVM v4+); el derecho solo es el clic derecho normal del juego. La interfaz (verbos, frase, inventario) usa la fuente proporcional del juego y sigue a la ventana móvil de 256 px.
- (2026-12-05, Monkey Island) **Guardar y cargar partida: menu como el original (probado en la placa).** SHIFT + S abre el menu (el F5 de ScummVM; no hace nada si el juego lo ha desactivado, p. ej. en alguna escena de la introduccion): el juego se para y sale un recuadro con **Save / Load / Play** (Q/A o SHIFT+7/6 para moverse, ENTER, S/L/P directas, SHIFT+ESPACIO o boton derecho = volver). Save y Load muestran 31 ranuras en paginas de 8 (SHIFT+5/8 cambian de pagina) con el nombre de cada partida; en Save se escribe el nombre de la ranura marcada (letras, numeros, espacio y punto; SHIFT+0 borra; hasta 24 caracteres) y ENTER (u OK) guarda; en Load se elige y ENTER (u OK) carga. Con el raton se pulsan las filas y los botones Prev / Next / OK / Cancel. Los ficheros son `SAVE01.SAV`-`SAVE31.SAV` en la carpeta del juego. No se puede guardar en la sala 0. Quita las teclas provisionales SHIFT+S + digito / SHIFT+L + digito. Textos en ingles (como el menu de Monkey).
- (2026-12-06, Monkey Island) **Inventario: corregido el hueco al perder un objeto** (v4 rellena el hueco, como ScummVM). Sin cambio de uso. Pendiente de decidir y documentar si se hacen: KABOOM (explosión del cañón, hoy no se dibuja) y las tipografías grandes de títulos/diálogos (`InitCharset`, hoy siempre la fuente de 8 líneas). Detalle en `SCUMM/V4/PLAN_M3.md` (M3-8).
- Monkey M3-8: ver SCUMM/V4/PRUEBAS_PENDIENTES.md (H1 menu de insultos, H2 sin aviso de disco, H7 scroll sala 53, inventario sin huecos): sin efecto en el manual.

