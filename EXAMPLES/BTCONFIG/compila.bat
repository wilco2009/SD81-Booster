@echo off
rem Ensambla BTCONFIG (para la placa, copia BTCONFIG.BIN y BTCONFIG.B81 a la misma carpeta de la SD) y lo copia al emulador.
rem icons.inc lo genera gen_icons.py (python gen_icons.py), solo hace falta si se cambian los iconos.
cd /d "%~dp0"
pasmo -I ..\MOUSE btconfig.asm btconfig.bin btconfig.sym || goto error
rem el programa debe acabar antes del buzon del raton ($7E00 = 32256): 32256 - 24576 = 7680 bytes
for %%F in (btconfig.bin) do if %%~zF GTR 7680 (echo *** btconfig.bin pisa el buzon del raton *** & goto error)
if not exist \ClaudeCode\Eightyone2\EightyOne\SD81\SD81\TOOLS\BTCONFIG mkdir \ClaudeCode\Eightyone2\EightyOne\SD81\SD81\TOOLS\BTCONFIG
copy /y btconfig.bin \ClaudeCode\Eightyone2\EightyOne\SD81\SD81\TOOLS\BTCONFIG\BTCONFIG.BIN >nul || goto error
copy /y BTCONFIG.B81 \ClaudeCode\Eightyone2\EightyOne\SD81\SD81\TOOLS\BTCONFIG\BTCONFIG.B81 >nul || goto error
echo OK: btconfig.bin (copiado a TOOLS\BTCONFIG del emulador)
exit /b 0

:error
echo *** ERROR: se para aqui ***
exit /b 1
