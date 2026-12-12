# Revisión del manual contra fuentes y emulador (2026-12-12)

Manual revisado: `MANUAL/ES/SD81_Manual_ES.md` (versión con los cambios del 12-12, sin commit).
No se ha modificado nada del manual. Referencias: número de sección y, entre corchetes, línea del `.md` ES.

Gravedad: **E** = incorrecto · **I** = incompleto · **D** = dudoso (no comprobado del todo).

## Estado (2026-12-12): aplicado a los manuales ES y EN, sin commit

- Todo corregido salvo `LOAD *ICHR`, que está sin documentar **a propósito**.
- El sostenido `=` del PLAY se ha arreglado en el **firmware** (`play_command_parser.cpp`, placa y emulador); falta grabarlo en la placa.
- El punto **D** de 9.8 (TELNET en Software.zip) era un error de este informe: sí está (`SD81/TOOLS/TELNET/TELNET.P`).
- Fallos encontrados y **no** corregidos: `SAVE FAST "x" STR$` cuelga el emulador (ROM `SaLoScreen` sin terminar, no se documenta); una voz de PLAY que solo contiene `)` deja colgado el interface (el manual lo avisa).
- El apartado 10.1 en inglés, que era mucho más corto, ya está completado a partir del español.

## Guía rápida y capítulos 1-7

- **E** 2.4 [729-741]: «Naranja parpadeante = esperando a la FPGA» no cuadra con el firmware. La espera real a la FPGA (`FPGA_DONE`) ocurre con el LED en **rosa** parpadeante, y la tabla no menciona ni el rosa ni el **azul** parpadeante del arranque (`SD81BoosterV2_039_STM32.ino`, `setup()`).
- **I** 2.4 [733]: el parpadeo azul/rojo no es solo «error inicializando la SD»: sale también si no se puede abrir `/SYS/SDBOOST.ROM`.
- **I** 7.6 [989-998]: falta `.B81` (BASIC en texto, se convierte a .P; errores en `THEN PRINT "*B81ERR"`); tampoco remite a los directorios `.T81` de 8.6.
- **E** 9.8 [1420]: `LOAD "TELNET.P"` sin `FAST` carga de **cinta** (modo por defecto, ver 6.1). Debe ser `LOAD FAST "TELNET.P"`.
- **D** 9.8 [1418]: dice que TELNET está en Software.zip; el `SD81Booster.1.8.Software.zip` actual no lo lleva. Comprobar al empaquetar la próxima versión.
- **E** 9.9 [1448, 1490]: «carga su programa .P, que es un cargador pequeño». Los juegos en red van como **`.B81`** (`CHESS.B81`, `CONNECT4.B81`, `SCRABBLE.B81`, `SPORTS.B81`, `NETCHAT.B81`), tanto en Software.zip 1.8 como en la SD del emulador. El propio texto de SPORTS [1572] ya dice `.B81`. Además, el `.B81` se arranca con `LOAD FAST "X.B81" THEN GOTO 1` o desde el explorador, y eso solo se explica en 13.9.

## 10 y Apéndice A: PLAY (contrastado con `play_command_parser.cpp`; puede ser fallo del firmware más que del manual)

- **E** 10.1 [1766] y Apéndice A: «`=` sube un semitono». El firmware solo sube con `#`, que el ZX81 no tiene; `=` se ignora. No hay forma de escribir un sostenido.
- **E** 10.1 [1768] y Apéndice A: «`£` delante de una nota = bemol». `£` llega como `&`, que es **silencio**. El bemol lo hace `$`.
- **E** Apéndice A: «`U` activa la envolvente». Es al revés: `W<n>` la activa en el canal y `U` la **desactiva** (vuelve al volumen `V`).
- **E** 10.1 [1814-1816] y Apéndice A, tabla W: el valor de `W` se escribe tal cual en R13 del AY. No hay traducción al estilo Spectrum: W0-W3 son el mismo «decae y silencio», W4-W7 «ataca y silencio», y las formas repetidas son 8, 10, 12 y 14. Se admite 0-15.
- **E** Apéndice A: `M<n>` (selección de canales y ruido) el firmware lo **ignora**.
- **E** Apéndice A: la ligadura `-` no está implementada (`4-3A` suena como `3A`). También en el consejo de 10.1 [1790].
- **E** Apéndice A, duraciones 10-12: los tresillos duran en el firmware **la mitad** de lo que dice la tabla (10 = 0,083 s; 11 = 0,167 s; 12 = 0,333 s a 60 bpm).
- **E** 10.1, ejemplos [1758, 1796, 1802]: `O45C…` se lee como octava 45 (inválida, se ignora junto con la duración); `T1805C` como tempo 1805; `O35C…` igual. Hace falta separar con `N` (`O4N5C`). La frase «en la octava 4» del primer ejemplo sale bien solo porque 4 es la de defecto.
- **E** 10.1 [1794] y Apéndice A: `T` no es solo de la primera voz; en cualquier canal cambia el tempo global.
- **I** 10.1: no se dice la duración por defecto (es la 4, corchea con puntillo).

