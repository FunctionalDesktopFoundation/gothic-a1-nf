#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OUT_DIR="$SCRIPT_DIR/GothicA1NerdFont"
TMP_DIR="$(mktemp -d)"
IN_DIR="$TMP_DIR/in"
OUT_TMP="$TMP_DIR/out"

WEIGHTS=(
  "Thin:100"
  "ExtraLight:200"
  "Light:300"
  "Regular:400"
  "Medium:500"
  "SemiBold:600"
  "Bold:700"
  "ExtraBold:800"
  "Black:900"
)

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

mkdir -p "$IN_DIR" "$OUT_TMP" "$OUT_DIR"

echo "Downloading Gothic A1 from Google Fonts..."
for entry in "${WEIGHTS[@]}"; do
  name="${entry%%:*}"
  url="https://github.com/google/fonts/raw/main/ofl/gothica1/GothicA1-${name}.ttf"
  dest="$IN_DIR/GothicA1-${name}.ttf"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$dest"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$url" -O "$dest"
  else
    echo "ERROR: curl or wget is required" >&2
    exit 1
  fi
  echo "  - $name"
done

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker is required to run the Nerd Fonts patcher" >&2
  exit 1
fi

echo "Patching fonts with nerdfonts/patcher..."
docker run --rm \
  -v "$IN_DIR:/in:ro" \
  -v "$OUT_TMP:/out" \
  nerdfonts/patcher \
  --complete \
  --quiet \
  --no-progressbars

echo "Installing patched fonts to $OUT_DIR..."
cp "$OUT_TMP"/*.ttf "$OUT_DIR/"

echo "Done. Patched fonts are in: $OUT_DIR"
ls -la "$OUT_DIR"
