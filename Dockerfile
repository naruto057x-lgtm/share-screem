FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:99 \
    LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    dbus-x11 \
    fonts-dejavu-core \
    novnc \
    openbox \
    procps \
    pulseaudio \
    python3 \
    websockify \
    x11vnc \
    xterm \
    xvfb \
  && curl -fsSL -o /tmp/discord.deb "https://discord.com/api/download?platform=linux&format=deb" \
  && apt-get install -y --no-install-recommends /tmp/discord.deb \
  && rm -f /tmp/discord.deb \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/* \
  && ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html

RUN useradd -m -s /bin/bash discorduser

WORKDIR /app
COPY animate.py run-session.sh start.sh /app/
RUN chmod +x /app/start.sh /app/run-session.sh

EXPOSE 6080

CMD ["/app/start.sh"]