## Apéndice B (PEG)

- **E** Apéndice B: `SHR` y `SHL` están cambiados. En `PEG.cpp` y en `EXAMPLES/PEG/peg.py`, `4E` es **SHL** (izquierda) y `4F` es **SHR** (derecha).

## Capítulos 11 y 12

- **E** 11.5 [2083]: el rango de la tabla de color «14336--14463» está mal; es `$C000-$C7FF` (49152-51199). 14336 es la zona de caracteres.
- **E** 11.5 [2097]: remite a la «sección 10.6», que no existe.
- **E** 11.5 [2129]: texto roto («- del vídeo.»): faltan las explicaciones de las líneas 35 y 45 (`POKE 16418`).
- **I** 11.5, ejemplo [2105]: `SPEC-81-128.BIN` solo está en `EXAMPLES/P` del repositorio, no en SD Content ni en Software.zip; quien tenga solo la SD no puede ejecutar el ejemplo.
- **D** 11.4 [2059]: «suelta la tecla cuando haya arrancado»: la ROM espera a que se suelte **antes** de cargar `n.ROM`, así que no arranca hasta soltarla.

## Capítulos 13 y 14

- **E** 14, tabla de errores [2655-2662]: varios códigos no coinciden con el firmware (`COMMANDS.cpp`; letra = `F` + estado). **J** = ya existe, en `*MKDIR` y mover/renombrar (no «disco lleno»); **K** = fichero demasiado grande (no «ya existe»); **M** = error al escribir, p. ej. SD llena (no «directorio no vacío»; `*RD` de una carpeta con ficheros da **I**); **N** = lectura incompleta (no «permiso denegado»); **H** es sobre todo «el directorio no existe o no es un directorio» (no solo fallo de tarjeta); **L** = no se pudo crear el fichero de destino.
- **I** 14: faltan **R** (orden de VGM sin fichero preparado), **S** (operación no permitida, p. ej. escribir en un `.T81`) y **T** (`LOAD *JOY` con una cadena que no vale).
- **E** 13.7 [2520]: `LOAD *JOY "OPQA "` asigna arriba=O, abajo=P, izquierda=Q, derecha=A: el joystick queda cruzado. Como la orden es arriba/abajo/izquierda/derecha, es `"QAOP "`, que además **ya es la de fábrica** (no hace falta ninguna). El mismo error está en `EXAMPLES/ESTELA/README.md`.
- **E** 13.5 [2449]: «Línea 190: espera a que se pulse cualquier tecla; al pulsarla vuelve a la línea 15». Es al revés: mientras **no** se pulsa vuelve a la 15; al pulsar, sigue a la 200.
- **I** 13.4 [2375-2403]: el listado conserva líneas sin uso (75-77, `POKE 1024`, que es ROM; y 2000-2050, copia de la subrutina 1000).
- **D** 13.5 [2415]: carga de `/SCR/`; en la SD del emulador la carpeta es `/SD81/scr`. Comprobar dónde queda en el paquete.

## Capítulos 15 y 16

- **E** 15.5 [2896]: comando 21 (JOY): el orden es **arriba, abajo, izquierda, derecha, fuego** (como en 9.6), no «izquierda, derecha, arriba, abajo».
- **E** 15.5 [2915]: el comando 22 figura como `BINARY_SAY` funcional, pero en el firmware es `cmd_spare` (no hace nada), como dice la propia nota de la línea 2909.
- **E** 15.5 [2931-2933]: `STOP_VGM`, `PAUSE_VGM` y `CONT_VGM` **sí devuelven** un byte de estado (12 si no hay VGM abierto).
- **I** 15.5 [2830-2843]: falta el código de estado 10 (error de `.B81` o de snapshot).
- **E** 16.2 [2996]: «Error J al guardar = tarjeta llena». J es «ya existe» (crear carpeta o renombrar); al llenarse la SD sale **M** (ver tabla del cap. 14).
- **I** 16.1 [2983-2985]: mismos problemas que la tabla de LED de 2.4.
- **E** 16.8 [3057]: `LOAD "SD81TEST.P"` sin `FAST` carga de cinta.
- **E** 16.8 [3063]: «las 20 pruebas automáticas»; `EXAMPLES/SD81TEST/README.md` dice 21.

## Apéndices E y F (primera parte)

