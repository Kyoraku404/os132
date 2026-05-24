#!/bin/bash
# ME.10 system optimizations
set -euo pipefail

echo "Applying ME.10 system optimizations..."

# Swappiness — gaming friendly
cat > /etc/sysctl.d/99-me10-performance.conf <<EOF
vm.swappiness=10
vm.vfs_cache_pressure=50
net.core.default_qodev_max_backlog=5000
net.ipv4.tcp_congestion_control=bbr
EOF
sysctl --system 2>/dev/null || true

# zram
if command -v zramctl &>/dev/null; then
  systemctl enable zramswap 2>/dev/null || true
fi

# SSD trim
systemctl enable fstrim.timer 2>/dev/null || true

# Preload
systemctl enable preload 2>/dev/null || true

# Disable telemetry-like services (none by default on Ubuntu minimal)
# Reduce unnecessary services for live ISO
for svc in whoopsie apport; do
  systemctl disable "$svc" 2>/dev/null || true
  systemctl mask "$svc" 2>/dev/null || true
done

# Pipewire low latency
mkdir -p /etc/pipewire/pipewire.conf.d
cat > /etc/pipewire/pipewire.conf.d/99-me10-lowlatency.conf <<'EOF'
context.properties = {
    default.clock.rate = 48000
    default.clock.quantum = 256
}
EOF

# GameMode
systemctl enable gamemoded 2>/dev/null || true

# Flatpak Flathub
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true

# Privacy — no telemetry
mkdir -p /etc/me10
cat > /etc/me10/privacy.conf <<EOF
TELEMETRY=disabled
LOCATION=ask
CAMERA=ask
MICROPHONE=ask
EOF

echo "ME.10 optimizations applied."
