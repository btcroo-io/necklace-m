@echo off
setlocal EnableExtensions DisableDelayedExpansion

REM --- Configure your Pearl pool, wallet, and worker name below ---
set "POOL=stratum+tcp://pearl-us-1.pearlhash.io:9000"
set "WALLET=prl1yourwalletaddress"
set "WORKER=win-rig01"

REM --- Optional: enable stability-first NVML auto-tuning ---
REM Note: right-click start.bat -> Run as Administrator to allow GPU clock tuning.
REM set "EXTRA_ARGS=--oc-profile balanced"
set "EXTRA_ARGS="

setlocal EnableDelayedExpansion

pushd "%~dp0" >nul 2>&1
if errorlevel 1 (
    echo [necklace-m] ERROR: Failed to switch to script directory "%~dp0".
    set "RC=1"
    goto :finish
)

if not exist "%~dp0necklace-m.exe" (
    echo.
    echo [necklace-m] ERROR: necklace-m.exe was not found in "%~dp0".
    echo If Windows Defender removed or quarantined it, restore the file and add an
    echo exclusion for this folder under:
    echo   Windows Security -^> Virus ^& threat protection -^> Manage settings -^> Exclusions
    echo Then verify the release SHA-256 hash against SHA256SUMS.txt.
    set "RC=1"
    goto :cleanup
)

if "!POOL!"=="" (
    echo [necklace-m] ERROR: POOL is empty. Edit start.bat and set your Pearl pool URL.
    set "RC=1"
    goto :cleanup
)
if "!WALLET!"=="" (
    echo [necklace-m] ERROR: WALLET is empty. Edit start.bat and set your Pearl wallet address.
    set "RC=1"
    goto :cleanup
)
if "!WORKER!"=="" (
    echo [necklace-m] ERROR: WORKER is empty. Edit start.bat and set a worker name.
    set "RC=1"
    goto :cleanup
)

REM --- Reject embedded double quotes to prevent command injection ---
if not "!POOL!"=="!POOL:"=!" (
    echo [necklace-m] ERROR: POOL must not contain double quotes.
    set "RC=1"
    goto :cleanup
)
if not "!WALLET!"=="!WALLET:"=!" (
    echo [necklace-m] ERROR: WALLET must not contain double quotes.
    set "RC=1"
    goto :cleanup
)
if not "!WORKER!"=="!WORKER:"=!" (
    echo [necklace-m] ERROR: WORKER must not contain double quotes.
    set "RC=1"
    goto :cleanup
)

if /I "!WALLET!"=="prl1yourwalletaddress" (
    echo.
    echo [necklace-m] Please set your Pearl wallet address before mining!
    echo Right-click start.bat -^> Edit, replace prl1yourwalletaddress with your
    echo real Pearl address ^(prl1...^), save the file, and run start.bat again.
    set "RC=1"
    goto :cleanup
)

echo Starting necklace-m on !POOL! ^(worker: !WORKER!^)...
if "!EXTRA_ARGS!"=="" (
    "%~dp0necklace-m.exe" --pool "!POOL!" --wallet "!WALLET!" --worker "!WORKER!" --cert-version auto
) else (
    "%~dp0necklace-m.exe" --pool "!POOL!" --wallet "!WALLET!" --worker "!WORKER!" --cert-version auto !EXTRA_ARGS!
)
set "RC=!ERRORLEVEL!"

echo.
if not "!RC!"=="0" (
    echo [necklace-m] Exited with error code !RC!.
) else (
    echo [necklace-m] Exited cleanly ^(code 0^).
)

:cleanup
popd >nul 2>&1

:finish
if /I not "%~1"=="--no-pause" pause
endlocal & endlocal & exit /b %RC%