- **E** Ap. F, «Sincronización con VSYNC» [3648]: remite a la «sección 14.2»; es la 15.2.
- **I** Ap. F [3488-3495]: la tabla de `POKE 2045` omite 173/174 (70 y 80 columnas), que luego se citan [3579].
- **D** Ap. F, scroll por hardware [3543-3547]: `OUT (C),$40` no es una instrucción Z80; convendría escribirlo como carga de `A` y `OUT (C),A`.
- **E** Ap. F, doble buffer [3660-3760] (también en EN): el texto tiene **marcas de markdown impresas** (`` `B` ``, `**espejo**`, `>`, `\-`), un título vacío y una línea suelta «asm».
- **E** Ap. F, WRX [3770]: el ejemplo `LOAD "HRCHESS"` sin `FAST` carga de cinta.
- **I** Ap. F, «Resumen de POKEs»: faltan 173/174 (70/80 columnas), 2040 (interrupciones simuladas), 2094 y 2095 (ajuste de 80 columnas). Los sprites (2100-2131) van aparte.

## Apéndices C, G, H e I

- **E** Ap. G [3955]: «comando MCU BINARY SAY (16h)»: el comando 22 no hace nada (ver 15.5); los alófonos se usan hoy por nombre con `LOAD *SAY`.
- **E** Ap. C [3380]: la lista de vocales incluye «AH», que no está en la tabla de alófonos del Ap. G, y omite «AR», que sí está.
- **E** Ap. I [4145]: «256 KB de directorio, 2 MB de datos cada una»: el propio apéndice [4155] habla de **256 entradas** de directorio.

## Apéndice J (explorador): describe la versión antigua

Referencia: `EXAMPLES/EXPLORER/explorer.asm` y su `README.md`.

- **E** [4339]: dice Superfast HiRes Spectrum de 42 columnas con fuente comprimida; hoy es Superfast **texto de 70 columnas** (solo el visor `.SCR` usa HiRes).
- **E** [4375-4393]: el stub BASIC impreso está anticuado: no trata `E` (editar), `.BMP/.JPG/.I16`, `.B81` ni `USR >= 256`.
- **E** [4389]: los ficheros que gestiona el propio explorador son `.VGM`, `.PEB`, `.SCR` y `.TXT`, pero el stub actual trata además `.B81` y las imágenes.
- **I** «Navegación»: faltan **E** (editar con `EDIT.BIN`), **SHIFT+E** (fichero nuevo), **L** (ver como texto), **K** (ayuda), **I** (IP) y **H** fuera del panel.
- **I**: no se menciona el **ratón** Bluetooth en el explorador.
- **D** [4452]: SHIFT+ESPACIO da «comilla inversa»; el README dice que se ve como `£`.

## Apéndice K (emulador)

- **E** [4577, 4622]: AUTOEXEC.P no «se ejecuta al arrancar»: se ejecuta al escribir `RUN` sin programa en memoria (como dice 5.4).
- **E** [4654]: arrastrar y soltar no admite solo `.P`: también `.81`, `.B81`, `.B82`, `.BAS`, `.TXT`, `.O`, `.TZX`, `.TAP`… (snapshots no, eso es correcto).
- **D** [4555]: teclas del joystick «5/8/7/6 + Espacio»: según el código (`mcu_fw.cpp`, `JoyTurn`) al arrancar la MCU emulada impone las de fábrica, `Q A O P` + Espacio. Sin probar con mando.
- **I**: no se documentan los menús **Control → SD81 Booster: Bluetooth gamepad** ni **SD81 Booster: open the WiFi module's web page**.
- **E** [4819]: «por línea de comandos y al arrastrar, solo ficheros `.P`»: la línea de comandos solo admite ficheros `.ini` de configuración (`app.cpp`).

## Comprobado en el emulador

- **I** `LOAD *CP` (cap. 7): no se dice que **sobrescribe el destino sin avisar** (informe 0/0 y contenido reemplazado). Mover/renombrar, en cambio, se niega (J).
- `LOAD *RD` de una carpeta con ficheros da **I/0** (confirma lo dicho sobre la tabla de errores).

## Cosas que existen y no están en el manual

- `LOAD *ICHR [STOP]` (ROM `CmdICHR`, comandos 46/47 del MCU): no aparece en ES ni en EN.
- `LOAD FAST`/`SAVE FAST "nombre" STR$` (pantalla, el «SCREEN$» del ZX81; ROM `SaLoScreen`): no se menciona.

## Otros

- **E** [5230] (EN [5125]): el pie «Manual de Usuario SD81 Booster v1.0 — …» está **en mitad del documento**, entre los apéndices M y N.

## Alcance y límites de esta revisión

- Se ha leído la edición en español; la inglesa solo se ha consultado donde aparecía un fallo. Lo normal es que comparta los mismos errores.
- Casi todo está comprobado **leyendo los fuentes** (ROM, firmware, FPGA, emulador). En el emulador solo se han probado el arranque de juegos `.B81`, `*CP` sobre un fichero existente, `*RD` de una carpeta llena y `LOAD` sin `FAST`.
- Nada se ha probado en placa. No se han verificado: la tabla de alófonos uno a uno, los registros del AY, la tabla de teclado de CP/M, las teclas del monitor una a una ni la afirmación de los 78 sprites de SCUMM (13.9).
- El manual no se ha modificado.
