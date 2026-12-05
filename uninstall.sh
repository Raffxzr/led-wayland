#!/bin/bash
#
# Removes the keyboard LED service, its files and its sudoers rule.

set -euo pipefail

if [[ $EUID -ne 0 ]]
then
    echo "Error: run this script as root (sudo $0)" >&2
    exit 1
fi

unit=keyboard_leds.service

echo "Uninstalling led-wayland"

systemctl disable --now "$unit" 2>/dev/null || true

rm -rf /opt/led-wayland
rm -f "/etc/systemd/system/$unit" \
      /etc/sudoers.d/leds_wayland \
      /etc/sudoers.d/led_wayland \
      /usr/local/bin/keyboard_leds.sh \
      /usr/local/bin/keyboard_switch.sh

systemctl daemon-reload

echo "Done"
