# ME.10 Pro — Build Guide

## Requirements

| Requirement | Minimum |
|-------------|---------|
| OS | Ubuntu 24.04 or Debian 12 (amd64) |
| Disk space | 30 GB free |
| RAM | 8 GB recommended |
| CPU | 4 cores recommended |
| Network | Required for debootstrap |

## Step 1 — Install dependencies

```bash
sudo apt update
sudo apt install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin \
  mtools rsync wget qemu-utils python3 imagemagick inkscape git ca-certificates
```

## Step 2 — Clone or copy ME10-OS

```bash
cd /path/to/ME10-OS
chmod +x build.sh clean.sh scripts/*.sh scripts/bin/*
```

## Step 3 — Build

```bash
sudo ./build.sh
```

The script will:

1. `debootstrap` Ubuntu noble minimal into `build/chroot`
2. Install packages from `packages/*.txt`
3. Run `scripts/chroot-setup.sh` (branding, KDE, apps, optimizations)
4. Create `filesystem.squashfs`
5. Assemble `dist/ME.10-Pro-1.0.iso`

## Step 4 — Verify ISO

```bash
ls -lh dist/ME.10-Pro-1.0.iso
file dist/ME.10-Pro-1.0.iso
```

## Rebuild from scratch

```bash
sudo ./clean.sh
sudo ./build.sh
```

To rebuild only chroot (skip debootstrap if stamp exists), delete `build/chroot` first.

## WSL2 notes

- Use WSL2 with Ubuntu 24.04
- Enable systemd if needed for some chroot services
- Ensure sufficient disk on the WSL virtual disk (expand VHD if needed)
- `sudo` inside WSL works for build

## Reduce ISO size

Edit `packages/gaming-packages.txt` and `packages/creator-packages.txt` — comment out heavy packages (blender, libreoffice, nvidia drivers) before building.

## Output

| File | Description |
|------|-------------|
| `dist/ME.10-Pro-1.0.iso` | Bootable hybrid ISO |
| `build/chroot/` | Root filesystem (debug) |
| `build/iso-staging/` | ISO layout |
