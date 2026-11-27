#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bootstrap installer for mscproductions23/ipod-flasher
set -euo pipefail
die() { echo "bootstrap: error: $*" >&2; exit 1; }
info() { echo "bootstrap: $*"; }
if [[ $# -eq 1 && ($1 == --help || $1 == -h) ]]; then
  cat <<'EOF'
Usage: curl -fsSL https://raw.githubusercontent.com/mscproductions23/ipod-flasher/main/bootstrap.sh | bash
Downloads the newest ipod-flasher-<ver>.zip and builds the flatpak.
EOF
  exit 0
fi
for cmd in curl unzip flatpak; do
  command -v "$cmd" >/dev/null 2>&1 || die "$cmd is required: install $cmd"
done
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL https://api.github.com/repos/mscproductions23/ipod-flasher/contents -o "$tmp/listing.json" || die "could not list repository contents"
names=$(grep -o '"name": *"ipod-flasher-[^"]*\.zip"' "$tmp/listing.json" || true)
if [[ -z "$names" ]]; then
  die "no ipod-flasher-*.zip found in repository"
fi
zip=$(printf '%s\n' "$names" | sed -E 's/.*"(ipod-flasher-[^"]*\.zip)"/\1/' | sort -V | tail -n 1)
if [[ ! "$zip" =~ ^ipod-flasher-[0-9][0-9A-Za-z._+-]*\.zip$ ]]; then
  die "invalid zip filename: $zip"
fi
curl -fsSL "https://raw.githubusercontent.com/mscproductions23/ipod-flasher/main/$zip" -o "$tmp/$zip" || die "download failed"
mkdir "$tmp/src"
unzip -q "$tmp/$zip" -d "$tmp/src" || die "unzip failed"
cd "$tmp/src/ipod-flasher" || die "missing ipod-flasher directory"
bash ./build-flatpak.sh </dev/null
