#!/bin/bash
# ME.10 security defaults
set -euo pipefail

echo "Configuring ME.10 security..."

# UFW — disabled by default, user enables via ME Security
ufw default deny incoming 2>/dev/null || true
ufw default allow outgoing 2>/dev/null || true
ufw --force disable 2>/dev/null || true

# AppArmor
systemctl enable apparmor 2>/dev/null || true

# ClamAV — don't auto-start scan daemon on boot (resource)
systemctl disable clamav-freshclam 2>/dev/null || true
systemctl disable clamav-daemon 2>/dev/null || true

# Secure permissions
chmod 700 /root 2>/dev/null || true

cat > /etc/me10/security.conf <<EOF
FIREWALL_DEFAULT=off
AUTO_UPDATES=notify
APPARMOR=enabled
EOF

echo "ME.10 security configured."
