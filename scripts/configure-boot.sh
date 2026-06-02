#!/bin/bash
# GRUB and Plymouth boot branding
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Configuring ME.10 boot experience..."

# GRUB theme — only copy if source exists
GRUB_THEME_SRC="${ME10_SRC}/themes/grub"
if [[ -d "$GRUB_THEME_SRC" ]]; then
  mkdir -p /boot/grub/themes/me10
  rsync -a "${GRUB_THEME_SRC}/" /boot/grub/themes/me10/
fi

cat > /etc/default/grub <<'EOF'
GRUB_DEFAULT=0
GRUB_TIMEOUT=5
GRUB_TIMEOUT_STYLE=menu
GRUB_DISTRIBUTOR="ME.10 Pro"
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_CMDLINE_LINUX=""
GRUB_THEME="/boot/grub/themes/me10/theme.txt"
GRUB_GFXMODE=1920x1080
GRUB_GFXPAYLOAD_LINUX=keep
EOF

# Plymouth
if [[ -d /usr/share/plymouth/themes/me10 ]]; then
  update-alternatives --set default.plymouth /usr/share/plymouth/themes/me10/me10.plymouth 2>/dev/null || \
    plymouth-set-default-theme me10 2>/dev/null || true
fi

update-grub 2>/dev/null || true
update-initramfs -u 2>/dev/null || true

echo "ME.10 boot configured."
