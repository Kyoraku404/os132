# ME.10 Pro

**ME.10 Pro** is a real, bootable Linux distribution built on **Ubuntu 24.04 LTS (Noble)** with **KDE Plasma 6**, fully rebranded as **ME Plasma** with a premium desktop experience.

| Property | Value |
|----------|-------|
| **Edition** | ME.10 Pro |
| **Version** | 1.0 |
| **Build** | 2026.05 |
| **Creator** | Mohamed Elbouihi |
| **ISO** | `dist/ME.10-Pro-FINAL.iso` |
| **Base** | Ubuntu 24.04 LTS minimal + KDE Plasma |
| **Desktop** | ME Plasma (KDE Plasma customized) |

## Features

- Custom boot: GRUB theme, Plymouth splash ("Starting ME.10")
- SDDM login: glass card, ME.10 branding
- ME Launcher-style panel (centered taskbar, system tray, clock)
- **ME Settings**, **ME Gaming Center**, **ME AI**, **ME Security**, **ME Update Center**, **ME Performance**
- Gaming ready: GameMode, MangoHud (Steam/Lutris available post-install)
- Lightweight media: VLC, MPV, FFmpeg
- 7 complete visual themes + 8 wallpapers (4K SVG, rasterized at build)
- ME Icons, ME Cursor, ME Sounds, ME Terminal (Konsole)
- Calamares installer: "Install ME.10 Pro"
- Live boot + install from ISO
- CLI: `mefetch`, `me-theme`, `me-update`, `me-gaming`, `me-help`

## Build the ISO (Ubuntu host required)

Building must run on **Ubuntu 24.04 amd64** (or compatible) with root access. Windows cannot build the ISO directly — use WSL2, a VM, or native Linux.

### Step 1 — Install host dependencies

```bash
sudo apt update
sudo apt install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin \
  grub-common mtools rsync wget qemu-utils python3 imagemagick inkscape git
```

### Step 2 — Build

```bash
cd os132
chmod +x build.sh clean.sh scripts/*.sh scripts/bin/*
sudo ./build.sh
```

Output: **`dist/ME.10-Pro-FINAL.iso`**

### Step 3 — Validate

```bash
# Syntax check all scripts
bash -n build.sh clean.sh scripts/*.sh

# Verify output files
ls -lh dist/ME.10-Pro-FINAL.iso
ls -lh build/iso-staging/casper/filesystem.squashfs
ls -lh build/iso-staging/casper/vmlinuz
ls -lh build/iso-staging/casper/initrd
cat build/iso-staging/boot/grub/grub.cfg
```

### Clean & rebuild

```bash
sudo ./clean.sh
sudo ./build.sh
```

### Rebuild ISO only (skip chroot)

If the chroot is already built and you only need to regenerate the ISO:

```bash
sudo ./scripts/finalize-iso.sh
```

## Test in VirtualBox

1. Create VM: Type **Linux**, Version **Ubuntu (64-bit)**
2. RAM: **4096 MB** minimum (8192 MB recommended)
3. Disk: **40 GB** virtual disk
4. Display: **128 MB** VRAM, enable **3D acceleration** if guest additions installed
5. Mount `ME.10-Pro-FINAL.iso` as optical drive, boot
6. Choose **Start ME.10 Pro (Live)** or **Install ME.10 Pro**

Default live user: `meuser` / password: `me10`

## GRUB boot menu entries

| Entry | Purpose |
|-------|---------|
| Start ME.10 Pro (Live) | Normal live boot with splash |
| ME.10 Pro Live (nomodeset) | For GPU issues |
| ME.10 Pro (Safe Graphics) | Minimal graphics mode |
| ME.10 Pro (Text Mode / Recovery) | Boot to text console |
| Install ME.10 Pro | Direct to installer |

## Install on a PC

1. Boot ISO → **Install ME.10 Pro**
2. Follow Calamares: language, keyboard, partitioning (**confirm before writing disk**)
3. Create user account
4. Reboot, remove USB

See [docs/install-guide.md](docs/install-guide.md) for partitioning and dual-boot notes.

## Post-install optional apps

Heavy apps (Steam, Lutris, Blender, GIMP, LibreOffice, NVIDIA drivers, Docker, etc.) are NOT on the ISO to keep it stable. Install after disk install:

See [docs/post-install-apps.md](docs/post-install-apps.md) for full list with install commands.

## Customize

See [docs/customization.md](docs/customization.md) for themes, packages, and branding paths.

## Project structure

```
os132/
├── build.sh              # ISO builder (sudo)
├── clean.sh              # Clean build artifacts
├── packages/             # apt package lists (Noble verified)
├── branding/             # logos, wallpapers, icons, sounds
├── themes/               # Plasma, GRUB, Plymouth, SDDM, Konsole
├── configs/              # KDE, shell, gaming, security
├── apps/                 # PyQt6 ME applications
├── scripts/              # chroot install & optimization
│   ├── finalize-iso.sh   # Rebuild ISO only (recovery)
│   └── bin/              # CLI tools (mefetch, me-theme, etc.)
├── iso/                  # GRUB config, Calamares
└── docs/
    ├── build-guide.md
    ├── install-guide.md
    ├── customization.md
    ├── troubleshooting.md
    └── post-install-apps.md
```

## Known limitations

- ISO build requires **Linux** (not Windows-native)
- NVIDIA drivers must be installed post-install via `ubuntu-drivers autoinstall`
- Heroic Games Launcher / Steam / Lutris are best installed post-install
- ME AI runs in **offline placeholder** mode unless you configure an API key
- First build downloads ~2–4 GB of packages; allow 30–90 minutes

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md).

## License

ME.10 branding and custom assets © Mohamed Elbouihi. Underlying components use their respective open-source licenses (GPL, LGPL, MIT, etc.).
