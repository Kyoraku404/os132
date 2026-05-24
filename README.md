# ME.10 Pro

**ME.10 Pro** is a real, bootable Linux distribution — not a web mockup. It is built on **Ubuntu 24.04 LTS (noble)** with **KDE Plasma 6**, fully rebranded as **ME Plasma** with a premium Windows-like (but original) desktop experience.

| Property | Value |
|----------|-------|
| **Edition** | ME.10 Pro |
| **Version** | 1.0 |
| **Build** | 2026.05 |
| **Creator** | Mohamed Elbouihi |
| **ISO** | `dist/ME.10-Pro-1.0.iso` |
| **Base** | Ubuntu 24.04 LTS minimal + KDE Plasma |
| **Desktop** | ME Plasma (KDE Plasma customized) |

## Features

- Custom boot: GRUB theme, Plymouth splash (“Starting ME.10”)
- SDDM login: glass card, ME.10 branding
- ME Launcher-style panel (centered taskbar, system tray, clock)
- **ME Settings**, **ME Gaming Center**, **ME AI**, **ME Security**, **ME Update Center**, **ME Performance**
- Gaming stack: Steam, Lutris, GameMode, MangoHud, ProtonUp-Qt
- Creator tools: OBS, Krita, Kdenlive, GIMP, VLC
- 7 complete visual themes + 8 wallpapers (4K SVG, rasterized at build)
- ME Icons, ME Cursor, ME Sounds, ME Terminal (Konsole)
- Calamares installer: “Install ME.10 Pro”
- Live boot + install from ISO
- CLI: `mefetch`, `me-theme`, `me-update`, `me-gaming`, `me-help`

## Screenshots

Place screenshots in `docs/screenshots/` after building and booting the ISO.

## Build the ISO (Linux host required)

Building must run on **Ubuntu/Debian amd64** with root access. Windows cannot build the ISO directly — use WSL2, a VM, or native Linux.

### Dependencies

```bash
sudo apt update
sudo apt install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin \
  mtools rsync wget qemu-utils python3 imagemagick inkscape git
```

### Build

```bash
cd ME10-OS
chmod +x build.sh clean.sh scripts/*.sh scripts/bin/*
sudo ./build.sh
```

Output: **`dist/ME.10-Pro-1.0.iso`** (typically 4–8 GB depending on package selection).

### Clean

```bash
sudo ./clean.sh
```

## Test in VirtualBox

1. Create VM: Type **Linux**, Version **Ubuntu (64-bit)**
2. RAM: **4096 MB** minimum (8192 MB recommended for gaming ISO)
3. Disk: **40 GB** virtual disk
4. Display: **128 MB** VRAM, enable **3D acceleration** if guest additions installed
5. Mount `ME.10-Pro-1.0.iso` as optical drive, boot
6. Choose **Start ME.10 Pro (Live)** or **Install ME.10 Pro**

Default live user: `meuser` / password: `me10`

## Install on a PC

1. Boot ISO → **Install ME.10 Pro**
2. Follow Calamares: language, keyboard, partitioning (**confirm before writing disk**)
3. Create user account
4. Reboot, remove USB

See [docs/install-guide.md](docs/install-guide.md) for partitioning and dual-boot notes.

## Customize

See [docs/customization.md](docs/customization.md) for themes, packages, and branding paths.

## Project structure

```
ME10-OS/
├── build.sh              # ISO builder (sudo)
├── clean.sh
├── packages/             # apt package lists
├── branding/             # logos, wallpapers, icons, sounds
├── themes/               # Plasma, GRUB, Plymouth, SDDM, Konsole
├── configs/              # KDE, shell, gaming, security
├── apps/                 # PyQt6 ME applications
├── scripts/              # chroot install & optimization
├── iso/                  # GRUB, Calamares
└── docs/
```

## Known limitations

- ISO build requires **Linux** (not Windows-native)
- NVIDIA drivers may need post-install `ubuntu-drivers` or manual install
- Heroic Games Launcher is best installed via Flatpak post-install
- ME AI runs in **offline placeholder** mode unless you configure an API key
- Some optional packages are commented in package lists to reduce ISO size
- First build downloads ~2–4 GB of packages; allow 30–90 minutes

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md).

## License

ME.10 branding and custom assets © Mohamed Elbouihi. Underlying components use their respective open-source licenses (GPL, LGPL, MIT, etc.).
