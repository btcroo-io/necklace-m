@echo off
setlocal EnableExtensions
cd /d "%~dp0"

REM --- Configure your Pearl pool, wallet, and worker name below ---
set "POOL=stratum+tcp://pearl-us-1.pearlhash.io:9000"
set "WALLET=prl1yourwalletaddress"
set "WORKER=win-rig01"

echo Starting necklace-m on %POOL% (worker: %WORKER%)...
"%~dp0necklace-m.exe" --pool "%POOL%" --wallet "%WALLET%" --worker "%WORKER%" --cert-version auto
set "RC=%ERRORLEVEL%"

if not "%RC%"=="0" (
    echo.
    echo [necklace-m] Exited with error code %RC%.
    pause
)

exit /b %RC%
