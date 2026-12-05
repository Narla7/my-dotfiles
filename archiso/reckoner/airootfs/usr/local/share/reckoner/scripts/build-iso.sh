#!/usr/bin/env bash
# build-iso.sh — refresh the Reckoner payload in the archiso profile and build.
# mkarchiso needs root; everything else runs as the calling user.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="$REPO/archiso/reckoner"
PAYLOAD="$PROFILE/airootfs/usr/local/share/reckoner"
WORK="${RECKONER_WORK:-/var/tmp/reckoner-work}"
OUT="$REPO/out"

[[ -f $PROFILE/profiledef.sh ]] || { echo "missing $PROFILE/profiledef.sh" >&2; exit 1; }

mkdir -p "$PAYLOAD" "$OUT"
rsync -a --delete \
    --exclude '.git' --exclude '.agents' --exclude '.opencode' \
    --exclude 'archiso' --exclude 'out' \
    --exclude '*.log' --exclude '*.bak*' --exclude '*.swp' --exclude '*~' \
    "$REPO/" "$PAYLOAD/"

sudo mkarchiso -v -w "$WORK" -o "$OUT" "$PROFILE"
