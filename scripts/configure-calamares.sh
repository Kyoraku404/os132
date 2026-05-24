#!/bin/bash
# Calamares installer branding for ME.10
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Configuring Calamares installer..."

mkdir -p /etc/calamares /usr/share/calamares/branding/me10

rsync -a "${ME10_SRC}/iso/calamares/" /etc/calamares/ 2>/dev/null || true
rsync -a "${ME10_SRC}/iso/calamares/branding/me10/" /usr/share/calamares/branding/me10/ 2>/dev/null || true

# Main settings pointer
if [[ -f /etc/calamares/settings.conf ]]; then
  sed -i 's/branding:.*/branding: me10/' /etc/calamares/settings.conf 2>/dev/null || true
fi

# Desktop launcher for installer in live session
cat > /usr/share/applications/calamares-me10.desktop <<'EOF'
[Desktop Entry]
Name=Install ME.10 Pro
Comment=Install ME.10 Pro on your computer
Icon=me10-installer
Exec=pkexec calamares
Terminal=false
Type=Application
Categories=System;Settings;
StartupNotify=true
EOF

echo "Calamares configured."
