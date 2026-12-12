# Carga rápida a RAM desde el STM32 con /BUSRQ (sin resetear el Z80)

Estado: **idea futura, sin implementar ni probar.** Analizada el 2026-12-04/09.

## Objetivo

Copiar bloques grandes de la SD a la SRAM sin resetear el Z80, parándolo con
`/BUSRQ` en lugar de `/RESET`. Hoy la carga a RAM (p. ej. `load_ROM`) exige
reset del Z80 y de la FPGA.

## Por qué /WAIT no vale

`/WAIT` solo inserta estados de espera. El Z80 mantiene manejados A0-A15 y las
líneas de control, y en un ciclo de escritura también D0-D7. Solo `/BUSRQ` ->
`/BUSACK` pone en alta impedancia A, D, `/MREQ`, `/IORQ`, `/RD` y `/WR` (`/M1`,
`/RFSH` y `/HALT` siguen manejados). `/BUSRQ` se muestrea al final de cada ciclo
de máquina (latencia hasta ~7 T, ~2 us a 3,25 MHz).

## Cómo funciona hoy la carga (leído en el código)

- Firmware: `MEM.cpp` (`write_sram`, `enableMem`, `disableMem`), `COMMANDS.cpp`
  (rama `ROM`: Z80_RESET y FPGA_RESET a LOW, `enableMem`, `load_ROM`, ...).
- `FPGA_RESET` (PB8) = `nRESET` de `SD81.v`. Con `nRESET=0`, la FPGA deja en Z
  A0-A15 (A12x..A10x, A9x..A0x, A15x..A13x) y `nWRx`; `nMEM_OE = nMEM_OEm`
  (pin del STM32); `micro_wr = ~nRESET & ~nWRx` maneja D0-D7 con O0-O7 solo
  mientras `/WE` está baja; `shadowram_we` y su dirección también usan `~nRESET`.
- El STM32 ataca A y `/WE` de la SRAM directamente por las mismas redes.

## Procedimiento propuesto

Señal nueva `BUSLOAD` (STM32 -> FPGA, pin reutilizable) que cualifica a
`fpga_reset`:

```verilog
wire rst_regs  = nRESET | busload;                       // reset de registros
wire load_mode = ~nRESET & (~busload | busack_sync);     // modo carga (mux SRAM)
assign nBUSRQ  = (~nRESET & busload) ? 1'b0 : 1'bz;      // nunca a 1: pull-up del ZX81
```

`busack_sync` = `/BUSACK` con 2 flip-flops. En `SD81.v`, los bloques
`negedge nRESET` pasan a `rst_regs`; los ~10 puntos de modo carga (líneas
284-285, 1102, 1114, 2358-2362, 2397-2398, 2407, 2421) pasan a `load_mode`.
Revisar a mano los `.nreset(nRESET)` de submódulos (sprites, `sim_int`).

Secuencia del STM32:

Entrada
1. `BUSLOAD=1`, y después `FPGA_RESET=0` (el orden evita resetear registros).
2. Soltar `nWAIT` si el Z80 estaba retenido (si no, `/BUSRQ` no se concede).
3. Esperar `/BUSACK` (sin pin libre: ~20 us fijos; la FPGA protege el mux con
   `busack_sync`).
4. `enableMem()` y copiar el bloque.

Salida
1. `disableMem()` (pines en alta impedancia) y esperar ~1 us.
2. `FPGA_RESET=1` (mux a normal, registros intactos).
3. `BUSLOAD=0` (suelta `/BUSRQ`). El Z80 recupera el bus en el siguiente flanco.

## Cosas a resolver / verificar

1. **A16-A18.** `PINS.h` define `A16b/A17b/A18b` (PB11-13) y `enableMem` los
   pone a 0, pero `SD81.v:2393-2398` dice que el MCU solo tiene 16 líneas y que
   la FPGA suelta A18x..A16x en Z salvo con `dbg_loaded`. Confirmar en la
   placa v0.39 si PB11-13 llegan a A16-A18 de la SRAM.
   - Si llegan: variante de `write_sram` de 19 bits con BSRR.
   - Si no: orden 13 del canal CFG (`CMD_BITS=4`, usadas 0-12) que carga
     `load_hi[2:0]`, y en modo carga `{A18x,A17x,A16x} = load_hi` (coexistir con
     `dbg_loaded`, que fuerza 1 en el bloque 7).
2. **Pines `nBUSRQ` (P75) y `nBUSAK` (P69) de la FPGA** están hoy como `output`
   conducidos con `GET_DATA_REG` y `CTRL_CLK` (`SD81.v:159-160`). **No cerrar
   los solder jumpers sin cambiarlo:** `nBUSAK` debe ser entrada y `nBUSRQ`
   tri-state. Comprobar que nada usa esas señales en esos pines.
3. **Líneas de control flotantes** (`/MREQ`, `/IORQ`, `/RD`, `/WR`) durante
   `/BUSACK`: comprobar pull-ups (ZX81 o pull-up interno de la FPGA) y que ROM,
   RAM interna y ULA no reaccionan.
4. **Vídeo.** Con la ULA original la imagen pierde sincronía durante el bloque
   (como con reset); el Z80 atiende un único NMI pendiente al volver. Con los
   modos de vídeo de la FPGA no afecta.
5. **Delay de 13 us en `write_sram`/`read_sram` (`mem_write_lapse`).** Viene del
   primer commit (código heredado de AVR), sin justificación. Sin él falló la
   escritura de la ROM, pero el análisis no lo explica (los tiempos de la SRAM
   son de ns). Con 13 us, ~75 KB/s (512 KB en ~7 s). Para una carga rápida:
   - bajar el delay con `CHECK_ROM` activo (13 -> 5 -> 2 -> 1 -> 0) hasta el
     primer fallo;
   - cambiar `digitalWrite` por BSRR;
   - osciloscopio: `/WE` frente a D0-D7 en el flanco de subida (la FPGA suelta
     D en ns al subir `/WE`: posible hold marginal).
6. **Sin FIFO.** Con la FPGA al límite y el STM32 usándola como puertas, el
   Z80 se para todo el bloque; no hay cuello de botella en la FPGA.

## Descartado

- `/WAIT` solo (no libera los buses).
- Que el propio Z80 copie con `INIR`/`LDIR` (no acelera la carga desde la SD).
- Registro de página con `OE`+`WR` simultáneos (sustituido por la orden 13 del
  canal CFG si hiciera falta).
