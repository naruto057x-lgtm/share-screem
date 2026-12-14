#!/bin/bash

export DISPLAY=:99
export HOME=/home/discorduser
export XDG_CONFIG_HOME=/home/discorduser/.config
export XDG_DATA_HOME=/home/discorduser/.local/share
export XDG_CACHE_HOME=/home/discorduser/.cache
export XDG_RUNTIME_DIR=/tmp/runtime-discorduser
export MALLOC_ARENA_MAX=2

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
    xterm -T "StreamTarget" -geometry 22x9+0+0 -bg black -fg white -e "python3 /app/animate.py" || true
    sleep 2
  done
) &

MAX_HEAP_MB="${DISCORD_MAX_HEAP_MB:-256}"

(
  while true; do
    rm -f \
      /home/discorduser/.config/discord/SingletonLock \
      /home/discorduser/.config/discord/SingletonSocket \
      /home/discorduser/.config/discord/SingletonCookie

    rm -rf \
      "/home/discorduser/.config/discord/Cache/"* \
      "/home/discorduser/.config/discord/Code Cache/"* \
      "/home/discorduser/.config/discord/GPUCache/"* \
      "/home/discorduser/.config/discord/DawnGraphiteCache/"* \
      "/home/discorduser/.config/discord/DawnWebGPUCache/"* \
      "/home/discorduser/.config/discord/Service Worker/CacheStorage/"* \
      "/home/discorduser/.config/discord/Crashpad/"* \
      "/home/discorduser/.config/discord/logs/"* 2>/dev/null || true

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
