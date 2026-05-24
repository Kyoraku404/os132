#!/bin/bash
# Configure KDE Plasma for ME.10 desktop experience
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Configuring ME Plasma desktop..."

SKEL="/etc/skel"
mkdir -p "${SKEL}/.config" "${SKEL}/.local/share/plasma"

# Copy default KDE configs to skel
rsync -a "${ME10_SRC}/configs/kde/" "${SKEL}/.config/" 2>/dev/null || true
rsync -a "${ME10_SRC}/configs/kde/plasma/" "${SKEL}/.local/share/plasma/" 2>/dev/null || true

# Default session
mkdir -p /etc/xdg
cat > /etc/xdg/plasma-workspace-appletsrc <<'EOF'
[ActionPlugins][0]
RightButton;NoModifier=org.kde.contextmenu

[Containments][1]
activityId=
formfactor=0
immutability=1
lastScreen=0
location=0
plugin=org.kde.plasma.folder
wallpaperplugin=org.kde.image

[ScreenMapping]
itemsOnDisabledScreens=
EOF

# SDDM theme
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/me10-theme.conf <<EOF
[Theme]
Current=me10
FacesDir=/usr/share/sddm/faces
ThemeDir=/usr/share/sddm/themes

[General]
Numlock=on
EOF

# Rename apps in locale (user-visible names via .desktop files handled separately)
# Latte dock / panel — use plasma defaults with ME layout
if [[ -f "${ME10_SRC}/configs/kde/plasmarc" ]]; then
  cp "${ME10_SRC}/configs/kde/plasmarc" /etc/xdg/plasmarc
fi

# Global shortcuts
mkdir -p "${SKEL}/.config"
cp "${ME10_SRC}/configs/kde/kglobalshortcutsrc" "${SKEL}/.config/" 2>/dev/null || true

# Dolphin branding
mkdir -p /etc/xdg/dolphinrc 2>/dev/null || true
cat > "${SKEL}/.config/dolphinrc" <<'EOF'
[General]
BrowseThroughArchives=true
EditableUrl=true
GlobalViewPropsMode=always
ShowFullPath=true
Version=202
ViewPropsTimestamp=default

[PlacesPanel]
IconSize=22
PlacesIcons=me10-places

[KFileDialog Settings]
Places Icons Auto-resize=false
Show Hidden Files=false
EOF

# Konsole — ME Terminal profile
mkdir -p "${SKEL}/.local/share/konsole"
cp "${ME10_SRC}/themes/konsole/ME-Terminal.profile" "${SKEL}/.local/share/konsole/" 2>/dev/null || true

# Discover → ME Store branding via desktop file only

# Enable Wayland session default on supported hardware
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/me10-wayland.conf <<'EOF'
[General]
DisplayServer=wayland
GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell

[Wayland]
EnableHiDPI=true
EOF

echo "ME Plasma configured."
