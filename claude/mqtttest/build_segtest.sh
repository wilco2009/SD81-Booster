#!/bin/sh
# EXAMPLES/SEGTEST/segtest.asm en el PC: el Z80 de EightyOne ejecuta la prueba de los segmentos CS/DS/ES con un modelo
# de la memoria paginada y de los segmentos (test_z80segtest.cpp), y con variantes estropeadas a proposito para ver que
# la prueba detecta los fallos. Necesita g++/gcc, pasmo y el nucleo Z80 de EightyOne (Z80SRC).
cd "$(dirname "$0")" || exit 1
Z80SRC="${Z80SRC:-/c/ClaudeCode/Eightyone2/src}"
rm -rf tmp_segtest && mkdir tmp_segtest
(cd ../../EXAMPLES/SEGTEST && pasmo segtest.asm "$OLDPWD/tmp_segtest/segtest.bin" "$OLDPWD/tmp_segtest/segtest.sym") || exit 1
cp test_z80segtest.cpp tmp_segtest/ && cd tmp_segtest || exit 1
gcc -c -O1 -I"$Z80SRC/z80" -I"$Z80SRC" "$Z80SRC/z80/z80.c" -o z80.o || exit 1
gcc -c -O1 -I"$Z80SRC/z80" -I"$Z80SRC" "$Z80SRC/z80/z80_ops.c" -o z80_ops.o || exit 1
g++ -std=gnu++17 -O1 -I"$Z80SRC/z80" -I"$Z80SRC" test_z80segtest.cpp z80.o z80_ops.o -o test_z80segtest.exe || exit 1
./test_z80segtest.exe segtest.bin segtest.sym
