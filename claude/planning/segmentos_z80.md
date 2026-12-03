# Segmentos al estilo 8086 para el Z80 (estudio)

Inicio: 2026-12-02. Estado: **integrado en las fuentes de la FPGA (SD81.v, sim_int.v rev 0.22), sintetizado
(+74 LUTs, 97 % slices, cumple tiempos), PROBADO EN PLACA 2026-12-02 con SEGTEST (todo OK); SS añadido y probado el 2026-12-03**. `.mcs` y prueba en `build/segmentos/`
(anterior en `build/backup-segmentos/`); programa de prueba `EXAMPLES/SEGTEST` (probado en el PC con
`claude/mqtttest/build_segtest.sh`). Emulador hecho (SEGTEST OK). Falta: monitor del depurador, snapshots y manual (propuesta 5).

## Idea

Tres registros en la FPGA que eligen la página de memoria según el tipo de acceso
del Z80: **CS** (código: opcodes y operandos), **DS** (origen: lecturas de datos) y
**ES** (destino: escrituras de datos). Para saber qué es cada lectura hace falta
seguir las instrucciones (parser).

## Decisión 1 (2026-12-02): el segmento se suma al mapper — opción (b)

```
sram_page = block[A15:A13] + (SEGMASK[A15:A13] ? seg[clase] : 0)     (mod 64)
```

- `block[]` es la tabla de 8 bloques de 8 KB de siempre (SD81.v, "MEMORY MAPPER").
  El mapper pone la base; el segmento solo desplaza, en páginas de 8 KB.
- `SEGMASK` (8 bits): en qué bloques actúan los segmentos. La ROM (bloque 0) y las
  variables del sistema quedan fuera si su bit está a 0.
- Al reset CS = DS = ES = 0 y SEGMASK = 0: **idéntico a hoy** para todo el software.
- Una rutina que reescriba el mapper no deshace los desplazamientos.
- Una ventana de N bloques ve N páginas consecutivas a partir de la base del mapper
  más el segmento: con DS se mueve toda la ventana de datos de un golpe.
- Granularidad de 8 KB (solo A13-A18). La de 16 bytes del 8086 queda descartada:
  pondría un sumador en todas las líneas de dirección de la SRAM.
- Descartadas: (a) sustituir el mapper en una ventana (todos los bloques verían la
  misma página), (c) sustituirlo del todo (rompe la ROM) y (d) tres tablas de mapper
  (más general, pero 4 OUT para mover 32 KB y el puerto antiguo junta las tablas).

### Prioridad dentro de `sram_page` (de más a menos)

1. Tabla de caracteres de QS en el refresco (`block[4]`).
2. Ventana del monitor del depurador (página 63 en el bloque 1).
3. Ejecución en `$C000-$FFFF` en modo 48K (`block[{0,A14,A13}]`).
4. **Nuevo:** `block[b] + seg[clase]` si `SEGMASK[b]`.
5. `block[b]`.

`p63_lock` se comprueba sobre la página final (con el desplazamiento ya sumado).

## Clasificación de los ciclos

| Ciclo | Cómo se sabe | Clase |
|---|---|---|
| M1 (opcode y prefijos) | `/M1` bajo desde T1 | CS |
| Lectura de operando (n, nn, d, el op de DD CB d op) | tabla de longitudes + contador | CS |
| Otra lectura de memoria | `/RD` bajo (baja con `/MREQ` en T1) | DS |
| Escritura de memoria | `/MREQ` bajo con `/RD` alto | ES |
| Refresco, E/S, reconocimiento de INT | sin cambio | — |

- El parser amplía `m1_tracker` (sim_int.v), que ya sigue CB/ED/DD/FD: falta la
  tabla "bytes de operando tras el opcode" (0, 1 o 2; con DD/FD, +1 por el `d` en las
  formas con (HL), DD 36 = 2, DD CB = 2; en ED solo las LD (nn),rr / LD rr,(nn) = 2).
- Hay T3+T4 de la M1 (~600 ns) para decodificar antes de la siguiente T1.
- Todo en el dominio `iclock` (ver la nota de reloj en `m1_tracker`).

## Decisión 2 (2026-12-02): escrituras a ES, salvo lectura-modificación-escritura y pila

- Escrituras normales (`LD (HL),r`, `LD (nn),A`, `LD (IX+d),n`, LDI/LDIR, INI...) → **ES**.
  Que un programa lea luego por DS lo que escribió por ES es parte del modelo de
  programación, igual que en el 8086, y SEGMASK lo limita a los bloques de la ventana.
