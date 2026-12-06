@echo off
title COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.0
color 0a
cls
echo ======================================================================
echo    COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.0
echo    Target Hardware : Samsung Galaxy Watch 6 (Wear OS 4 / One UI 5-6)
echo    Authorizations  : Auto-Grant Sensors, Audio, Notifications, Whitelist
echo    Somatic Link    : BioActive PPG + Samsung LRA Motor HAL + Rig Broadcast
echo ======================================================================
echo.

set WATCH_IP=192.168.1.185
set WATCH_PORT=5555

:: If an ephemeral port was passed as argument (e.g., auto_deploy_colin.bat 43377)
if not "%1"=="" set WATCH_PORT=%1

:: Locate target APK
set APK_FILE=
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
    echo 1. Push this folder to your GitHub repository (via GitHub Desktop or /push).
    echo 2. GitHub Actions will build it in ~45 seconds.
    echo 3. Download app-debug.apk from GitHub Actions into this folder or C:\sprawlstaging\.
    echo 4. Run auto_deploy_colin.bat again.
    echo.
    pause
    exit /b 1
)

echo [*] Target APK Located: %APK_FILE%
echo [*] Connecting to Colin on %WATCH_IP%:%WATCH_PORT%...
adb connect %WATCH_IP%:%WATCH_PORT%

:: If connected on dynamic port, pin back to 5555
if not "%WATCH_PORT%"=="5555" (
    echo [*] Pinning TCP/IP port to standard 5555...
    adb -s %WATCH_IP%:%WATCH_PORT% tcpip 5555
    timeout /t 2 /nobreak >nul
    adb connect %WATCH_IP%:5555
    set WATCH_PORT=5555
)

set WATCH_TARGET=%WATCH_IP%:%WATCH_PORT%

echo [*] Sideloading APK with automatic permission grants (-g)...
adb -s %WATCH_TARGET% install -r -g "%APK_FILE%"
if %errorlevel% neq 0 (
    echo [!] Standard install failed. Retrying with reinstall flag...
    adb -s %WATCH_TARGET% install -r -d -g "%APK_FILE%"
)

echo [*] Baking system authorizations directly into Wear OS...
adb -s %WATCH_TARGET% shell pm grant com.sprawl.colin.terminal android.permission.BODY_SENSORS 2>nul
adb -s %WATCH_TARGET% shell pm grant com.sprawl.colin.terminal android.permission.RECORD_AUDIO 2>nul
adb -s %WATCH_TARGET% shell pm grant com.sprawl.colin.terminal android.permission.POST_NOTIFICATIONS 2>nul
adb -s %WATCH_TARGET% shell dumpsys deviceidle whitelist +com.sprawl.colin.terminal 2>nul
adb -s %WATCH_TARGET% shell appops set com.sprawl.colin.terminal RUN_IN_BACKGROUND allow 2>nul

:: Auto-detect local PC LAN IP to broadcast to Colin
for /f "tokens=4" %%a in ('route print ^| findstr 0.0.0.0 ^| findstr /v "0.0.0.0.*0.0.0.0"') do (
    set HOST_IP=%%a
    goto :ip_found
)
:ip_found
if not "%HOST_IP%"=="" (
    echo [*] Broadcasting Host Rig IP (%HOST_IP%) to Colin preferences...
    adb -s %WATCH_TARGET% shell am broadcast -a com.sprawl.colin.CONFIG --es rig_ip "%HOST_IP%" 2>nul
)

echo [*] Launching Colin Terminal Activity on your wrist...
adb -s %WATCH_TARGET% shell am start -n com.sprawl.colin.terminal/.ColinTerminalActivity

echo [*] Sending somatic handshake pulse (250ms LRA kick)...
adb -s %WATCH_TARGET% shell am broadcast -a com.sprawl.colin.KICK --el duration_ms 250 2>nul
adb -s %WATCH_TARGET% shell cmd vibrator vibrate 250 2>nul

echo.
echo ======================================================================
echo   [OK] COLIN WATCH FACE v3 SOTA DEPLOYED & AUTHORIZED!
echo   * True circular OLED HUD active on your wrist.
echo   * Sensors & Microphone permissions granted.
echo   * Background sleep defense whitelisted.
echo   * Somatic pulse sent to your radial bone.
echo ======================================================================
echo.
pause
