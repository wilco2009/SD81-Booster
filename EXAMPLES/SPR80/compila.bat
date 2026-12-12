@echo off
rem Ensambla SPR80 y copia el binario al emulador.
cd /d "%~dp0"
set DEST=C:\ClaudeCode\Eightyone2\EightyOne\SD81\SD81\TOOLS\SPR80

pasmo spr80.asm spr80.bin spr80.sym || goto error
if not exist "%DEST%" mkdir "%DEST%"
copy /y spr80.bin "%DEST%\SPR80.BIN" >nul || goto error
copy /y SPR80.B81 "%DEST%\SPR80.B81" >nul || goto error
echo OK: copiado en %DEST%
exit /b 0

:error
echo *** ERROR ***
exit /b 1
