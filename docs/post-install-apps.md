# ME.10 Pro — Post-Install Optional Apps

These applications are NOT included on the live ISO to keep it stable and small.
Install them after you've installed ME.10 to disk.

## Creator Apps

```bash
# Graphics
sudo apt install gimp inkscape krita darktable

# Video
sudo apt install kdenlive obs-studio handbrake

# Audio
sudo apt install audacity

# 3D / Publishing
sudo apt install blender scribus

# Office
sudo apt install libreoffice-writer libreoffice-calc libreoffice-impress
```

## Gaming

```bash
# Steam
sudo apt install steam-installer

# Lutris
sudo apt install lutris

# Wine (requires i386 architecture)
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine64 wine32 winetricks

# ProtonUp-Qt (via Flatpak)
flatpak install flathub net.davidotek.pupgui2

# Heroic Games Launcher (via Flatpak)
flatpak install flathub com.heroicgameslauncher.hgl

# Discord (via Flatpak)
flatpak install flathub com.discordapp.Discord
```

## NVIDIA Drivers

```bash
# Auto-detect and install
sudo ubuntu-drivers devices
sudo ubuntu-drivers autoinstall
sudo reboot

# Or install specific version
sudo apt install nvidia-driver-550
```

## Developer Tools

```bash
# Docker
sudo apt install docker.io docker-compose
sudo usermod -aG docker $USER

# Node.js (via NodeSource or nvm)
curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
sudo apt install nodejs

# Virtual machines
sudo apt install qemu-kvm virt-manager

# GitHub CLI
sudo apt install gh

# Starship prompt
curl -sS https://starship.rs/install.sh | sh
```

## Flatpak Apps

```bash
# Ensure Flathub is added
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# Popular apps
flatpak install flathub com.spotify.Client
flatpak install flathub com.visualstudio.code
flatpak install flathub org.telegram.desktop
flatpak install flathub com.slack.Slack
```

## Notes

- **NVIDIA drivers**: Always use `ubuntu-drivers` for best compatibility
- **Wine/i386**: Requires enabling 32-bit architecture first
- **Flatpak apps**: Run in sandboxes and don't require root
- **Steam**: The `steam-installer` package sets up the Steam repo automatically
