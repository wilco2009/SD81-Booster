# Traspaso: leer JPG baseline en el STM32 (comando 76)

Para una sesión nueva (Opus 5.5). Escrito el 5 de noviembre de 2026. Estado del repositorio: rama `master`, commit `9c5550f` en Codeberg y GitHub.

## Encargo

El comando 76 del MCU (`cmd_f_open_img`, `BMP.cpp`) convierte un `.BMP` a una imagen `.I16` de 160x100 con 256 colores y funciona, pero con BMP grandes es **excesivamente lento**.
Un JPG baseline pesa 10-20 veces menos que el BMP, y con la decodificación a 1/8 de escala (solo el coeficiente DC de cada bloque de 8x8) necesita muy poca RAM.
**Objetivo: que el comando 76 acepte también JPG baseline**, con el mismo resultado (`.I16` virtual de 16.516 bytes) y las mismas colocaciones (`fit` 0 estira, 1 con su proporción, 2 recorta).

Orden acordado con el usuario: **1) JPG baseline**, 2) acelerar el BMP actual (filas submuestreadas, lecturas de 512 bytes alineadas, quizá una sola pasada), 3) PNG solo si hace falta (un PNG de una foto pesa solo el 50-70 % del BMP, y el descompresor necesita 32 KB de ventana: no cabe).
Mide antes de optimizar: el firmware ya escribe en el log USB `BMP <ruta>: ok|motivo, N ms` (`COMMANDS.cpp`, `cmd_f_open_img`). Pide al usuario ese N y el tamaño del fichero.

## Cómo está hecho el BMP (la plantilla a seguir)

- `Arduino/SD81BoosterV2_039_STM32/BMP.h` y `BMP.cpp`: portables, **sin Arduino**, se compilan también en el PC. Interfaz: `BmpReader` (`size`, `seek`, `read`), `BmpError` (mensaje de 48 bytes), `BmpWork` (memoria de trabajo, `sizeof` = 6.360 bytes, la reserva quien llama) y `bool bmp_to_i16(BmpReader&, uint8_t fit, uint8_t* out, BmpWork&, BmpError&)`.
- Algoritmo, todo en enteros (PC y STM32 dan **byte a byte lo mismo**): escalado por media de área con pesos enteros (`scale_pass`, un sumidero por pasada), histograma 4-4-4 + median cut a 256 colores, color más cercano por píxel, y cada color de la paleta pasa a las cuatro densidades R, G, B y BRIGHT con `solve_int` (red de la SCART).
- Se lee el fichero **dos veces** (la primera pasada elige la paleta) y siempre hacia delante. Las filas se leen en trozos de 504 bytes.
- `geometry()` reparte qué parte del origen va a qué parte de los 160x100 según `fit`. Reutilizarla tal cual.
- `COMMANDS.cpp`: `cmd_f_open_img` (comando 76) reserva `img` (16.516 B) y `BmpWork`, llama a `bmp_to_i16`, y deja un **handle virtual** (`img_buf`) que `fseek`/`fread`/`fstat`/`fclose` tratan como un `.I16` de solo lectura. Códigos de respuesta: 0..3 handle, `$FF` no existe, `$FE` no se puede convertir (motivo en `/MAN/BMPERR.TXT`), `$FD` sin memoria, `$FC` sin handle o ya hay una imagen abierta.
- Referencia en Python: `EXAMPLES/PHOTO/bmp2i16.py`. Pruebas: `claude/mqtttest/build_bmp.sh` (302 comprobaciones; compara `BMP.cpp` con el Python, con mutaciones), `test_bmp.cpp`, `test_bmp.py`; `build_photo.sh` y `build_imgview.sh` ejecutan los visores Z80 con un MCU simulado que usa el mismo `BMP.cpp`.

## Restricciones

