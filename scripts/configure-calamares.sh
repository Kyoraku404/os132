#!/bin/bash
# Calamares installer branding for ME.10
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Configuring Calamares installer..."

# Create all destination directories
mkdir -p /etc/calamares
mkdir -p /usr/share/calamares/branding/me10
mkdir -p /usr/share/applications

# Copy calamares config if source exists
if [[ -d "${ME10_SRC}/iso/calamares" ]]; then
  rsync -a "${ME10_SRC}/iso/calamares/" /etc/calamares/ 2>/dev/null || true
fi
if [[ -d "${ME10_SRC}/iso/calamares/branding/me10" ]]; then
  rsync -a "${ME10_SRC}/iso/calamares/branding/me10/" /usr/share/calamares/branding/me10/ 2>/dev/null || true
fi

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
