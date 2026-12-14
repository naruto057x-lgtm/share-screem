#!/bin/bash
set -e

BLOCKED_HOSTS=(
  "cdn.discordapp.com"
  "media.discordapp.net"
  "images-ext-1.discordapp.net"
  "images-ext-2.discordapp.net"
  "media.tenor.com"
  "c.tenor.com"
  "tenor.com"
  "media.giphy.com"
  "i.giphy.com"
)

for host in "${BLOCKED_HOSTS[@]}"; do
  if ! grep -q " $host" /etc/hosts; then
    echo "127.0.0.1 $host" >> /etc/hosts
  fi
done

mkdir -p \
  /home/discorduser/.config/discord \
  /home/discorduser/.local/share \
  /home/discorduser/.cache \
  /tmp/runtime-discorduser
chmod 700 /tmp/runtime-discorduser

SETTINGS_FILE="/home/discorduser/.config/discord/settings.json"
python3 - "$SETTINGS_FILE" <<'PYEOF'
import json
import os
import sys

path = sys.argv[1]
data = {}
if os.path.exists(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception:
        data = {}

data["IS_MAXIMIZED"] = False
data["IS_MINIMIZED"] = False
data["SKIP_HOST_UPDATE"] = True
data["enableHardwareAcceleration"] = False
data["OPEN_ON_STARTUP"] = False
data["WINDOW_BOUNDS"] = {
    "x": 240,
    "y": 0,
    "width": 1020,
    "height": 700,
}

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
PYEOF

chown -R discorduser:discorduser /home/discorduser /tmp/runtime-discorduser

if [ -n "$VNC_PASSWORD" ]; then
  VNC_PW="$VNC_PASSWORD"
else
  VNC_PW=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 8)
  echo "========================================================"
  echo "[noVNC] VNC_PASSWORD not set! Temporary password: ${VNC_PW}"
  echo "========================================================"
fi

x11vnc -storepasswd "$VNC_PW" /tmp/vncpass
chmod 600 /tmp/vncpass

rm -f /tmp/.X99-lock /tmp/.X11-unix/X99
Xvfb :99 -screen 0 1280x720x16 -ac -nolisten tcp &

for i in $(seq 1 20); do
  if [ -S /tmp/.X11-unix/X99 ]; then
    break
  fi
  sleep 0.5
done

x11vnc -display :99 -localhost -forever -shared -rfbport 5900 -rfbauth /tmp/vncpass -noxdamage &
sleep 1

su -s /bin/bash discorduser -c "DISABLE_ALL_IMG='${DISABLE_ALL_IMG:-0}' DISCORD_MAX_HEAP_MB='${DISCORD_MAX_HEAP_MB:-256}' /app/run-session.sh" &

NOVNC_PORT="${PORT:-6080}"
echo "[noVNC] Ready on port ${NOVNC_PORT}"
exec websockify --web /usr/share/novnc "0.0.0.0:${NOVNC_PORT}" 127.0.0.1:5900