- **RAM del STM32F407:** quedan unos **31 KB de SRAM libres** (la CCM la ocupa el depurador, ~60 KB). Hoy la conversión usa unos 23 KB (16.516 + 6.360). Flash libre: ~150 KB.
- **No hay que compilar el firmware con `arduino-cli`:** lo compila y flashea el usuario. Revisa el código a ojo y prueba la parte portable en el PC. Compilar en el PC con `g++` desde bash (`PATH` con `C:/Mingw64/bin` delante); el subprocess de Python no lo encuentra.
- Reglas del proyecto: nada de `_` en nombres de fichero de la SD; ningún código Z80 por encima de `$8000`; si se añade un comando MCU hay que actualizar `commands[]` y `LAST_COMMAND` (no hace falta aquí: se reutiliza el 76). En el handshake Z80↔MCU, C es el reloj y A no sobrevive a `mcu_send`.
- **Escribe el decodificador propio, a partir de la norma (ITU-T T.81).** No copies código de otras bibliotecas sin comprobar que su licencia encaja con la del repositorio.
- Commit y push solo cuando el usuario lo pida; hay **dos remotos** (Codeberg y GitHub) y `git push origin <rama>` sube a los dos (comprobar con `git ls-remote`). Pie del commit: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>` (o el que indique el entorno de esa sesión).

## Diseño del decodificador (propuesta, a validar)

- Solo **JPEG baseline secuencial** (SOF0, y quizá SOF1), Huffman, 8 bits. Rechazar con un mensaje claro en `BMPERR.TXT`: progresivo (SOF2), aritmético, 12 bits, sin tabla Huffman, CMYK.
- Decodificar cada bloque 8x8 leyendo el DC y **recorriendo los AC solo para avanzar el flujo de bits** (símbolo run/size y salto de `size` bits), sin guardarlos ni hacer IDCT. DC de Y, Cb y Cr → un píxel RGB de la imagen a 1/8 de escala (el valor DC/8 con el desplazamiento de +128; con enteros).
- Muestreo de croma 4:4:4, 4:2:2, 4:2:0 y 4:4:0: la MCU puede ser de 8x8, 16x8, 8x16 o 16x16; cada bloque Y da un píxel a 1/8 y la croma se repite.
- Tablas Huffman: acelerar con una tabla de búsqueda de 8-9 bits; el lector de bits debe manejar `FF 00` y los marcadores `RSTn` (reiniciar el predictor DC).
- No se necesita la imagen a 1/8 entera (4000x3000 → 500x375 píxeles): se **acumula en streaming** sobre el mismo área-promedio que ya hace el BMP, fila de MCU a fila de MCU (las filas llegan de arriba abajo; `geometry()` y los pesos enteros se pueden reutilizar casi tal cual).
- **Dos pasadas:** la paleta necesita el histograma antes de mapear. Con el DC solo, repetir la decodificación del flujo de bits es barato comparado con el BMP; medir. Alternativas: guardar la reducción en 4-4-4 bits, o usar el propio buffer `out`.
- **Orientación EXIF** (APP1, etiqueta 0x0112): las fotos de móvil la usan. Decidir si se aplica (cuesta poco si solo hay que girar al escribir, pero complica el acumulador) o se avisa en `BMPERR.TXT`.
- **Escala según el tamaño del JPG.** El resultado final es de 160x100, así que la pérdida de calidad no viene de la compresión sino de cuántas muestras quedan antes del escalado: con DC solo (1/8), el DC de cada bloque es la media exacta de 8x8 píxeles, equivalente a un filtro de caja, y vale mientras salgan al menos 160x100 muestras (JPG de 1280x800 o más). Con un JPG más pequeño (por ejemplo 640x480 daría 80x60) habría que ampliar la rejilla y saldría en bloques: para esos casos decodificar a 1/4 o 1/2 de escala (IDCT reducida de 2x2 o 4x4) o a escala completa. Elegir la escala por el tamaño de cada fichero (la mayor reducción que aún deje ≥ 160x100 muestras sobre la zona que se va a usar, teniendo en cuenta `fit`). Decidir con los tamaños reales del usuario.

## Dónde hay que tocar

1. Nuevo `JPG.h` / `JPG.cpp` (portables, como `BMP.cpp`), con una función `jpg_to_i16` análoga y, si se puede, compartir con el BMP el escalado, la paleta y el mapeo (extraer a un módulo común en vez de duplicar).
2. `COMMANDS.cpp`, `cmd_f_open_img`: elegir BMP o JPG **por los dos primeros bytes** (`BM` o `FF D8`), no por la extensión. Mantener `BMPERR.TXT` (el stub ya imprime `*BMPERR`) o renombrarlo con cuidado.
3. Visores Z80: `EXAMPLES/IMGVIEW/imgview.asm` (`ext_type`, que compara 4 caracteres: `.JPG` cabe, `.JPEG` no, hay que tratarlo), `EXAMPLES/PHOTO/photo.asm` (`try_load`, que prueba `IMGnnn.BMP` si falta el `.I16`) y el **stub BASIC** del explorador (línea 92 de `SD Content/explorer/EXPLORER.B81`, que manda `.BMP` y `.I16` a la 3000). Los `.P` se regeneran con `claude/b81test` (`my81.exe`; `EXPLORER.P` con `#!basic-start=2`, `AUTOEXEC.P` sin directiva); `SD Content/` está en `.gitignore`.
4. Pruebas: ampliar `build_bmp.sh` (o uno nuevo) con un Python de referencia. Se puede contrastar con Pillow (`Image.draft('RGB', (w//8, h//8))` usa la escala 1/8 de libjpeg, que es solo el DC) y comparar `JPG.cpp` byte a byte con esa referencia; hacer mutaciones como en el BMP.
5. Documentación: `claude/planning/bmp_emulador.md` (spec para el emulador: el comando 76 pasa a aceptar JPG) y `claude/planning/manual_pendiente.md`. **No toques los `.docx` del manual**: hay otra sesión editando el manual (conversores de juegos). Anota el cambio en `manual_pendiente.md` y dilo al usuario.

## No hacer

- No compilar ni flashear el firmware.
- No tocar la FPGA: no hace falta ningún cambio.
- No añadir PNG ni acelerar el BMP en esta primera tarea (van después, a petición).

