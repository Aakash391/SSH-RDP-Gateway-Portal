#!/bin/bash

set -e

: "${NPA_PASSWORD:?NPA_PASSWORD is required}"

printf 'npa_rdp:%s\n' "$NPA_PASSWORD" | chpasswd

mkdir -p /run/dbus
mkdir -p /run/xrdp

dbus-daemon --system --fork

/usr/sbin/xrdp-sesman

exec /usr/sbin/xrdp --nodaemon