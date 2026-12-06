# COLIN SOTA v5.0 // DEDICATED WEARABLE CYBER-DECK TERMINAL
===============================================================================
A sovereign, retro-futurist Wear OS Kiosk Terminal styled after `colin_terminal_icon.png`
for the Samsung Galaxy Watch 6 (Exynos W930 / Wear OS 4+).

## Key Architectural Invariants

1. **Native LRA Haptics (Broken `/kick` Solved Permanently):**
   - Eliminates Samsung's unprivileged shell block (`cmd: Can't find service: vibrator`).
   - Talks directly to the Samsung kernel LRA actuator (`/dev/vibrator`) via `VibratorManager`.
   - Dedicated `[KICK LRA]` button on the watch delivers an immediate 250ms tactile pulse.
   - Successful rig responses trigger a crisp 120ms tap; connection timeouts trigger a double buzz.

2. **Kiosk / Custom Home Launcher Mode:**
   - Manifest declares `<category android:name="android.intent.category.HOME" />`.
   - You can set Colin Terminal as your watch's default Home App (replacing Samsung One UI).
   - Tapping the top physical crown or waking the screen launches straight into the terminal.

3. **AMOLED True-Black Battery Invariant:**
   - Background is `#000000` (true black). AMOLED sub-pixels stay powered off.
   - High-contrast P4 phosphor green (`#33FF66`) with amber cursor (`#FFB000`).

4. **Closed-Loop Autonomic Telemetry:**
   - Integrates `Sensor.TYPE_HEART_RATE` directly into the terminal UI.
   - Pushes real-time biometrics (`{"hr":..., "rmssd":...}`) to `wrist_link.py` on DreddVictus.
   - Pre-fade corridor alarm (HR >= 95, RMSSD <= 35) triggers an automatic triple-buzz warning.

5. **Configurable Rig IP:**
   - Long-press the header (`HH:mm // BAT: XX%`) to change the Rig IP directly on the watch.

---

## 3-Step Sideload & Deployment

1. **Open in Android Studio:**
   - Extract `colin_kiosk_terminal.zip`.
   - Open the directory in Android Studio.

2. **Sideload to Galaxy Watch 6:**
   - Enable **Developer Options -> Wireless Debugging** on Colin.
   - Pair / Connect in Android Studio.
   - Hit **Run** to install.

3. **(Optional) Set as Default Home Launcher:**
   - On Colin: Go to **Settings -> Apps -> Default apps -> Home app -> Choose 'Colin Terminal'**.
   - Your watch is now a dedicated, standalone cyber-deck terminal.
