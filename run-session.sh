#!/bin/bash

export DISPLAY=:99
export HOME=/home/discorduser
export XDG_RUNTIME_DIR=/tmp/runtime-discorduser

eval "$(dbus-launch --sh-syntax)"

pulseaudio --daemonize=yes --exit-idle-time=-1 --disallow-exit || true
sleep 1
pactl load-module module-null-sink sink_name=virtual_sink sink_properties=device.description=VirtualAudio || true
pactl set-default-sink virtual_sink || true

openbox &
sleep 1

(
  while true; do
    xterm -T "StreamTarget" -geometry 26x11+0+0 -bg black -fg white -e "python3 /app/animate.py" || true
    sleep 2
  done
) &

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
      "/home/discorduser/.config/discord/Crashpad/"* 2>/dev/null || true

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
      --js-flags="--max-old-space-size=320" \
      "${EXTRA_ARGS[@]}" || true
    sleep 3
  done
) &

wait
