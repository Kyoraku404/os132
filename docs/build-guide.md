# ME.10 Pro — Build Guide

## Requirements

| Requirement | Minimum |
|-------------|---------|
| OS | Ubuntu 24.04 LTS amd64 (native, VM, or WSL2) |
| Disk space | 30 GB free |
| RAM | 8 GB recommended |
| CPU | 4 cores recommended |
| Network | Required for debootstrap and package download |

## Step 1 — Install host dependencies

```bash
sudo apt update
sudo apt install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin \
  grub-common mtools rsync wget qemu-utils python3 imagemagick inkscape git ca-certificates
```

### Verify dependencies

```bash
# These commands must all exist:
for cmd in debootstrap mksquashfs xorriso grub-mkrescue rsync wget qemu-img python3; do
  command -v "$cmd" >/dev/null && echo "✓ $cmd" || echo "✗ $cmd MISSING"
done
```

## Step 2 — Clone or copy ME10-OS

```bash
cd /path/to/os132
chmod +x build.sh clean.sh scripts/*.sh scripts/bin/*
```

## Step 3 — Build

```bash
sudo ./build.sh
```

The script will:

1. `debootstrap` Ubuntu Noble minimal into `build/chroot`
2. Install packages from `packages/*.txt` (errors shown, not hidden)
3. Run `scripts/chroot-setup.sh` (branding, KDE, apps, optimizations, initramfs)
4. Verify kernel, initrd, and casper are present
5. Create `filesystem.squashfs`
6. Assemble `dist/ME.10-Pro-FINAL.iso` via `grub-mkrescue`
7. Validate all output files

## Step 4 — Validate

```bash
# Syntax check
bash -n build.sh clean.sh scripts/*.sh

# Verify output
ls -lh dist/ME.10-Pro-FINAL.iso
file dist/ME.10-Pro-FINAL.iso

# Check ISO contents
ls -lh build/iso-staging/casper/filesystem.squashfs
ls -lh build/iso-staging/casper/vmlinuz
ls -lh build/iso-staging/casper/initrd
cat build/iso-staging/boot/grub/grub.cfg
```

## Step 5 — Test in VM

```bash
# QEMU quick test (if available)
qemu-system-x86_64 -m 4096 -enable-kvm -cdrom dist/ME.10-Pro-FINAL.iso -boot d
```

Or use VirtualBox/VMware — see main [README.md](../README.md).

## Rebuild from scratch

```bash
sudo ./clean.sh
sudo ./build.sh
```

## Rebuild ISO only (skip chroot rebuild)

If the chroot is already built and you only need to regenerate squashfs + ISO:

```bash
sudo ./scripts/finalize-iso.sh
```

This skips debootstrap and package installation — useful for:
- Recovering from ISO generation failures
- Regenerating after manual chroot changes
- Quick iteration on GRUB/boot config changes

## WSL2 notes

- Use WSL2 with Ubuntu 24.04
- Enable systemd if needed: add `[boot] systemd=true` to `/etc/wsl.conf`
- Ensure sufficient disk on the WSL virtual disk (expand VHD if needed)
- `sudo` inside WSL works for build
- ISO generation with grub-mkrescue works in WSL2

## Reduce ISO size

The package lists are already trimmed to essentials. Heavy apps (gaming, creator, dev tools) are documented in [docs/post-install-apps.md](post-install-apps.md) for post-install.

To further reduce, comment out packages in `packages/*.txt` before building.

## Output

| File | Description |
|------|-------------|
| `dist/ME.10-Pro-FINAL.iso` | Bootable hybrid BIOS+UEFI ISO |
| `build/chroot/` | Root filesystem (debug/inspect) |
| `build/iso-staging/` | ISO layout before final generation |

## Build troubleshooting

| Error | Fix |
|-------|-----|
| debootstrap fails | Check network, DNS, `ping archive.ubuntu.com` |
| Permission denied | Run with `sudo ./build.sh` |
| Missing command: mksquashfs | `sudo apt install squashfs-tools` |
| Missing command: grub-mkrescue | `sudo apt install grub-common grub-pc-bin` |
| Missing command: xorriso | `sudo apt install xorriso` |
| Out of disk space | Free 30+ GB, run `sudo ./clean.sh` |
| Package install failures | Check `packages/*.txt` for invalid names |
| vmlinuz not found | Ensure `linux-generic` installed in chroot |
| initrd not found | Ensure `initramfs-tools` installed, `update-initramfs` ran |
| Overlay module missing | Ensure `casper` installed, `depmod` ran |
