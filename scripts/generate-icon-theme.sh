#!/bin/bash
# Generate symlinks for ME Icons from scalable SVGs
set -euo pipefail
ICON_DIR="${1:-/usr/share/icons/ME-Icons}"
APPS=(me10-settings me10-files me10-terminal me10-store me10-browser me10-gaming me10-ai me10-security me10-updates me10-performance me10-installer)
for icon in "${APPS[@]}"; do
  src="${ICON_DIR}/scalable/apps/${icon}.svg"
  if [[ ! -f "$src" ]]; then
    cp "${ICON_DIR}/scalable/apps/me10-settings.svg" "$src" 2>/dev/null || true
  fi
done
# Map to freedesktop names
declare -A MAP=(
  [systemsettings]="me10-settings"
  [dolphin]="me10-files"
  [konsole]="me10-terminal"
  [discover]="me10-store"
  [firefox]="me10-browser"
  [steam]="me10-gaming"
)
for target in "${!MAP[@]}"; do
  src_icon="${MAP[$target]}"
  for size in 16 22 32 48 64 128 256; do
    mkdir -p "${ICON_DIR}/${size}x${size}/apps"
    ln -sf "../../scalable/apps/${src_icon}.svg" "${ICON_DIR}/${size}x${size}/apps/${target}.svg" 2>/dev/null || \
      cp "${ICON_DIR}/scalable/apps/${src_icon}.svg" "${ICON_DIR}/${size}x${size}/apps/${target}.svg" 2>/dev/null || true
  done
  ln -sf "${src_icon}.svg" "${ICON_DIR}/scalable/apps/${target}.svg" 2>/dev/null || true
done
gtk-update-icon-cache -f -t "${ICON_DIR}" 2>/dev/null || true
echo "ME Icons theme generated."
