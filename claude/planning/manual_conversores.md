# Encargo: documentar en el manual los conversores de juegos AGI y SCUMM

Para otra sesión. **Solo documentación**: añadir al manual de usuario del SD81 Booster (ES y EN) una sección sobre el paquete de conversores. No toques código ni los conversores.

## Qué es el paquete

`GAMECONV/` (en la raíz del repo, sin versionar; se publica como un zip de la release, p. ej. `SD81Booster.<version>.Converters.zip`) contiene las herramientas para que el usuario convierta **sus propias copias** de juegos de Sierra AGI y LucasArts SCUMM v2 al formato que leen los intérpretes del SD81 en el ZX81. **No lleva juegos.** Los intérpretes Z80 ya van compilados, así que el usuario solo necesita **Python 3.8 o posterior** (biblioteca estándar).

La fuente de verdad de las instrucciones es `GAMECONV/README.md` (ES + resumen EN). El manual debe decir lo mismo, adaptado a su estilo; no inventes pasos que no estén ahí.

## Qué hay que explicar (en este orden)

1. Para qué sirve y qué incluye el zip (carpeta `tools/`, `agi/bin/`, `scumm/bin/`, `convert.py`).
2. Requisitos: Python, los datos originales, FPGA y firmware de la release (los intérpretes usan el modo gráfico 160w).
3. Juegos admitidos y no admitidos (tabla del README). Insistir en que **AGI v3 no está admitido todavía** (The Black Cauldron 2.10 de 1988 trae `BCDIR`; hace falta la versión PC 2.00, AGI 2.439).
4. Convertir un juego AGI: carpeta con el nombre del juego (`SQ1`, `SQ2`, `KQ1`, `KQ2`, `PQ1`, `LARRY1`, `BC`; **importa**, porque el conversor aplica ajustes por título), `python convert.py agi RUTA`, resultado en `OUT\AGI\V2G4\...`, copiar `AGI` a la raíz de la SD, cargar con `LOAD *CD "/AGI/V2G4/SQ2"` y `LOAD "AGIVM.B81"`. Guardados en `SAV`.
5. Convertir un juego SCUMM v2: `python convert.py scumm RUTA maniac|zak` (unos 3 minutos), resultado en `OUT\SCUMM\V2\...`, copiar `SCUMM` a la SD, cargar `MANIAC.B81` / `ZAK.B81` desde su carpeta.
6. Tabla de problemas frecuentes (la del README).
7. Aviso legal breve: el paquete no incluye ni distribuye juegos.

## Cómo editar el manual

Flujo docx-first (memoria `reference_manual_docx`): ficheros `MANUAL/ES/SD81_Manual_ES.docx` y `MANUAL/EN/SD81_Manual_EN.docx`; usar la skill `docx` con los helpers de `MANUAL/tools/docx_helpers.py`; validar, renderizar a PDF y mirar la página; actualizar el índice con `MANUAL/tools/update_toc.ps1`; regenerar los `.md` con pandoc + `clean_toc.py`. Sección nueva, probablemente un apéndice o un capítulo «Juegos AGI y SCUMM», con bloques de código oscuros para los comandos. Anotar también el cambio en `claude/planning/manual_pendiente.md` y tacharlo al terminar.

## Pendientes de verificar antes de dar el texto por bueno

- Qué versión mínima de FPGA y de firmware necesitan los intérpretes (el README solo dice «los de esta release»; `compilavm4.bat` aún menciona «FPGA del modo 176»). Poner la versión concreta cuando se publique la release.
- Si el manual ya tiene una sección sobre AGI/SCUMM (teclas de juego, `ENTER`+tecla para las teclas de función): enlazar a ella en vez de repetirla. Las teclas están en `SCUMM/AGI/TECLAS.md`.
- Nombre definitivo del zip y de las carpetas de la SD (`AGI\V2G4` es provisional; si se renombra, cambiar `convert.py` y el README a la vez).
- Los comandos de carga que ve el usuario (`LOAD *CD "/AGI/V2G4/SQ2"` y `LOAD "AGIVM.B81"`) siguen la sintaxis del manual (`LOAD *CD "carpeta"`); no se han probado de punta a punta en la placa desde el paquete.

## Datos comprobados

- `convert.py agi` sobre SQ2: salida idéntica, fichero a fichero, a la del flujo del repo (`compilavm4.bat`); unos 15 s.
- `convert.py scumm ... maniac`: `DATA.BIN`, los 53 `ROOMnn.GFX` y los `.VGM` idénticos a los del flujo del repo; unos 3 minutos.
- El paquete lleva un único gráfico retocado a mano de Maniac Mansion (`preview/objetos/sala01_obj054-bis.png`, el felpudo con la llave); el conversor lo necesita para reproducir la sala 1. Mencionarlo solo si el texto legal lo pide.
