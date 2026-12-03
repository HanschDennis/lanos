#!/usr/bin/env bash
# Write a file into the lanos folder on the ESP of a LANOS stick (or image file), where
# the stick reads its own settings at boot. Nothing is mounted.
#
# Usage: scripts/write-to-esp.sh <device-or-image> <file> <name on the ESP>
set -euo pipefail

die() {
  echo "error: $*" >&2
  exit 1
}

[[ $# -eq 3 ]] || die "usage: $0 <device-or-image> <file> <name on the ESP>"
target=$1
file=$2
name=$3
repo=$(cd "$(dirname "$0")/.." && pwd)

[[ -e $target ]] || die "$target does not exist"

sudo=()
[[ -w $target ]] || sudo=(sudo)

# The ESP is the first partition. The image uses 512-byte sectors.
start=$("${sudo[@]}" partx -g -o START -n 1 "$target")
esp="$target@@$((start * 512))"

mtools=$(nix build --inputs-from "$repo" --no-link --print-out-paths 'nixpkgs#mtools^out')/bin
mtool() { "${sudo[@]}" env MTOOLS_SKIP_CHECK=1 "$mtools/$1" -i "$esp" "${@:2}"; }

mtool mdir ::/lanos > /dev/null 2>&1 || mtool mmd ::/lanos
mtool mcopy -o "$file" "::/lanos/$name"
