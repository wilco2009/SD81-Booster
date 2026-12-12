# Sprites por hoja (formato B, 4 bits por píxel): encargo para la rama `fpga-sprites-hoja`

Estado: **exploración**. Rama `fpga-sprites-hoja` (creada sobre `master` 5db1c6d, en este repo). No se fusiona ni se sube sin que el usuario lo pida.
Redactado el 6 de noviembre de 2026 tras un análisis en otra sesión (resumen abajo). El usuario quiere probarlo y **adaptar el intérprete de AGI** como caso real.

## 1. Objetivo

Sustituir el formato de sprites actual (A: 8x8, 1 bit por píxel, color tinta/papel por fila y máscara; tablas de 32 B en la sombra) por un formato nuevo (B):

- **4 bits por píxel**, índice 0 = transparente (sin capa de máscara ni color por fila), color por **`pal16`** (16 entradas programables, 15 útiles).
- **Hoja de sprites**: el sprite lleva una cabecera pequeña con un **puntero** a sus gráficos, que están en RAM normal. Animar = cambiar el puntero.
- Mantener **64 sprites y K = 12 por línea**. Que sirva en todos los modos (normales, 160x100 a 8 bpp y 160x200 a 4 bpp).
- Incluye «sprites en el 160x100 a 8 bpp» (hoy solo hay sprites en el 4 bpp).

Decisión del usuario: **se adaptan todos los juegos existentes** (Mario, Scrabble, SPRDBUF, AGI...), así que A se **sustituye**, no convive. Pero **no se baja K por debajo de 12 sin consultar** (el Mario necesitaba 12; regla «sin regresiones», memoria `feedback_no_regressions`).

## 2. Qué hay hoy (leído, no hace falta releerlo todo)

- `FPGA/SD81V2.1000/sprite_engine.v`: 64 sprites, K=12 slots de línea. Recorre los 64 (1 paso cada uno, lee la Y), y a los que cortan la línea les carga X bajo, X alto, color de la fila, píxel de la fila y máscara de la fila (5 pasos por sprite). Un paso por ciclo de `pixel_cnt`. La tabla vive en la sombra: `$0C00 + sprite*32 + campo` (0-31) y `$1800 + (sprite-32)*32 + campo` (32-63); campos 0 activo, 1 X bajo, 2 X alto, 3 Y, 4-11 color, 12-19 píxel, 20-27 máscara. El Z80 la escribe con `POKE 2100,n` (elige sprite) y `POKE 2101..2128` (`sprite_poke_wr` en `SD81.v`). `spr_en` (64 FFs) guarda el activo (bit 0 de `POKE 2101`).
- El motor es **compartido por todos los modos**; solo cambian `pos_x`, `pos_y`, `row_ok` y el color de salida (`SD81.v` ~960-1020 y 1814-1882: `video = sprite_active_final ? ~pixel : serial_output`, `{ink,paper} = sprite_active_final ? color : attr_o`).
- En el 4 bpp (`mode160.v`) el sprite pisa al fondo con su color de 4 bits pasado por `pal16` (`lvl16 <= pal16[... spr_hit & img_on ? c4 : idx_cur[3:0]]`) y `spr_x`/`spr_y`/`spr_row_ok` salen de `mode160`. En el 8 bpp no hay sprites (`m160_spr = sf160_en & sf160_4bpp`).
- Ventana de carga: el motor empieza en el hsync (`pixel_cnt` ~22 en 80 columnas) y para en `limit` = 195: unos **170 pasos**. En el 8 bpp la imagen no lee hasta el 242, así que `limit` se podría subir a ~236 (~210 pasos).
- Dato **medido** (rama de 64 sprites, 6/10/2026): K=8 -> 12 costó **+230 LUTs y +18 slices** (~57 LUTs por slot). Estado actual: LUTs ~70 %, slices ~92 %. Los apuntes del repo ponen el techo práctico en 93-95 % de slices para cerrar los 208 MHz del PDM.
- Informes: `claude/planning/modos_160_sprites_mixto.md`, `claude/planning/fpga_recursos.md` (sección 5 y 6), `claude/planning/mode160_emulador.md`, memoria `project_fpga_resources_report`.

