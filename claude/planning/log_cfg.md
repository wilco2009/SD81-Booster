# `/SYS/LOG.CFG`: logs y diagnóstico configurables al arrancar (9 de noviembre de 2026)

Un solo fichero de texto en la SD, que leen los dos firmwares (cada uno ignora las claves del otro). Sin fichero, o sin la clave, valen los valores por defecto.
Formato: líneas `CLAVE=VALOR`; `#` o `;` al principio de línea = comentario; mayúsculas o minúsculas.

```
# /SYS/LOG.CFG
SDLOG=1          # ESP32: copiar todo lo que sale por Serial a /SYS/ESP32LOG.TXT          (defecto 1)
DIAG=0           # ESP32: diagnóstico (DIAG.h): paradas, reintentos UART, resumen cada 10 s (defecto 0)
DIAG_DUMP_S=30   # ESP32: cada cuántos s vuelca el diagnóstico a la SD; 0 = nunca           (defecto 30)
MOUSE=0          # ESP32: prueba sintética del ratón en marcha (MOUSE_TEST.h)                (defecto 0)
STM32LOG=0       # STM32: nivel de log por USB: 0 nada, 1 errores, 2 errores+info           (defecto 0)
STM32LAT=0       # STM32: sacar por USB las líneas [LAT] de LATSTATS cada 10 s               (defecto 0)
```

## Por qué

- El volcado del diagnóstico del ESP32 a la SD pasa por el STM32 (escribe en la SD dentro de `wifi_handler_poll()`): 23-73 ms normalmente y hasta ~1 s en el peor caso medido.
  Con el STM32 reproduciendo VGM eso son saltos de música (por encima de 100 ms el VGM se resincroniza) y además perturba las propias medidas de latencia.
- Los logs del STM32 por USB cuestan tiempo si nadie los lee (el CDC bloquea).

## Qué decide cada cosa

| | Compilación | Arranque (`LOG.CFG`) | En caliente |
|---|---|---|---|
| Diagnóstico del ESP32 | `ESP_DIAG` (DIAG.h): si el código existe | `DIAG`, `DIAG_DUMP_S` | `esp diag on|off|dump` |
| Copia del Serial a la SD | siempre | `SDLOG` | `esp log on|off` |
| Prueba sintética del ratón | `ESP_MOUSE_TEST` (MOUSE_TEST.h) | `MOUSE` (sus resúmenes salen por Serial: los copia `SDLOG`) | `esp mouse on|off` |
| Logs del STM32 | `LOG0`..`LOG3` (GLOBALS.h): qué niveles existen | `STM32LOG` | - |
| Medidas `[LAT]` del STM32 | `LAT_STATS` (LATSTATS.h): si se miden | `STM32LAT` (solo decide si se sacan por USB) | - |

Los niveles del STM32 por encima de los compilados (hoy `LOG0` y `LOG1`) no hacen nada aunque `STM32LOG` los pida.

## La orden `esp` de la consola web (`/debug`)

La contesta el propio ESP32 (no se manda al STM32); su respuesta sale delante del texto normal de la consola.

```
esp                  ayuda y estado
esp log on|off       copiar el Serial a /SYS/ESP32LOG.TXT (hasta el siguiente arranque)
esp diag [n]         últimas n líneas del diagnóstico (20 por defecto)
esp diag on|off      activar o parar el diagnóstico (hasta el siguiente arranque)
esp diag dump        volcar ya el diagnóstico a la SD
esp mouse [on|off]   último resumen de la prueba sintética del ratón; on/off la arranca o la para (hasta el siguiente arranque)
```

## Banderas de medida que conviene revisar antes de una release

`TOOLS/build_release.py` compila con lo que haya en el código: `ESP_DIAG` (DIAG.h), `LAT_STATS` (LATSTATS.h) y `ESP_MOUSE_TEST` (MOUSE_TEST.h) están a **1** ahora mismo,
aunque sus comentarios digan "por defecto 0". `ESP_MOUSE_TEST = 1` manda 100 informes por segundo al STM32 todo el rato.

## Cambios de esta tanda

- STM32: `log_0..log_3` con nivel en ejecución (`log_level`, GLOBALS.h/.cpp) y `log_cfg_load()` (LOGCFG.cpp, nuevo) llamado tras `SD_Init()`.
- STM32, comando 50 (reloj, `cmd_rtc`): quitado el `delay(1)` por carácter (22 ms con el `loop()` parado por cada lectura) y usado `SendByteToZ80_IT`
  (sigue atendiendo VGM/WAV mientras espera al Z80); los `Serial.print` sueltos pasan a `log_2`/`log_1`. **Pendiente de probar en la placa** (que la fecha llegue bien al Z80).
- ESP32: `LOGCFG.h/.cpp` (nuevo), lectura al arrancar tras responder el STM32, `SD_LOG` y `DIAG` respetan la configuración, `MOUSE_TEST` saca por Serial y guarda su
  último resumen, orden `esp` en `handleDebugPoll()`.

## Lo que el STM32 sigue sacando por USB aunque `STM32LOG=0`

Los `log_0..log_3` ya se filtran, pero el firmware tiene ~390 `Serial.print*` directos que no pasan por ellos: el banner de arranque, las respuestas de la consola
serie interactiva y del depurador (`DEBUGGER.cpp`, `process_serial_commands`), y los mensajes de `PLAY`, `WAV`, `SAY` y `RTC.cpp` cuando se usan. Si alguno molesta en
funcionamiento normal, se pasa a `log_1`/`log_2` como se hizo con `cmd_rtc` y el aviso de NTP.
