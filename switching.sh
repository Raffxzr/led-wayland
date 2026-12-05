#!/bin/bash
#
# Toggles the keyboard LEDs by sending SIGUSR1 to the keyboard_leds service.

unit=keyboard_leds.service

if [[ $EUID -ne 0 ]]
then
    echo "Error: run with sudo (sudo $0)" >&2
    exit 1
fi

if ! systemctl is-active --quiet "$unit"
then
    echo "Error: $unit is not running (start it with: sudo systemctl start $unit)" >&2
    exit 1
fi

# Signal only the main bash process, not a child it may have running.
systemctl kill --kill-whom=main --signal=USR1 "$unit" 2>/dev/null ||
    systemctl kill --kill-who=main --signal=USR1 "$unit"
