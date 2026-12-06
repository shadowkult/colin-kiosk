#!/usr/bin/env bash
# COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.5 (LINUX/WSL2)
set -e

WATCH_IP="192.168.1.185"
WATCH_PORT="5555"
if [ -n "$1" ]; then
    WATCH_PORT="$1"
fi

echo "======================================================================"
echo "   COLIN WEARABLE CYBER-DECK // SOTA AUTOMATED DEPLOYER v3.5"
echo "   Hardware Target: Samsung Galaxy Watch 6 ($WATCH_IP:$WATCH_PORT)"
echo "======================================================================"

APK_PATH=""
for p in "app-debug.apk" "app/build/outputs/apk/debug/app-debug.apk" "/mnt/c/sprawlstaging/app-debug.apk" "/mnt/c/Users/$USER/Downloads/app-debug.apk"; do
    if [ -f "$p" ]; then
        APK_PATH="$p"
        break
    fi
done

if [ -z "$APK_PATH" ]; then
    echo "[!] app-debug.apk not found. Push repo or build via GitHub Actions."
    exit 1
fi

HOST_IP=$(ip route get 1.1.1.1 2>/dev/null | grep -oP 'src \K\S+' || echo "192.168.1.100")

echo "[*] APK Located : $APK_PATH"
echo "[*] Host Rig IP : $HOST_IP"
echo "[*] Connecting to Colin..."
adb connect "$WATCH_IP:$WATCH_PORT"

echo "[*] Sideloading SOTA watchface package..."
adb -s "$WATCH_IP:$WATCH_PORT" install -r "$APK_PATH" || adb -s "$WATCH_IP:$WATCH_PORT" install -r -d "$APK_PATH"

echo "[*] Launching Colin Terminal Activity..."
adb -s "$WATCH_IP:$WATCH_PORT" shell am start -n com.sprawl.colin.terminal/.ColinTerminalActivity

echo "[*] Autoconfiguring Rig LAN IP on watch..."
adb -s "$WATCH_IP:$WATCH_PORT" shell am broadcast -a com.sprawl.colin.CONFIG --es rig_ip "$HOST_IP"

echo "[*] Dispatched 250ms LRA somatic handshake..."
adb -s "$WATCH_IP:$WATCH_PORT" shell am broadcast -a com.sprawl.colin.KICK --el duration_ms 250

echo "[OK] Colin Terminal SOTA online."