- **Lectura-modificación-escritura** (una instrucción lee y escribe la misma
  dirección): INC/DEC (HL), CB con (HL) salvo BIT, DD/FD CB, RLD/RRD → **DS en la
  lectura y en la escritura** (decidido 2026-12-02): modifican el mismo byte que se
  lee con `LD A,(HL)` dentro de la ventana.
- **Pila** → sin segmento; desde la decisión 6, por SS (SS = 0 = sin segmento) (confirmado 2026-12-02: no ligada a DS, para que cambiar DS
  dentro de una subrutina no mueva la dirección de vuelta): PUSH, POP, CALL, CALL cc, RET, RET cc, RETI, RETN, RST,
  EX (SP),HL/IX/IY, la respuesta a INT (`/M1` + `/IORQ`) y el RST 38h que inyecta
  sim_int. Los operandos de CALL siguen siendo CS.
- **NMI**: la FPGA no tiene el pin `/NMI` (solo sabe si el generador está activo,
  `NMIon`). La respuesta a la NMI es una M1 normal en PC seguida de dos escrituras:
  no se distingue con seguridad de la instrucción que había en PC. Regla propuesta:
  **con la NMI activa (SLOW) la pila no puede estar en un bloque de SEGMASK**. En
  FAST/Superfast no hay NMI y la detección es completa. Alternativa estudiable:
  detectar la T de más de la M1 de respuesta (5 T) antes de la primera escritura.

## Decisión 3 (2026-12-02, confirmada): eco del D-file — CS solo donde el ZX81 puede ejecutar

La FPGA ya hace de ULA: toda M1 con A15 = 1 y bit 6 del dato a 0 es un NOP forzado
(`forced_NOP_start`), salvo que MC45 lo impida (`M1NOT_signal`: `A15 & (~A14 |
mc45_ext67)` con `EN_MC45`). Así que CS (en M1 y operandos) solo se suma si la zona
es ejecutable:

```
cs_ok = ~A15 | (EN_MC45 & (~A14 | mc45_ext67))
```

En el resto de la zona alta solo hay M1 de vídeo (el salto a DFILE+$8000) y ven el
mapper sin desplazar, como hoy. Es la misma condición que ya usa MC45: 1-2 LUTs y
ninguna regla nueva para el programador. En Superfast nadie salta al D-file.

- El refresco (tabla de caracteres, WRX con I en RAM) no se clasifica: no le afecta.
- DS/ES en los bloques 2/3 (variables del sistema, D-file, BASIC) o en el 0 (ROM)
  es responsabilidad del programa: la ROM lee y escribe ahí.

Páginas de 5 bits (medio paginado): la suma da la vuelta en 32 (se descarta el bit 5)
para no salir de la mitad de la RAM elegida; con FULL_PAGING, en 64.

## Decisión 4 (2026-12-02): puertos

- **CS, DS, ES y SEGMASK: puerto `$C0EF-$C3EF`** (opción B). `OUT (C),A` con
  B = $C0 + registro (0 CS, 1 DS, 2 ES, 3 SEGMASK; 4 SS desde la decisión 6, `$C4EF`); `IN A,(C)` los lee.
- **Activar / desactivar: registro nuevo en `$3FEF`**, siguiendo su protocolo
  (sim_int.v): `OUT $44` y el OUT siguiente es el **registro 12** (bit 0: 1 activa,
  0 desactiva). Los registros 8-11 son del scroll; el 12 está libre. Para leerlo,
  `OUT $25` → el IN devuelve el **índice 21** (el 20 es el ratón).
- Con el bit a 0 todo es como hoy, valgan lo que valgan CS/DS/ES/SEGMASK: el
  programa puede prepararlos y activarlos de golpe. Al reset, a 0.
- El bit vive en sim_int.v (donde se decodifica `$3FEF`) y sale como `seg_en`.

## Decisión 6 (2026-12-03): registro SS para la pila

- **SS**, quinto registro del puerto: `$C4EF` (B = $C4), 6 bits, se lee con IN. Los
  accesos de pila (los de la decisión 2) suman **SS** en vez de ir sin segmento.
- **SS = 0 al reset = la pila sin segmento**, exactamente como antes: es una
  ampliación sin regresiones. La regla de la NMI en SLOW no cambia.
- Sirve para que cada proceso tenga su pila en su página, en la misma dirección
  lógica. Ojo (igual que el modelo *small* del 8086, que supone SS = DS): las
  variables locales a las que se llega con `(IX+d)` o con un puntero `(HL)` son
  **datos** y van por DS; con SS ≠ DS se leen de otra página.
