#!/bin/bash
# ME.10 gaming setup
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Setting up ME.10 gaming stack..."

mkdir -p /etc/skel/Games /etc/skel/Clips /etc/skel/Screenshots

# GameMode config
mkdir -p /etc/gamemode
cat > /etc/gamemode/gamemode.ini <<'EOF'
[general]
reaper_freq=5
desiredgov=performance
softrealtime=on

[gpu]
apply_gpu_optimisations=accept-responsibility
gpu_device=0
amd_performance_level=high
nv_powermizer_mode=1
nv_core_clock_mhz_offset=0
nv_mem_clock_mhz_offset=0
EOF

# MangoHud defaults
mkdir -p /etc/skel/.config/MangoHud
cat > /etc/skel/.config/MangoHud/MangoHud.conf <<'EOF'
fps
gpu_temp
cpu_temp
ram
frametime
position=top-left
toggle_hud=Shift_R+F12
EOF

# Steam udev rules usually from package
# ProtonUp paths
mkdir -p /etc/skel/.config/heroic

# Gaming mode script
install -m 755 "${ME10_SRC}/configs/gaming/gaming-mode.sh" /usr/local/bin/me-gaming-mode 2>/dev/null || true

echo "ME.10 gaming setup complete."
