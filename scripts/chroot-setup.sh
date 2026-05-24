#!/bin/bash
# ME.10 chroot master setup — runs inside build chroot
set -euo pipefail

ME10_SRC="${ME10_SRC:-/opt/me10-src}"
export DEBIAN_FRONTEND=noninteractive

echo "=== ME.10 Pro Chroot Setup ==="

# Install local deb packages if any
if ls "${ME10_SRC}/iso/debs/"*.deb 2>/dev/null; then
  dpkg -i "${ME10_SRC}/iso/debs/"*.deb || apt-get -f install -y -qq
fi

# Run ME.10 install scripts in order
for script in install-branding install-themes install-apps optimize-system setup-gaming setup-security configure-kde configure-boot configure-calamares configure-shell first-boot; do
  s="${ME10_SRC}/scripts/${script}.sh"
  if [[ -f "$s" ]]; then
    echo ">>> Running ${script}.sh"
    bash "$s" || echo "Warning: ${script}.sh returned non-zero"
  fi
done

# Default live user
if ! id meuser &>/dev/null; then
  useradd -m -s /bin/zsh -G sudo,audio,video,plugdev,netdev,bluetooth meuser
  echo "meuser:me10" | chpasswd
  echo "meuser ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/meuser
  chmod 440 /etc/sudoers.d/meuser
fi

# Auto-login for live session (SDDM)
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/me10-live.conf <<EOF
[Autologin]
User=meuser
Session=plasma

[Theme]
Current=me10
EOF

# Casper live config
cat > /etc/casper.conf <<EOF
export USERNAME="meuser"
export USERFULLNAME="ME User"
export HOST="me10-pc"
export BUILD_SYSTEM="ME.10 Pro"
EOF

# OS release
cat > /etc/os-release <<EOF
NAME="ME.10 Pro"
VERSION="1.0"
VERSION_ID="1.0"
PRETTY_NAME="ME.10 Pro 1.0 (2026.05)"
ID=me10
ID_LIKE=ubuntu debian
HOME_URL="https://me10.os"
SUPPORT_URL="https://me10.os/support"
BUG_REPORT_URL="https://me10.os/bugs"
LOGO=me10
BUILD_ID="2026.05"
VARIANT="Pro"
VARIANT_ID=pro
EOF

ln -sf /etc/os-release /usr/lib/os-release 2>/dev/null || true

# LSB
mkdir -p /etc/lsb-release.d 2>/dev/null || true
cat > /etc/lsb-release <<EOF
DISTRIB_ID=ME10
DISTRIB_RELEASE=1.0
DISTRIB_CODENAME=me10pro
DISTRIB_DESCRIPTION="ME.10 Pro 1.0"
EOF

update-initramfs -u -k all 2>/dev/null || true
update-grub 2>/dev/null || true

echo "=== ME.10 Chroot Setup Complete ==="
