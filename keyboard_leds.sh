#!/bin/bash
#
# Keeps the keyboard scroll lock LED on. Many backlit keyboards wire their
# backlight to that LED, and Wayland compositors reset it whenever a lock key
# changes state, so the value has to be reapplied in a loop.
#
# Usage: keyboard_leds.sh [leds_folder] [delay_seconds]
# Send SIGUSR1 to toggle between on and off (switching.sh does this).

leds_folder=${1:-/sys/class/leds}
delay=${2:-0.2}
leds_folder=${leds_folder%/}

if [[ ! -d $leds_folder ]]
then
    echo "Error: '$leds_folder' is not a directory" >&2
    exit 1
fi

if [[ ! $delay =~ ^[0-9]*\.?[0-9]+$ ]]
then
    echo "Error: delay must be a number of seconds, got '$delay'" >&2
    exit 1
fi

# read -t on an idle pipe sleeps without forking a sleep process every pass.
exec {sleep_fd}<> <(:)

state=1
declare -A warned=()

toggle() {
    state=$((1 - state))
    if ((state))
    then
        echo "SIGUSR1 received, LEDs on"
    else
        echo "SIGUSR1 received, LEDs off"
    fi
    # Bash resumes an interrupted read, so wake it by feeding the pipe.
    echo >&"$sleep_fd"
}
trap toggle USR1

shopt -s nullglob

while :
do
    # The glob runs on every pass so hotplugged keyboards are picked up.
    for led in "$leds_folder"/*::scrolllock/brightness
    do
        # Skip the write when the LED already matches: each write turns into
        # an input event sent to the keyboard.
        if read -r current < "$led" 2>/dev/null &&
            (( state ? current > 0 : current == 0 ))
        then
            continue
        fi

        if echo "$state" 2>/dev/null > "$led"
        then
            unset 'warned[$led]'
        elif [[ -z ${warned[$led]} ]]
        then
            warned[$led]=1
            echo "Warning: cannot write to $led" >&2
        fi
    done

    read -rt "$delay" -u "$sleep_fd"
done
