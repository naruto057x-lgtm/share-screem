#!/bin/bash

export DISPLAY=:99
export HOME=/tmp/discord-home
export XDG_CONFIG_HOME=/tmp/discord-home/.config
export XDG_DATA_HOME=/tmp/discord-home/.local/share
export XDG_CACHE_HOME=/tmp/discord-home/.cache
export XDG_RUNTIME_DIR=/tmp/runtime-discorduser
export MALLOC_ARENA_MAX=2

RUNTIME_CFG="/tmp/discord-home/.config/discord"
PERSIST_DIR="/home/discorduser/.config/discord/persist"

eval "$(dbus-launch --sh-syntax)"

pulseaudio -n --daemonize=yes --exit-idle-time=-1 --disallow-exit \
  -L "module-null-sink sink_name=virtual_sink sink_properties=device.description=VirtualAudio" \
  -L "module-native-protocol-unix auth-anonymous=1" || true
sleep 1
if ! pgrep -x pulseaudio >/dev/null 2>&1; then
  pulseaudio --daemonize=yes --exit-idle-time=-1 --disallow-exit || true
  sleep 1
  pactl load-module module-null-sink sink_name=virtual_sink sink_properties=device.description=VirtualAudio || true
fi
pactl set-default-sink virtual_sink || true

openbox &
sleep 1

(
  while true; do
    xterm -T "StreamTarget" -fa "DejaVu Sans Mono" -fs 10 -geometry 22x9+0+0 -bg black -fg white -e "python3 /app/animate.py" || true
    sleep 2
  done
) &

(
  while true; do
    sleep 30
    for f in "settings.json" "Local State" "Preferences"; do
      if [ -s "${RUNTIME_CFG}/${f}" ]; then
        cp -f "${RUNTIME_CFG}/${f}" "${PERSIST_DIR}/${f}" 2>/dev/null || true
      fi
    done
  done
) &

MAX_HEAP_MB="${DISCORD_MAX_HEAP_MB:-256}"

(
  while true; do
    rm -f \
      "${RUNTIME_CFG}/SingletonLock" \
      "${RUNTIME_CFG}/SingletonSocket" \
      "${RUNTIME_CFG}/SingletonCookie"

    rm -rf \
      "${RUNTIME_CFG}/Cache/"* \
      "${RUNTIME_CFG}/Code Cache/"* \
      "${RUNTIME_CFG}/GPUCache/"* \
      "${RUNTIME_CFG}/DawnGraphiteCache/"* \
      "${RUNTIME_CFG}/DawnWebGPUCache/"* \
      "${RUNTIME_CFG}/Service Worker/CacheStorage/"* \
      "${RUNTIME_CFG}/Crashpad/"* \
      "${RUNTIME_CFG}/logs/"* 2>/dev/null || true

    EXTRA_ARGS=()
    if [ "${DISABLE_ALL_IMG:-0}" = "1" ]; then
      EXTRA_ARGS+=("--blink-settings=imagesEnabled=false")
    fi

    discord \
      --no-sandbox \
      --disable-gpu \
      --disable-dev-shm-usage \
      --enable-low-end-device-mode \
      --enable-low-res-tiling \
      --renderer-process-limit=1 \
      --aggressive-cache-discard \
      --disk-cache-size=1048576 \
      --disable-background-networking \
      --disable-smooth-scrolling \
      --disable-features=HardwareMediaKeyHandling,MediaSessionService,SpareRendererForSitePerProcess \
      --host-resolver-rules="MAP cdn.discordapp.com ~NOTFOUND, MAP media.discordapp.net ~NOTFOUND, MAP images-ext-1.discordapp.net ~NOTFOUND, MAP images-ext-2.discordapp.net ~NOTFOUND, MAP *.tenor.com ~NOTFOUND, MAP *.giphy.com ~NOTFOUND" \
      --js-flags="--max-old-space-size=${MAX_HEAP_MB}" \
      "${EXTRA_ARGS[@]}" || true
    sleep 3
  done
) &

wait
