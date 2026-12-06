@echo off
title COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.5
color 0a
cls
echo ======================================================================
echo    COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.5
echo    Hardware Target : Samsung Galaxy Watch 6 (40mm / 44mm)
echo    Two-Way Messaging // Speech-to-Text // LRA Direct Haptics
echo ======================================================================
echo.

set WATCH_IP=192.168.1.185
set WATCH_PORT=5555
if not "%~1"=="" set WATCH_PORT=%~1

:: Detect Host PC Local IP on 192.168.1.x
for /f "tokens=4" %%a in ('route print ^| findstr 0.0.0.0 ^| findstr 192.168.') do (
    set HOST_IP=%%a
)
if "%HOST_IP%"=="" set HOST_IP=192.168.1.100

set APK_FILE=

:: Locate compiled APK
if exist "app-debug.apk" (
    set APK_FILE=app-debug.apk
) else if exist "app\build\outputs\apk\debug\app-debug.apk" (
    set APK_FILE=app\build\outputs\apk\debug\app-debug.apk
) else if exist "..\app-debug.apk" (
    set APK_FILE=..\app-debug.apk
) else if exist "C:\sprawlstaging\app-debug.apk" (
    set APK_FILE=C:\sprawlstaging\app-debug.apk
) else if exist "%USERPROFILE%\Downloads\app-debug.apk" (
    set APK_FILE=%USERPROFILE%\Downloads\app-debug.apk
)

if "%APK_FILE%"=="" (
    echo [!] ERROR: app-debug.apk not found!
    echo.
    echo Please push this folder to your GitHub repo via GitHub Desktop.
    echo GitHub Actions will build it in ~45 seconds.
    echo Then download app-debug.apk into this folder or C:\sprawlstaging\.
    echo.
    pause
    exit /b 1
)

echo [*] Target APK Located : %APK_FILE%
echo [*] Host PC Rig LAN IP : %HOST_IP% (Wrist Link Target)
echo [*] Connecting to Colin over Wi-Fi ADB (%WATCH_IP%:%WATCH_PORT%)...
adb connect %WATCH_IP%:%WATCH_PORT%

echo [*] Installing Colin Kiosk Terminal SOTA to watch...
adb -s %WATCH_IP%:%WATCH_PORT% install -r "%APK_FILE%"

if %errorlevel% neq 0 (
    echo [!] Sideload failed. Retrying with downgrade flag...
    adb -s %WATCH_IP%:%WATCH_PORT% install -r -d "%APK_FILE%"
)

echo [*] Launching Colin Terminal on your wrist...
adb -s %WATCH_IP%:%WATCH_PORT% shell am start -n com.sprawl.colin.terminal/.ColinTerminalActivity

echo [*] Configuring Rig LAN IP automatically via broadcast intent...
adb -s %WATCH_IP%:%WATCH_PORT% shell am broadcast -a com.sprawl.colin.CONFIG --es rig_ip "%HOST_IP%"

echo [*] Dispatched 250ms LRA somatic handshake pulse...
adb -s %WATCH_IP%:%WATCH_PORT% shell am broadcast -a com.sprawl.colin.KICK --el duration_ms 250

echo.
echo ======================================================================
echo   [OK] COLIN TERMINAL SOTA ONLINE ON YOUR WRIST!
echo   * Top Arc: Clock, Battery, and Socket Diode active.
echo   * Middle Card: Incoming transmission box ready.
echo   * Rig IP automatically wired to %HOST_IP%:8765.
echo   * You can now turn Wireless Debugging OFF on the watch.
echo ======================================================================
echo.
pause