- Descartado por ahora: un modo en que `(IX+d)` vaya por SS (como BP en el 8086),
  hasta que haya un caso real.
- SEGTEST: prueba 11 (PUSH, CALL y RET con SS = 3) y SS en la prueba 1 (bit 64).
- Sintetizado 2026-12-03: 4.532 LUTs (+11 sobre CS/DS/ES), 3.014 registros, 1.377 slices (96 %), cumple tiempos.
  `.mcs` y SEGTEST en `build/segmentos-ss/`. PROBADO EN PLACA el 2026-12-03 (SEGTEST 11/11 OK) y en el emulador.

## Propuesta 5: monitor, snapshots y emulador (mecánico)

- **Monitor del depurador**: mientras corre (`dbg_mon`), segmentación suspendida
  en hardware (`seg_activo = seg_en & ~dbg_mon`); el monitor ve la memoria por el
  mapper, como hoy, y muestra/edita CS, DS, ES, SEGMASK y el bit.
- **Snapshots `.Z81`**: 5 bytes más en el estado de la FPGA (CS, DS, ES, SEGMASK,
  bit); el monitor los restaura al final (comando 75), primero los registros y el
  bit el último. Subir la versión del formato; los snapshots viejos cargan con
  todo a 0.
- **Emulador (EightyOne SD81)**: ahí la CPU sabe qué hace cada acceso, así que
  clasificar es directo; añadir los puertos, el registro 12/índice 21 y el snapshot.
- **Manual**: apéndice nuevo (modelo de programación, reglas: pila fuera de la
  ventana en SLOW, bloques 0/2/3 bajo responsabilidad del programa).

## Conflictos pendientes de decidir

2. ~~Eco del D-file~~: decisión 3.
3. ~~Pila y NMI~~ y 4. ~~Leer después de escribir~~: ver decisión 2.
5. ~~Páginas de 5 bits~~: decisión 3 (vuelta en 32).
6. Lectura de los registros: el `IN` del mapper devuelve la base; el monitor, los
   snapshots `.Z81` y el emulador tienen que guardar CS/DS/ES/SEGMASK.
7. Sombra y doble búfer por dirección lógica: escribir por ES en un bloque visible
   se comporta igual que paginar ese bloque hoy.
8. ~~Puerto~~: decisión 4. Análisis que llevó a ella — puertos ocupados hoy: ULA (A0 = 0), NMI
   (A1 = 0), AY (`~A5 & A2 & A1`, decodificación parcial), mapper `$E7` (más el
   pseudo-bloque 8 del doble búfer), MCU `$A6/$A7/$AE/$AF`, `$FB` (ULA Spectrum),
   Chroma `$7FEF`, depurador `$3FEF` (con índices).
   - A. Índices nuevos en `$3FEF`: sin decodificador nuevo, pero dos OUT por cambio
     (índice y valor) y el índice lo comparte el depurador y el ratón.
   - B. Puerto nuevo `$C0EF-$C3EF`: `OUT (C),A` con B = $C0 + registro (CS, DS, ES,
     SEGMASK), un solo OUT por cambio, `IN A,(C)` para leerlos (~10 LUTs).
   - C. Bits libres del puerto del mapper: descartada (en medio paginado B y el dato
     ya se usan enteros; riesgo de regresión).

   Cambiar CS mientras se ejecuta en un bloque desplazado cambia el código bajo los
   pies, igual que hoy con el mapper.

## Usos posibles

### 1. XMOVE del CP/M 3 (primera prueba real del mecanismo)