## 3. Diseño propuesto (a discutir con el usuario, no está decidido)

| | A (hoy) | B (propuesto) |
|---|---|---|
| Píxel | 1 bit + color de la fila + máscara | 4 bits, 0 = transparente |
| Fila | 3 bytes | 4 bytes (nibble alto = píxel de la izquierda, como la imagen de 4 bpp) |
| Pasos por sprite cargado | 5 | X bajo, X alto, puntero (1 o 2 bytes), 4 de datos = **7 u 8** |
| FFs por slot | 33 | ~42 |

- **Cabecera** (propuesta): activo, X bajo, X alto, Y, puntero. Opciones para el puntero: 16 bits (2 pasos) o 1 byte de «página» de 32 B dentro de un bloque de 8 KB con base en un registro (1 paso, hoja alineada). **Decidir.**
- **Dónde va la cabecera**: se puede seguir usando la ventana `POKE 2100/2101..` (la FPGA no usa ningún POKE entre 2129 y 2999, hay sitio para más campos) y la tabla de la sombra (la cabecera cabe de sobra en 32 B). **Decidir** si se mantiene la ventana o se hace otra interfaz.
- **Presupuesto de tiempo**: caso peor 2 + 64 + 12·8 = 162 pasos, justo dentro de 170. Mejoras posibles: subir `limit` en los modos 160, leer solo los sprites activos en vez de los 64, puntero de 1 byte.
- **Salida en los modos normales** (idea a comprobar): con sprite, mandar el índice de 4 bits como `{ink, paper}` iguales y `video` a 1, o el camino que resulte limpio, para que cada píxel lleve su color sin tocar el atributo del fondo. Habrá que mirar el camino del atributo y los modos Spectrum / HiRes / Superfast.
- **En el 8 bpp**: `mode160` da `spr_x`, `spr_y` (fila de la imagen, `ly[7:1]` + 32) y `spr_row_ok`; el multiplexor de salida elige `pal16[idx]` donde hay sprite (`sel16` por píxel).
- **El 0 es transparente**: un sprite con negro opaco (color 0 hoy) necesita otra entrada de `pal16` (decidir cuál) y el BRIGHT no da el mismo negro en todos los modos (en el 160, BRIGHT suma luz a los tres canales). Comprobar antes de convertir los juegos.
- **Coste estimado** (estimación, no medida): cada slot cuesta casi lo mismo que uno de A (~57 LUTs; B tiene un multiplexor de 4 bits y una cadena de prioridad más corta) y hay ~50 LUTs fijos de máquina de carga y puntero. K=12 debería caber en el margen (~+100-120 LUTs). **Hay que medirlo** antes de fiarse.

## 4. Fases

0. **Medir** el área real del motor actual con síntesis jerárquica en la VM de ISE (alias `ise-vm`, ver memoria `reference_ise_vm_ssh`; script `claude/planning/fpga_hier_report.py`). Sirve para calibrar el resto.
1. **FPGA**: `sprite_engine.v` con el formato B (y los dos pasos del puntero), `mode160.v` + `SD81.v` para sprites en 8 bpp y la salida en los modos normales. Adaptar `tb_sprite_engine.v` (compara con `sprite_slot` de la v1.6.0: habrá que reescribir la referencia), `tb_mode160_spr.v` y la salida. ModelSim local. Medir LUTs, slices y holgura a 208 MHz.
2. **Software de base**: `LOAD *SPRITE` de la ROM (`z80rom/extracmdcode.inc.asm`, `sdhandler.inc.asm:~2006` restaura la tabla en un snapshot), el MCU si guarda las tablas del depurador, SPRDBUF, el emulador (`SD81Booster.cpp` en `Eightyone2/EightyOne`, ver memoria `reference_emulator_copy_folders`) y las notas para el manual (`claude/planning/manual_pendiente.md`; **no tocar los `.docx`**).
3. **AGI** (caso real, repo `SCUMM`, ver §5).

## 5. Intérprete de AGI

