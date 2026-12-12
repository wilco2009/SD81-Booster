# SPR80 -- sprites en 70 y 80 columnas

Prueba de los sprites en los modos Superfast de texto ancho (`LOAD *COL70` y
`LOAD *COL80`). Cada píxel de sprite vale **dos** píxeles del texto (como en
32 columnas): el área visible son 560 píxeles de texto = **280 de sprite**, con
la X de sprite de **32 a 311**; la Y es la de siempre (32-223).

## Uso

Cargar `SPR80.B81` y hacer `RUN`. El programa de máquina `SPR80.BIN` hace todo: no
vuelve a BASIC para cambiar de modo. Dibuja su propia pantalla de texto en la
pantalla alternativa (`$8000`, `POKE 2096-2098`) con una regla de cifras arriba y
abajo (unidades en las filas 0 y 23, decenas en las 1 y 22) y un bloque negro en la
primera y la última columna, y pone el modo con `POKE 2045` (173 = 70 columnas,
174 = 80). Empieza en 70 columnas.

| Tecla | Acción |
|-------|--------|
| SPACE | Cambia entre 70 y 80 columnas (repinta el texto y cambia el modo) |
| M     | Congela / reanuda el cuadrado que se mueve |
| Q     | Salir (apaga los sprites y vuelve a BASIC en modo normal) |

## Qué se tiene que ver

| Sprite | Dónde | Qué debe verse |
|--------|-------|----------------|
| 0 (rojo) | Y=24, recorre de X=24 a X=314 | Entra y sale por los dos lados, recortado en X=32 y X=312, sin saltos ni parpadeo |
| 1 y 2 (verde) | Y=48, X=32 y X=304 | Cuadrados de 16×8 píxeles de texto, **pegados** a los bordes izquierdo y derecho del texto (el bloque negro de la primera y última columna) |
| 3 y 4 (azul) | Y=72, X=28 y X=308 | Solo se ven 4 píxeles de sprite (8 de texto) de cada uno: recorte exacto por los dos lados |
| 5 y 6 (magenta) | Y=96, X=32 y X=311 | Una columna de **1 píxel de sprite** (2 de texto), la primera y la última del área; no se ve nada fuera |
| 7 y 8 (rojo) | Y=0 | Arriba del todo, izquierda y derecha |
| 9 y 10 (azul) | Y=184 | Abajo del todo, izquierda y derecha (la última línea es la 191) |
| 11 (verde) | Y=96, X=168 | Dos píxeles de sprite en el centro |

## Calibración

Si todo está desplazado por igual (por ejemplo, los cuadrados verdes dejan un hueco
a la izquierda o se pasan a la derecha), la constante a retocar es `off` de
`spr_geom80` (al final de `FPGA/SD81V2.1000/sprite_engine.v`): 21 en 70 columnas
y 19 en 80, el primer píxel del texto más 1 ciclo de retardo. Con `POKE 2094`
(desplazamiento) y `POKE 2095` (recorte) los sprites tienen que seguir al texto.

## Ensamblar

```
pasmo spr80.asm spr80.bin spr80.sym
```

o `compila.bat` (copia `SPR80.BIN` y `SPR80.B81` a la carpeta del emulador). El
código está por debajo de `$8000`.
