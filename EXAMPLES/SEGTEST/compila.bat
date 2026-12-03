@echo off
rem Ensambla SEGTEST. El emulador todavia no tiene los segmentos CS/DS/ES: esto es para la placa con la FPGA
rem de los segmentos (claude/planning/segmentos_z80.md).
cd /d "%~dp0"
pasmo segtest.asm segtest.bin segtest.sym || goto error
echo OK: segtest.bin
echo Copia SEGTEST.BIN y SEGTEST.B81 a la SD (por ejemplo en TOOLS\SEGTEST), carga SEGTEST.B81 y RUN
exit /b 0

:error
echo *** ERROR ***
exit /b 1
