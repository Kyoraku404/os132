# ME.10 Pro — Customization Guide

## Themes

Built-in themes (via `me-theme` or ME Settings → Personalization):

- ME Dark (default)
- ME Light
- Cyber Purple
- Neon Blue
- Esports Black
- Morocco Fusion
- Glass Pro

```bash
me-theme list
me-theme apply "Cyber Purple"
```

Theme files: `themes/plasma/look-and-feel/org.me10.*`

## Wallpapers

Source SVGs: `branding/wallpapers/`

| Name | File |
|------|------|
| ME Dark Aurora (default) | ME-Dark-Aurora.svg |
| ME Cyber Purple | ME-Cyber-Purple.svg |
| ME Blue Glass | ME-Blue-Glass.svg |
| ME Esports Black | ME-Esports-Black.svg |
| ME Morocco Fusion | ME-Morocco-Fusion.svg |
| ME Minimal Black | ME-Minimal-Black.svg |
| ME Neon Grid | ME-Neon-Grid.svg |
| ME Creator Studio | ME-Creator-Studio.svg |

## Icons

Edit SVGs in `branding/icons/ME-Icons/scalable/apps/`, then:

```bash
sudo bash scripts/generate-icon-theme.sh
```

## Add packages to ISO

Edit `packages/*.txt`, rebuild ISO.

## Custom ME apps

Python + PyQt6 in `apps/`. Shared UI: `apps/me-common/me_ui.py`.

After editing:

```bash
sudo cp -r apps /opt/me10/apps   # on installed system
```

## Branding replacement checklist

- [ ] `branding/logos/`
- [ ] `themes/grub/`
- [ ] `themes/plymouth/`
- [ ] `themes/sddm/`
- [ ] `/etc/os-release` (via `scripts/chroot-setup.sh`)
- [ ] Calamares `iso/calamares/branding/me10/`

## Hostname

Default: `me10-pc` — change in Calamares or:

```bash
sudo hostnamectl set-hostname my-pc
```