---

## ESTADO (6 de noviembre de 2026) — tarea 1 hecha en el worktree `blissful-jackson-e1070b`, SIN commit ni push

**Hecho** (todo probado en el PC; **nada compilado con arduino-cli ni probado en la placa**):

- `Arduino/SD81BoosterV2_039_STM32/`: nuevos `I16Common.h/.cpp` (formato, geometría, escalado por área, paleta, color más cercano, extraídos de `BMP.cpp`), `JPG.h/.cpp` (decodificador baseline propio, `jpg_to_i16`, `JpgWork` = 11.824 B → 28.340 B con la imagen), `BMP.h/.cpp` reescritos sobre `I16Common` (`BmpWork` sigue en 6.360 B; la salida del BMP es **idéntica**: `build_bmp.sh` 302/302) y `COMMANDS.cpp` (`cmd_f_open_img` elige BMP o JPG por los dos primeros bytes, `NOT A BMP OR JPG FILE`, log `JPG <ruta>: ok, N ms`).
- Diseño final (desvíos respecto a la propuesta): escala 1/8 (DC) → 1/4 → 1/2 → 1/1 según el tamaño y `fit`, con IDCT reducida por truncado de frecuencias (otra que la de libjpeg, más parecida a la media por área); **la croma de 4:2:0 se decodifica al doble de escala** (2x2 por bloque a 1/8, como libjpeg: a 1/8 acerca el resultado al camino del BMP el doble); **EXIF 1-8 aplicada** (las rotaciones de 90° se hacen transponiendo el acumulador, sin guardar la imagen); la fila de MCU se guarda en `rowbuf` (4.096 B), no la imagen reducida; se lee el fichero dos veces con un salto atrás por pasada. Rechazos con motivo en `BMPERR.TXT`: progresivo, aritmético, 12 bits, CMYK, varios scans, sin tablas, truncado, demasiado ancho para `rowbuf` (>~5.400 px a 1/8 con 4:2:0).
- Z80: `imgview.asm` (`.JPG` y `.JPEG` como los BMP), `photo.asm` (`IMGnnn.JPG` si no hay `.I16` ni `.BMP`; 1.168 B, sigue por debajo de $8000).
- Pruebas: `claude/mqtttest/build_jpg.sh` (+ `test_jpg.cpp/.py`, `EXAMPLES/PHOTO/jpg2i16.py` como referencia en Python con otro orden de cálculo; necesita Python con Pillow y numpy: en esta máquina `C:/Users/aleja/AppData/Local/Programs/Python/Python312`, el script lo busca solo). ~500 comprobaciones, todas bien, ~15 minutos (la referencia en Python es lenta; `JPG_FAST=1` salta las comparaciones largas y tarda ~2 min). `build_imgview.sh` y `build_photo.sh` ampliados con casos JPG (fixture `fixture_300x150.jpg`) y pasan.
- Contra libjpeg (Pillow, `draft`): la reducida a 1/8 sale **idéntica** en gris, 4:4:4 y 4:2:2; un JPG de 12 MP en 4:2:2 da el .I16 **idéntico byte a byte** a libjpeg-1/8 + área + paleta; en 4:2:0 a 0,27/255 de diferencia media.
- Docs: `claude/planning/bmp_emulador.md` (apartado 4 + novedad para el emulador: hay que copiar `I16Common.*` y `JPG.*` y el `COMMANDS.cpp` nuevo, y añadirlos al CMake), `claude/planning/manual_pendiente.md` (punto nuevo; **ningún .docx tocado**), READMEs de IMGVIEW, PHOTO y EXPLORER.

**Pendiente / para el usuario:**
1. Compilar y flashear; abrir un JPG y mirar el log USB `JPG <ruta>: ok, N ms` (pedir N, tamaño del fichero y modelo de cámara). Comprobar RAM libre real (se necesitan 28,3 KB contiguos en total).
2. **Stub BASIC del explorador** (`SD Content/explorer/EXPLORER.B81`, gitignored, no tocado): línea 92 → `IF (E$ = ".BMP") OR (E$ = ".I16") OR (E$ = ".JPG") OR (E$ = "JPEG") THEN GOTO 3000`; regenerar `EXPLORER.P` y `AUTOEXEC.P` con `claude/b81test`. Copiar el `imgview.bin` nuevo a `SD Content/explorer/`.
3. Emulador (Eightyone2): copiar los ficheros nuevos (ver `bmp_emulador.md`).
4. Siguientes tareas del orden acordado: acelerar el BMP (2) y PNG solo si hace falta (3). Con `I16Common` ya compartido, el BMP puede reutilizar el escalado en streaming.
5. Limitaciones conocidas: imágenes de menos de ~320 px de ancho con 4:2:0 pueden bajar una escala por el límite de `rowbuf` (se ven más bloques); JPG sin tabla `Th` > 1 rechazados; sin DNL; el JPG de más de 128 Mpíxeles se rechaza.
