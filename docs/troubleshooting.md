# ME.10 Pro — Troubleshooting

## Black screen after boot

1. Reboot and select **Start ME.10 Pro (Safe Graphics)** (`nomodeset`)
2. Install GPU drivers after boot (NVIDIA/AMD)
3. For NVIDIA: `sudo ubuntu-drivers autoinstall && sudo reboot`

## Wi-Fi not working

```bash
rfkill list
sudo rfkill unblock all
sudo apt update && sudo apt install linux-firmware firmware-realtek
sudo reboot
```

Check `lspci | grep -i network` for chipset name.

## NVIDIA issues

- Use **Safe Graphics** mode for live session first
- Install drivers only after disk install: `ubuntu-drivers autoinstall`
- For hybrid laptops, check `prime-select` / `nvidia-prime`

## Boot / GRUB errors

- UEFI: ensure EFI partition is FAT32, mounted at `/boot/efi`
- Reinstall GRUB from live ISO:

```bash
sudo mount /dev/sdXY /mnt
sudo grub-install --root-directory=/mnt /dev/sdX
sudo update-grub
```

## Installer error (Calamares)

- Ensure at least **20 GB** free disk space
- Close other disk tools; unmount target partitions
- Check `sudo calamares -d` log in live session

## ME apps won't start

```bash
python3 -c "import PyQt6"
sudo apt install python3-pyqt6
me-settings
```

## Gaming mode not working

```bash
systemctl status gamemoded
sudo apt install gamemode
me-gaming-mode status
```

## ISO build fails

| Error | Fix |
|-------|-----|
| debootstrap fails | Check network, DNS, archive.ubuntu.com |
| Permission denied | Run with `sudo ./build.sh` |
| xorriso missing | `sudo apt install xorriso` |
| Out of disk | Free 30+ GB, run `./clean.sh` |

## Plymouth / boot theme missing

Themes install from `/opt/me10-src/themes/`. Re-run inside chroot:

```bash
sudo plymouth-set-default-theme me10
sudo update-initramfs -u
```

## Default credentials (live only)

- User: `meuser`
- Password: `me10`

Change immediately after installing to your own account.
