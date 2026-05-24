#!/bin/bash
# First-boot service for installed systems (not live)
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

cat > /usr/local/bin/me10-first-boot <<'SCRIPT'
#!/bin/bash
FLAG="/var/lib/me10/first-boot-done"
[[ -f "$FLAG" ]] && exit 0
mkdir -p /var/lib/me10
# Create user folders
xdg-user-dirs-update 2>/dev/null || true
mkdir -p ~/Games ~/Clips ~/Screenshots ~/Projects 2>/dev/null || true
# Apply theme
/usr/local/bin/me-theme apply dark 2>/dev/null || true
touch "$FLAG"
SCRIPT
chmod +x /usr/local/bin/me10-first-boot

cat > /etc/systemd/system/me10-first-boot.service <<'EOF'
[Unit]
Description=ME.10 First Boot Setup
After=multi-user.target
ConditionPathExists=!/var/lib/me10/first-boot-done

[Service]
Type=oneshot
ExecStart=/usr/local/bin/me10-first-boot
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

systemctl enable me10-first-boot.service 2>/dev/null || true
echo "ME.10 first-boot service installed."
