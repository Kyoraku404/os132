#!/bin/bash
# Rasterize SVG assets for Plymouth, GRUB, wallpapers (run in chroot or host with ImageMagick)
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

if ! command -v convert &>/dev/null; then
  echo "ImageMagick not found, skipping rasterization"
  exit 0
fi

WALL="${ME10_SRC}/branding/wallpapers"
if [[ -d "$WALL" ]]; then
  for svg in "$WALL"/*.svg; do
    [[ -f "$svg" ]] || continue
    png="${svg%.svg}.png"
    convert -background none -resize 3840x2160^ -gravity center -extent 3840x2160 "$svg" "$png" 2>/dev/null || true
  done
fi

LOGO="${ME10_SRC}/branding/logos/me10-logo.svg"
PLY="${ME10_SRC}/themes/plymouth"
mkdir -p "$PLY"
convert -background none -resize 256x256 "$LOGO" "$PLY/logo.png" 2>/dev/null || true
convert -background none -resize 64x64 "$LOGO" "$PLY/spinner.png" 2>/dev/null || true

SDDM_BG="/usr/share/me10/wallpapers/ME-Dark-Aurora.png"
if [[ -f "$SDDM_BG" ]]; then
  cp "$SDDM_BG" "${ME10_SRC}/themes/sddm/background.png" 2>/dev/null || true
fi

CAL="${ME10_SRC}/iso/calamares/branding/me10"
mkdir -p "$CAL"
convert -background none -resize 128x128 "$LOGO" "$CAL/icon.png" 2>/dev/null || true
convert -background none -resize 512x512 "$LOGO" "$CAL/logo.png" 2>/dev/null || true
convert -background none -resize 800x500 "$LOGO" "$CAL/welcome.png" 2>/dev/null || true
convert -background none -resize 1200x200 "$LOGO" "$CAL/banner.png" 2>/dev/null || true

echo "ME.10 assets prepared."
