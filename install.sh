#!/bin/bash
#
# Installs the keyboard LED service. Run it from the cloned repository:
#   sudo ./install.sh

set -euo pipefail

if [[ $EUID -ne 0 ]]
then
    echo "Error: run this script as root (sudo ./install.sh)" >&2
    exit 1
fi

src_dir=$(dirname "$(readlink -f "$0")")
install_dir=/opt/led-wayland
unit=keyboard_leds.service
sudoers_file=/etc/sudoers.d/leds_wayland

echo "Installing led-wayland to $install_dir"

systemctl stop "$unit" 2>/dev/null || true

# Leftovers from older releases, including the passwordless sudo-for-everything rule.
rm -f /usr/local/bin/keyboard_leds.sh \
      /usr/local/bin/keyboard_switch.sh \
      /etc/sudoers.d/led_wayland

# Start clean so files removed from the repository do not linger. The service
# runs these as root, so they must be root-owned and not writable by the user.
rm -rf "$install_dir"
install -d -o root -g root -m 0755 "$install_dir"
install -o root -g root -m 0755 \
    "$src_dir"/keyboard_leds.sh \
    "$src_dir"/switching.sh \
    "$src_dir"/uninstall.sh \
    "$install_dir"/
install -o root -g root -m 0644 "$src_dir/$unit" "/etc/systemd/system/$unit"

# Let the user who ran sudo toggle the LEDs without a password, for that one
# script only. Validate before installing: a broken sudoers file locks out sudo.
target_user=${SUDO_USER:-}
if [[ -n $target_user && $target_user != root ]]
then
    tmp_rule=$(mktemp)
    trap 'rm -f "$tmp_rule"' EXIT
    printf '%s ALL=(root) NOPASSWD: %s\n' "$target_user" "$install_dir/switching.sh" > "$tmp_rule"
    if command -v visudo > /dev/null
    then
        visudo -qcf "$tmp_rule"
    fi
    install -o root -g root -m 0440 "$tmp_rule" "$sudoers_file"
else
    echo "Skipping the sudoers rule: run install.sh with sudo from your own account to add it"
fi

systemctl daemon-reload
systemctl enable --now "$unit"

echo
echo "Done. The keyboard backlight should be on now."
echo "Toggle it with: sudo $install_dir/switching.sh"
