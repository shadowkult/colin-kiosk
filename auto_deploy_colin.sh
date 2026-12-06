#!/usr/bin/env bash
# COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.0 (LINUX/WSL2)
set -e

WATCH_IP="192.168.1.185"
WATCH_PORT="5555"

if [ -n "$1" ]; then
    WATCH_PORT="$1"
fi

echo "======================================================================"
echo "   COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.0 (WSL2)"
echo "   Target Hardware: Samsung Galaxy Watch 6 ($WATCH_IP:$WATCH_PORT)"
echo "======================================================================"

APK_PATH=""
for p in "app-debug.apk" "app/build/outputs/apk/debug/app-debug.apk" "/mnt/c/sprawlstaging/app-debug.apk" "/mnt/c/Users/$USER/Downloads/app-debug.apk"; do
    if [ -f "$p" ]; then
        APK_PATH="$p"
        break
    fi
done

if [ -z "$APK_PATH" ]; then
    echo "[!] app-debug.apk not found. Build via GitHub Actions or GitHub Desktop first."
    exit 1
fi

echo "[*] APK Located: $APK_PATH"
echo "[*] Connecting to Colin on $WATCH_IP:$WATCH_PORT..."
adb connect "$WATCH_IP:$WATCH_PORT"

if [ "$WATCH_PORT" != "5555" ]; then
    echo "[*] Pinning TCP/IP port to standard 5555..."
    adb -s "$WATCH_IP:$WATCH_PORT" tcpip 5555 || true
    sleep 2
    adb connect "$WATCH_IP:5555" || true
    WATCH_PORT="5555"
fi

WATCH_TARGET="$WATCH_IP:$WATCH_PORT"

echo "[*] Sideloading APK with automatic permission grants (-g)..."
adb -s "$WATCH_TARGET" install -r -g "$APK_PATH" || adb -s "$WATCH_TARGET" install -r -d -g "$APK_PATH"

echo "[*] Baking system authorizations directly into Wear OS..."
adb -s "$WATCH_TARGET" shell pm grant com.sprawl.colin.terminal android.permission.BODY_SENSORS 2>/dev/null || true
adb -s "$WATCH_TARGET" shell pm grant com.sprawl.colin.terminal android.permission.RECORD_AUDIO 2>/dev/null || true
adb -s "$WATCH_TARGET" shell pm grant com.sprawl.colin.terminal android.permission.POST_NOTIFICATIONS 2>/dev/null || true
adb -s "$WATCH_TARGET" shell dumpsys deviceidle whitelist +com.sprawl.colin.terminal 2>/dev/null || true
adb -s "$WATCH_TARGET" shell appops set com.sprawl.colin.terminal RUN_IN_BACKGROUND allow 2>/dev/null || true

# Broadcast LAN IP
LAN_IP=$(hostname -I 2>/dev/null | awk '{print $1}')
if [ -n "$LAN_IP" ]; then
    echo "[*] Broadcasting Host IP ($LAN_IP) to Colin preferences..."
    adb -s "$WATCH_TARGET" shell am broadcast -a com.sprawl.colin.CONFIG --es rig_ip "$LAN_IP" 2>/dev/null || true
fi

echo "[*] Launching Colin Terminal Activity on watch..."
adb -s "$WATCH_TARGET" shell am start -n com.sprawl.colin.terminal/.ColinTerminalActivity

echo "[*] Sending somatic handshake pulse..."
adb -s "$WATCH_TARGET" shell am broadcast -a com.sprawl.colin.KICK --el duration_ms 250 2>/dev/null || true

echo "[OK] Colin Terminal v3 online with authorizations baked in."