Hoy (`C:\ClaudeCode\CPM3_SD81`, `bank.z80` `?move`, `memory_map.md` §"?xmove /
?move"): `?xmove` memoriza el contexto destino (B) y origen (C), y `?move` copia
en trozos de hasta 128 bytes a través de `@bnkbf`, con **dos cambios de banco por
trozo** (origen → `@bnkbf` → destino). Por eso el código de `?move` tiene que estar
duplicado en la zona que existe en los dos contextos y sus variables en el banco 7.

Con segmentos:

```
?move:  DS = página(contexto origen) − página(contexto actual)
        ES = página(contexto destino) − página(contexto actual)
        SEGMASK = bloques de la zona bancada
        activar (registro 12 de $3FEF)
        LDIR de BC bytes, DE → HL de una vez (ojo: LDIR copia (HL) → (DE))
        desactivar
```

- Sin `@bnkbf`, sin trozos y sin cambios de banco: una sola LDIR. Para un sector de
  disco (128-512 bytes) desaparecen 2-8 pares de cambios de banco.
- El código de `?move` deja de necesitar estar duplicado (CS = 0 y el mapper no
  cambia) y sus variables ya no tienen por qué vivir en el banco 7.
- Requisito: que la diferencia de página entre dos contextos sea la misma en todos
  los bloques de la zona bancada (un solo desplazamiento por segmento). Comprobarlo
  en el mapa de `memory_map.md`; si no lo es, hay que usar una ventana menor.
- La pila del CP/M sigue fuera de la segmentación (decisión 2); si hay
  interrupciones simuladas durante la LDIR y su rutina toca datos de la zona
  bancada, verían DS/ES: activar los segmentos solo alrededor de la LDIR (y con DI
  si hace falta).
- Es un cambio pequeño en un sitio que ya existe y se puede medir (tiempo de
  lectura/escritura de disco antes y después).

### 2. Sistema tipo DOS (idea, 2026-12-02)

Modelo "small" del 8086 o el *split I&D* del PDP-11 (Unix V6/V7): con CS ≠ DS en la
ventana, cada programa tiene código y datos en las mismas direcciones lógicas pero
en páginas distintas (ventana de 32 KB → 32 KB de código + 32 KB de datos). El
núcleo vive fuera de la ventana: llamadas al sistema y copias entre procesos con
DS/ES + LDIR; cambio de proceso = CS/DS/ES + SP. Hace falta un trampolín fuera de la
ventana para los saltos *far*, que el ensamblador o el compilador pongan las
constantes en el segmento de datos, y funcionar en FAST/Superfast (la regla de la
pila en SLOW).

## Coste MEDIDO (2026-12-02)

Prototipo completo (decisiones 1-4: `seg_tracker` en sim_int.v, registros y puerto
`$C0EF-$C3EF` con lectura, registro 12 / índice 21 de `$3FEF`, suma en `sram_page`
con `cs_ok`, suspensión con `dbg_mon`). Síntesis completa en la VM de ISE (XST + MAP
+ PAR + BitGen), referencia y prototipo a la vez, sobre el árbol de trabajo actual
(sprite_engine.v sin commitear incluido). La referencia coincide con SD81_map.mrp.

| | Referencia | Prototipo | Diferencia |
|---|---:|---:|---:|
| Slice LUTs | 4.447 (77 %) | 4.521 (79 %) | **+74** |
| — como lógica | 4.205 | 4.282 | +77 |
| Slice registers | 2.972 | 3.009 | +37 |
| **Slices ocupados** | 1.385 (96 %) | **1.399 (97 %)** | **+14** |
| Tiempos | cumplen | cumplen (margen 27,8 ns) | — |

- **Cabe**: coloca, enruta y cumple tiempos. Quedan 31 slices libres (2 %).
- XST fusiona solo el `m1_prev` y el latch del opcode con los de `m1_tracker`, así
  que no hace falta unir los dos módulos para ahorrar.
- El camino de dirección Z80 → SRAM (A13x-A18x) gana un sumador de 6 bits; no tiene
  restricción de tiempos en el .ucf (no lo mide PAR). A 3,25 MHz hay cientos de ns
  de margen, pero conviene medirlo en la placa.
- Banco de pruebas del parser (`segmentos_z80/tb_seg.v`, ModelSim): 18 secuencias
  (operandos, DD CB, pila, RMW, LDIR, prefijos repetidos), 0 errores.
- Fuentes del prototipo: `segmentos_z80/patch_seg.py` aplica los cambios a copias
  de SD81.v y sim_int.v (`python patch_seg.py <carpeta>`). No se ha tocado el
  proyecto. En la VM: `~/segbase` y `~/segproto`.

Probado en placa el 2026-12-02 con SEGTEST: todo OK. Falta: el monitor del depurador, snapshots, emulador y manual
(propuesta 5), y validar el parser con HALT, NMI y las M1 del vídeo en hardware.

## Coste estimado antes de medir

| Parte | LUTs | FF |
|---|---:|---:|
| Registros CS/DS/ES/SEGMASK y su escritura | ~10 | 26 |
| Sumador de 6 bits + multiplexor de clase | ~15 | — |
| Parser: tabla de operandos + contador | ~40-80 | ~4 |
| Pila y lectura-modificación-escritura (decisión 2), respuesta a INT | ~20-35 | ~3 |
| **Total** | **~85-140** | **~33** |

FPGA hoy (SD81_map.mrp): 4.447 LUTs (77 %), **1.385 slices de 1.430 (96 %)**. Las LUTs
caben; los slices son el límite y la colocación varía ±3 % por cualquier cambio
(ver fpga_recursos.md). Hay que medirlo con una síntesis real.
