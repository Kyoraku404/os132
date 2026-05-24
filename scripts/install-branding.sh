#!/bin/bash
# Install ME.10 branding assets system-wide
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Installing ME.10 branding..."

# Directories
mkdir -p /usr/share/me10/{wallpapers,icons,sounds,fonts,logos,themes}
mkdir -p /usr/share/plymouth/themes/me10
mkdir -p /usr/share/sddm/themes/me10
mkdir -p /boot/grub/themes/me10
mkdir -p /opt/me10/apps
mkdir -p /etc/skel

# Copy assets
bash "${ME10_SRC}/scripts/prepare-assets.sh" 2>/dev/null || true
rsync -a "${ME10_SRC}/branding/wallpapers/" /usr/share/me10/wallpapers/ 2>/dev/null || true
rsync -a "${ME10_SRC}/branding/icons/" /usr/share/me10/icons/ 2>/dev/null || true
rsync -a "${ME10_SRC}/branding/sounds/" /usr/share/me10/sounds/ 2>/dev/null || true
rsync -a "${ME10_SRC}/branding/fonts/" /usr/share/me10/fonts/ 2>/dev/null || true
rsync -a "${ME10_SRC}/branding/logos/" /usr/share/me10/logos/ 2>/dev/null || true
rsync -a "${ME10_SRC}/themes/grub/" /boot/grub/themes/me10/ 2>/dev/null || true
rsync -a "${ME10_SRC}/themes/plymouth/" /usr/share/plymouth/themes/me10/ 2>/dev/null || true
rsync -a "${ME10_SRC}/themes/sddm/" /usr/share/sddm/themes/me10/ 2>/dev/null || true

# Rasterize SVG wallpapers if ImageMagick available
if command -v convert &>/dev/null; then
  for svg in /usr/share/me10/wallpapers/*.svg; do
    [[ -f "$svg" ]] || continue
    png="${svg%.svg}.png"
    [[ -f "$png" ]] || convert -background none -resize 3840x2160 "$svg" "$png" 2>/dev/null || true
  done
fi

# Plymouth
if [[ -f /usr/share/plymouth/themes/me10/me10.plymouth ]]; then
  update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
    /usr/share/plymouth/themes/me10/me10.plymouth 200 2>/dev/null || true
  plymouth-set-default-theme -R me10 2>/dev/null || true
fi

# Fonts
if [[ -d /usr/share/me10/fonts ]]; then
  mkdir -p /usr/local/share/fonts/me10
  cp -r /usr/share/me10/fonts/* /usr/local/share/fonts/me10/ 2>/dev/null || true
  fc-cache -f 2>/dev/null || true
fi

# Icon theme
mkdir -p /usr/share/icons/ME-Icons
rsync -a "${ME10_SRC}/branding/icons/ME-Icons/" /usr/share/icons/ME-Icons/ 2>/dev/null || true
bash "${ME10_SRC}/scripts/generate-icon-theme.sh" /usr/share/icons/ME-Icons 2>/dev/null || true

# Cursor
mkdir -p /usr/share/icons/ME-Cursor
rsync -a "${ME10_SRC}/branding/cursors/ME-Cursor/" /usr/share/icons/ME-Cursor/ 2>/dev/null || true

# Fastfetch / neofetch config
mkdir -p /etc/skel/.config
cp "${ME10_SRC}/configs/shell/fastfetch.jsonc" /etc/skel/.config/fastfetch.jsonc 2>/dev/null || true

# Welcome document
mkdir -p /etc/skel/Documents
cp "${ME10_SRC}/branding/Welcome-to-ME.10.txt" /etc/skel/Documents/ 2>/dev/null || true

# Desktop shortcuts template
mkdir -p /etc/skel/Desktop
for app in "ME Files" "ME Store" "ME Settings" "ME Terminal" "ME AI" "Gaming Center" "Trash"; do
  touch "/etc/skel/Desktop/${app}" 2>/dev/null || true
done

# Browser homepage
mkdir -p /etc/skel/.mozilla/firefox/default-esr/chrome 2>/dev/null || true
cp "${ME10_SRC}/branding/browser/homepage.html" /usr/share/me10/homepage.html 2>/dev/null || true

# hostname
echo "me10-pc" > /etc/hostname

echo "ME.10 branding installed."
