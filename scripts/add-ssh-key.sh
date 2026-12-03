#!/usr/bin/env bash
# Put an SSH public key on a LANOS stick (or image file), so the stick accepts SSH
# logins as "player" with that key. The key lands on the ESP; the image itself never
# contains a key.
#
# Use one key for all sticks, kept on the PC that creates them. Create it once with:
#   ssh-keygen -t ed25519 -f ~/.ssh/lanos_ed25519 -C lanos-master
#
# Usage: scripts/add-ssh-key.sh <device-or-image> [public key file]
#   The key defaults to ~/.ssh/lanos_ed25519.pub.
set -euo pipefail

die() {
  echo "error: $*" >&2
  exit 1
}

[[ $# -eq 1 || $# -eq 2 ]] || die "usage: $0 <device-or-image> [public key file]"
target=$1
key=${2:-$HOME/.ssh/lanos_ed25519.pub}
repo=$(cd "$(dirname "$0")/.." && pwd)

[[ -f $key ]] || die "no public key at $key, create one with: ssh-keygen -t ed25519 -f ${key%.pub} -C lanos-master"
ssh-keygen -l -f "$key" > /dev/null || die "$key is not an SSH public key"

"$repo/scripts/write-to-esp.sh" "$target" "$key" authorized_keys
echo "Installed $(ssh-keygen -l -f "$key") on $target"
