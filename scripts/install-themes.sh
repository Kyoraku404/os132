#!/bin/bash
# Install ME.10 KDE/Plasma themes
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Installing ME.10 themes..."

# KDE color schemes, plasma themes, look-and-feel
mkdir -p /usr/share/color-schemes
mkdir -p /usr/share/plasma/look-and-feel
mkdir -p /usr/share/plasma/desktoptheme
mkdir -p /usr/share/plasma/layout-templates
mkdir -p /usr/share/aurorae/themes
mkdir -p /usr/share/Kvantum
mkdir -p /usr/share/sounds/ME-Sounds
mkdir -p /etc/skel/.local/share

if [[ -d "${ME10_SRC}/themes/plasma" ]]; then
  rsync -a "${ME10_SRC}/themes/plasma/" /usr/share/ 2>/dev/null || true
fi

# Clone ME Dark look-and-feel for variant theme names
LAF_BASE="/usr/share/plasma/look-and-feel/org.me10.dark"
for variant in light cyber neon esports morocco glass; do
  LAF_DST="/usr/share/plasma/look-and-feel/org.me10.${variant}"
  if [[ -d "$LAF_BASE" ]] && [[ ! -d "$LAF_DST" ]]; then
    cp -a "$LAF_BASE" "$LAF_DST"
    sed -i "s/ME Dark/ME ${variant^}/" "$LAF_DST/metadata.desktop" 2>/dev/null || true
  fi
done
cp "${ME10_SRC}/themes/plasma/color-schemes/ME-Dark.colors" /usr/share/color-schemes/ME-Light.colors 2>/dev/null || true
cp "${ME10_SRC}/themes/plasma/color-schemes/ME-Dark.colors" /usr/share/color-schemes/ME-Cyber.colors 2>/dev/null || true
rsync -a "${ME10_SRC}/themes/konsole/" /usr/share/konsole/ 2>/dev/null || true
rsync -a "${ME10_SRC}/themes/gtk/" /usr/share/themes/ 2>/dev/null || true
rsync -a "${ME10_SRC}/branding/sounds/" /usr/share/sounds/ME-Sounds/ 2>/dev/null || true

# Default look-and-feel symlink
if [[ -d /usr/share/plasma/look-and-feel/org.me10.dark ]]; then
  mkdir -p /etc/xdg
  cat > /etc/xdg/plasmarc <<'EOF'
[Theme]
name=org.me10.dark
EOF
fi

# Kvantum if present
if [[ -d /usr/share/Kvantum/ME-Dark ]]; then
  mkdir -p /etc/xdg/Kvantum
  printf '[General]\ntheme=ME-Dark\n' > /etc/xdg/Kvantum/kvantum.kvconfig 2>/dev/null || true
fi

echo "ME.10 themes installed."