- Vive en **`C:\ClaudeCode\SD81-Booster\SCUMM\AGI`**, que es **otro repositorio** (`https://github.com/wilco2009/SCUMM.git`, rama actual `agi-mode160w`). No está en este repo ni en una worktree nueva de él, y la copia local tiene cambios sin commitear del usuario (`AGI/V2/ENGINE/tests.inc` modificado, `AGI/V3/` sin seguir): **no tocar esa copia**; si hace falta, crear una `git worktree add` aparte de ese repo con una rama nueva (por ejemplo `agi-sprites4`).
- AGI en 160w (4 bpp, GFX4=1) ya usa los **64 sprites hardware** (`ENGINE/agihws.asm`, `agicel.asm`, tablas de `TOOLS/agi2spr.py`), con mosaicos 8x8 a **2 colores por fila**; la prioridad contra la imagen es una **máscara por píxel que calcula el Z80** (`MSGBUF`/`PROW`). Los colores exactos de 16 colores solo se usan en las rutinas por software (add.to.pic, rótulos anchos, show.obj; `agisw4.asm`, `agispr.asm` `plot4`).
- Lo que ganaría AGI con B: sprites hardware **con los 16 colores exactos de cada celda** (sin el límite de 2 por fila), la máscara de prioridad pasaría a ser «píxeles a 0» y quizá varias rutinas software sobrarían. Lo que cuesta: 32 B por celda en vez de 24, y como la máscara depende de la posición, **cada sprite necesita su propio búfer de gráficos** (la hoja compartida entre sprites sirve poco en AGI, sí en juegos como el Mario).
- Referencias en ese repo: `AGI/PLAN160W.md` (fase 3 y 3b), `AGI/ESTUDIO_160x168.md`, `AGI/V2/TOOLS/agi_vm.py` (modelo de Python: `hw_sprites()`, `sw_blit()`, `render()`), arnés `AGI/V2/ENGINE/test` y `cmp_vm.py`. El Z80 debe seguir igual al modelo en SQ1, KQ2, PQ1, SQ2 y KQ1.
- Antes de tocar AGI, el emulador y la FPGA nueva deben poder dibujar el formato B.

## 6. Reglas del usuario que aplican

- **No compilar el firmware del STM32 por iniciativa propia**; el usuario compila y graba. ModelSim local sí; síntesis en la VM de ISE para medir, sí (no se programa ninguna placa).
- Sin `_` en nombres de ficheros del ZX81 o de la SD. Sin código Z80 por encima de `$8000`. Los ensambladores: `pasmo` en este repo, `zmac` para CP/M.
- Comandos nuevos del MCU: además de `commands[]`, subir `LAST_COMMAND` en `COMMANDS.h`.
- Commit y push **solo si el usuario lo pide**; pie de commit `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>` (o el modelo que corresponda). Los dos remotos: `origin` empuja a Codeberg y a GitHub.
- No fusionar ni tocar `master`.

## 7. Preguntas abiertas para el usuario

1. Puntero de 1 byte (hoja alineada, base en un registro) o de 2 bytes.
2. ¿Se mantiene la ventana `POKE 2100/2101..` con campos nuevos, o interfaz nueva?
3. ¿Qué entrada de `pal16` hace de negro opaco, o se reserva una?
4. Si la medición dice que K=12 no cabe: ¿se acepta bajarlo, o se mira el búfer de línea (sin slots, limitado por tiempo)?
5. ¿Se mantiene A en algún modo mientras dura la exploración, para no romper los juegos hasta convertirlos?

## 8. Resumen del análisis previo (por si hace falta contexto)

- B cabe en K=12 solo si **sustituye** a A (si convivieran, cada slot tendría que servir a los dos formatos y el margen daría ~2-3 sprites).
- C (255 colores, 8 bits) con slots solo cabe con K≈8 (77 LUTs por slot) y 12 pasos por sprite; la alternativa es un **búfer de línea de sprites** (sin slots, limitado por tiempo, ~100-150 LUTs estimadas, sin medir ni simular). Se deja para después.
- La hoja de sprites cambia dónde viven los gráficos, no el límite K (que viene de los slots de línea, es decir, del área).
