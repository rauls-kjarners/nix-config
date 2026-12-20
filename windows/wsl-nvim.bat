@echo off
set WSLENV=TRID_FILE/p:LOCK_FILE/p
set TRID_FILE=%~1
set LOCK_FILE=%TEMP%\tridactyl-nvim_%RANDOM%.lock
set RUNNER=%TEMP%\tridactyl-nvim.sh

for /f "delims=" %%i in ('C:\Windows\System32\wsl.exe -d NixOS -e wslpath -u "%RUNNER%"') do set RUNNER_WSL=%%i

echo locked > "%LOCK_FILE%"

C:\Windows\System32\wsl.exe -d NixOS -e bash -c "echo '#!/usr/bin/env bash' > %RUNNER_WSL%"
C:\Windows\System32\wsl.exe -d NixOS -e bash -c "echo 'nvim \"$TRID_FILE\"' >> %RUNNER_WSL%"
C:\Windows\System32\wsl.exe -d NixOS -e bash -c "echo 'rm \"$LOCK_FILE\"' >> %RUNNER_WSL%"

wt.exe -w new -p NixOS C:\Windows\System32\wsl.exe -d NixOS -e bash --login %RUNNER_WSL%

:waitloop
if exist "%LOCK_FILE%" (
    ping 127.0.0.1 -n 2 > nul
    goto waitloop
)

powershell.exe -NoProfile -WindowStyle Hidden -Command "(New-Object -ComObject wscript.shell).AppActivate('Firefox') > $null"
