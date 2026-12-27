#!/usr/bin/env bash
# Download the model weights from the GitHub release, unpack them into this folder, verify them.
#   ./download_weights.sh                 download, then unpack
#   ./download_weights.sh <local .tar>    unpack an archive you already have
set -euo pipefail
cd "$(dirname "$0")"
NAME=topaneu26-task2-aimhi-weights.tar
URL="https://github.com/hwm31/TopAneu-2026-Task2-Team-AIMHI-3rd/releases/download/v1.0/$NAME"
SHA=e6957a9a0333086c18723337eba4d500f34a4af16b9add31e8f5a19359f7d9f9
TAR="${1:-$NAME}"
[ $# -ge 1 ] || curl -fL --retry 3 -C - -o "$TAR" "$URL"
echo "$SHA  $TAR" | sha256sum -c -
tar -xf "$TAR"
md5sum -c weights.md5
echo "Weights ready. $TAR can be deleted."
