#!/bin/bash
#
# Pulls the latest version and reinstalls it. Run it from the cloned
# repository (not from /opt/led-wayland), with or without sudo.

set -euo pipefail

repo_dir=$(dirname "$(readlink -f "$0")")

if [[ ! -d $repo_dir/.git ]]
then
    echo "Error: update.sh must be run from the cloned repository" >&2
    exit 1
fi

# Pull as the repository owner: git as root trips the "dubious ownership"
# check and leaves root-owned files in .git.
if [[ $EUID -eq 0 && -n ${SUDO_USER:-} ]]
then
    sudo -u "$SUDO_USER" git -C "$repo_dir" pull --ff-only
else
    git -C "$repo_dir" pull --ff-only
fi

if [[ $EUID -eq 0 ]]
then
    exec "$repo_dir/install.sh"
fi
exec sudo "$repo_dir/install.sh"
