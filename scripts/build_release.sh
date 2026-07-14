#!/usr/bin/env bash
# build_release.sh — STLT-Rewired-Femboy.zip for GitHub Releases.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/releases}"
ASSET_NAME="${ASSET_NAME:-STLT-Rewired-Femboy.zip}"

cd "$REPO_ROOT"
python3 scripts/build_webkit_bundle.py

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

for name in backend public .millennium plugin.json; do
  cp -a "$REPO_ROOT/$name" "$staging/"
done
rm -rf "$staging/backend/data"

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR/$ASSET_NAME"
(
  cd "$staging"
  zip -qr "$OUT_DIR/$ASSET_NAME" .
)

ok_msg() { printf '\033[32m%s\033[0m\n' "$*"; }
ok_msg "Release artifact: $OUT_DIR/$ASSET_NAME ($(wc -c < "$OUT_DIR/$ASSET_NAME") bytes)"
