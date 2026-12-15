FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        xfce4 \
        xfce4-terminal \
        xrdp \
        xorgxrdp \
        xserver-xorg-core \
        dbus-x11 \
        dbus \
        xauth \
        ssl-cert && \
    rm -rf /var/lib/apt/lists/*

RUN useradd \
    --create-home \
    --shell /bin/bash \
    npa_rdp

RUN adduser xrdp ssl-cert

RUN echo "startxfce4" \
    > /home/npa_rdp/.xsession && \
    chown npa_rdp:npa_rdp \
    /home/npa_rdp/.xsession

RUN printf '%s\n' \
    '#!/bin/sh' \
    'unset DBUS_SESSION_BUS_ADDRESS' \
    'unset XDG_RUNTIME_DIR' \
    'exec dbus-run-session -- startxfce4' \
    > /etc/xrdp/startwm.sh && \
    chmod +x /etc/xrdp/startwm.sh

COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

EXPOSE 3389

ENTRYPOINT ["/entrypoint.sh"]