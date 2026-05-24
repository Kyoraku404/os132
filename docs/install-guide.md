# ME.10 Pro — Install Guide

## Live session

1. Boot from USB/DVD/ISO
2. Select **Start ME.10 Pro (Live)**
3. Login: `meuser` / `me10` (live session only)

Try ME.10 without installing. Your changes are lost on reboot unless using persistent USB (advanced).

## Install to disk

1. Boot ISO → **Install ME.10 Pro**
2. Or open **Install ME.10 Pro** from the desktop in live mode

### Calamares steps

| Step | Action |
|------|--------|
| Welcome | Read notice, click Next |
| Locale | Choose language and timezone |
| Keyboard | Select layout |
| Partition | **Erase disk** or manual — **confirm carefully** |
| Users | Create username, password, hostname (default `me10-pc`) |
| Finish | Reboot when complete |

### Partitioning recommendations

| Scenario | Layout |
|----------|--------|
| Single OS | EFI 512 MB + ext4 `/` remainder |
| Dual boot | Keep existing EFI, add ext4 `/` — do not format Windows partitions |
| Swap | Optional swap file or partition; zram enabled by default |

### Dual boot warning

Installing ME.10 alongside Windows requires:

- Backup important data first
- Use **manual partitioning**
- Do **not** format the Windows EFI or NTFS partitions
- GRUB should detect Windows (`os-prober`)

## Post-install

### Updates

```bash
me-update check
me-update install
```

Or open **ME Update Center**.

### NVIDIA drivers

```bash
sudo ubuntu-drivers devices
sudo ubuntu-drivers autoinstall
sudo reboot
```

### Wi-Fi firmware

Most firmware is preinstalled via `firmware-linux-nonfree`. If Wi-Fi fails, connect via Ethernet and run:

```bash
sudo apt install linux-firmware
sudo reboot
```

### Default folders

Created on first boot: `Documents`, `Downloads`, `Games`, `Clips`, `Screenshots`, `Projects`.

## Keyboard shortcuts

| Shortcut | Action |
|----------|--------|
| Super | ME Launcher |
| Super+S | Search |
| Super+E | ME Files |
| Super+I | ME Settings |
| Super+Enter | ME Terminal |
| Super+G | Gaming Center |
| Super+A | ME AI |
| Super+L | Lock |
| Super+Shift+S | Screenshot |
