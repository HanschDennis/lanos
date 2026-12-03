#!/usr/bin/env bash
# Point a LANOS stick (or image file) at a game library: the stick installs games from
# that URL and from nowhere else. The URL lands on the ESP, so it changes without
# reflashing when the group meets somewhere else; the stick uses it from its next
# boot.
#
# Usage: scripts/set-library.sh <device-or-image> <library URL>
#   e.g. scripts/set-library.sh /dev/sdX http://master.local:5000
set -euo pipefail

die() {
  echo "error: $*" >&2
  exit 1
}

[[ $# -eq 2 ]] || die "usage: $0 <device-or-image> <library URL>"
target=$1
url=$2
repo=$(cd "$(dirname "$0")/.." && pwd)

[[ $url =~ ^https?://[^[:space:]]+$ ]] || die "$url is not an http:// or https:// URL"

url_file=$(mktemp)
trap 'rm -f "$url_file"' EXIT
printf '%s\n' "$url" > "$url_file"

"$repo/scripts/write-to-esp.sh" "$target" "$url_file" library-url
echo "$target uses the game library at $url"
