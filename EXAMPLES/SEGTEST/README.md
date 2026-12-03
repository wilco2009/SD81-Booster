# SEGTEST — prueba de los segmentos CS/DS/ES de la FPGA

Programa de prueba para la **FPGA con segmentos** (ver `claude/planning/segmentos_z80.md`). Funciona en la placa con
esa FPGA y en el emulador EightyOne del SD81.

Se ejecuta en FAST y con las interrupciones desactivadas. **Destruye el contenido de las páginas 20-24** (si tienes
ahí un disco RAM de CP/M o pantallas guardadas, se pierden). Deja el mapper y los segmentos como estaban.

## Cómo se usa

1. `compila.bat` (o `pasmo segtest.asm segtest.bin segtest.sym`).
2. Copia `SEGTEST.BIN` y `SEGTEST.B81` a la SD, en la misma carpeta.
3. Carga `SEGTEST.B81` y haz `RUN`. Al acabar sale una línea por cada una de las 11 pruebas y el número de fallos.

`OK` = bien. `FAIL n` = fallo (n son bits, ver la tabla). `NOT RUN` = no se ha hecho.

## Las pruebas

Ventana en el bloque 5 (`$A000-$BFFF`): el mapper pone la página 20, DS = 1 (página 21) y ES = 2 (página 22).

| # | Qué prueba | Bits de `FAIL` |
|---|---|---|
| 1 | Escribir y leer CS, DS, ES, SEGMASK y SS (`$C0EF-$C4EF`), y el bit de activación (registro 12 / índice 21 de `$3FEF`) | 1 CS, 2 DS, 4 ES, 8 SEGMASK, 16 no se activa, 32 no se desactiva, 64 SS |
| 2 | Con los segmentos desactivados, `LD A,($A000)` lee la página base | distinto de 0 |
| 3 | Lectura de datos por DS | distinto de 0 |
| 4 | Escritura por ES (ni DS ni la base cambian) | 1 ES no escrito, 2 DS cambió, 4 la base cambió |
| 5 | `LDIR` de 256 bytes de DS a ES | 1 |
| 6 | `INC (HL)`: lee y escribe en DS | 1 DS mal, 2 ES cambió |
| 7 | `SET 7,(IX+3)` (DD CB d op): lee y escribe en DS | 1 DS mal, 2 ES cambió |
| 8 | `LD (IX+4),n` (DD 36 d n): escribe en ES | 1 ES mal, 2 DS cambió |
| 9 | CS: `CALL $2100` con el bloque 1 desplazado a la página 24, donde hay `LD A,($2200) / LD B,A / LD C,5Ah / RET` | 1 la lectura de `$2200` no fue por DS, 2 el operando no vino de CS, 4 la suma no funciona en el bloque 1 (no se salta) |
| 10 | La pila dentro de la ventana (SP = `$A800`) con SS = 0: `PUSH`, `CALL` y `RET` van a la página base | 1 el `CALL` no volvió bien, 2 el `POP` no recuperó el valor, 4 el `PUSH` no está en la base, 8 ES cambió |
| 11 | Lo mismo con SS = 3: `PUSH`, `CALL` y `RET` van a la página 23 | 1 el `CALL` no volvió bien, 2 el `POP` no recuperó el valor, 4 el `PUSH` no está en la página de SS, 8 la base cambió |

- Si la prueba 1 falla (una FPGA sin segmentos) no se hace ninguna más: todas salen `NOT RUN`.
- **Si se cuelga en la prueba 9**, CS no se aplica (el Z80 ejecuta la ROM de `$2100`).
- **Si se cuelga en la prueba 10 o en la 11**, la pila no va por SS (el `RET` lee la dirección de vuelta de otra página).
- Con la FPGA anterior a SS (solo CS/DS/ES) la prueba 1 da el bit 64 y no se hace ninguna más.

## Lo que NO prueba

- El eco del D-file con CS (solo se ve en SLOW, con la ventana en los bloques 6/7 y CS ≠ 0: la pantalla tendría
  que seguir bien).
- La NMI y las interrupciones (se ejecuta con DI y en FAST).
- La paginación completa (FULLPAG) frente a la simple: funciona en las dos, pero no prueba la vuelta de la suma.

Antes de llevarla a la placa se ha probado en el PC con el Z80 de EightyOne y un modelo de los segmentos
(`claude/mqtttest/build_segtest.sh`): 0 fallos con el modelo correcto, y detecta cada fallo provocado a propósito
(FPGA sin segmentos, registros sin efecto, pila por DS/ES, operandos por DS, lectura-modificación-escritura en ES, pila sin SS).
