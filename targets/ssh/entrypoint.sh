#!/bin/bash

set -e

: "${NPA_PASSWORD:?NPA_PASSWORD is required}"

printf 'npa_ssh:%s\n' "$NPA_PASSWORD" | chpasswd

ssh-keygen -A

exec /usr/sbin/sshd -D -e