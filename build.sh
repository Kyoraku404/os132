#!/usr/bin/env bash
# ME.10 Pro ISO Builder
# Base: Ubuntu 24.04 LTS (noble) amd64
# Output: dist/ME.10-Pro-1.0.iso
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

export ME10_VERSION="1.0"
export ME10_BUILD="2026.05"
export ME10_EDITION="ME.10 Pro"
export ME10_CODENAME="noble"
export ME10_ARCH="amd64"
export ME10_ISO_NAME="ME.10-Pro-1.0.iso"
export ME10_LABEL="ME10_Pro_1_0"

BUILD_DIR="${SCRIPT_DIR}/build"
CHROOT="${BUILD_DIR}/chroot"
ISO_STAGING="${BUILD_DIR}/iso-staging"
SQUASHFS="${ISO_STAGING}/casper/filesystem.squashfs"
DIST_DIR="${SCRIPT_DIR}/dist"
CACHE_DIR="${BUILD_DIR}/cache"

# Must run as root for debootstrap/chroot
if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "ME.10 ISO build requires root. Run: sudo ./build.sh"
  exit 1
fi

log() { echo -e "\033[1;36m[ME.10 BUILD]\033[0m $*"; }
die() { echo -e "\033[1;31m[ERROR]\033[0m $*" >&2; exit 1; }

check_deps() {
  local deps=(
    debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin
    mtools isolinux syslinux-common genisoimage rsync wget qemu-utils
    python3 imagemagick inkscape
  )
  for d in "${deps[@]}"; do
    command -v "$d" >/dev/null 2>&1 || die "Missing dependency: $d — install with apt"
  done
}

prepare_dirs() {
  log "Preparing build directories..."
  mkdir -p "$CHROOT" "$ISO_STAGING"/{casper,boot/grub,install,.disk} "$DIST_DIR" "$CACHE_DIR"
  mkdir -p "$ISO_STAGING/casper"
}

debootstrap_base() {
  if [[ -f "${CHROOT}/etc/me10-build-stamp" ]]; then
    log "Chroot exists, skipping debootstrap (delete build/chroot to rebuild fresh)"
    return
  fi
  log "Bootstrapping Ubuntu ${ME10_CODENAME} (${ME10_ARCH})..."
  debootstrap --arch="${ME10_ARCH}" --variant=minbase \
    --include=ca-certificates,apt-transport-https,gnupg \
    "${ME10_CODENAME}" "$CHROOT" "http://archive.ubuntu.com/ubuntu/"

  # Enable universe/multiverse
  cat > "${CHROOT}/etc/apt/sources.list" <<EOF
deb http://archive.ubuntu.com/ubuntu/ ${ME10_CODENAME} main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ ${ME10_CODENAME}-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ ${ME10_CODENAME}-security main restricted universe multiverse
EOF
}

mount_chroot() {
  mount --bind /dev "${CHROOT}/dev"
  mount --bind /dev/pts "${CHROOT}/dev/pts"
  mount -t proc proc "${CHROOT}/proc"
  mount -t sysfs sysfs "${CHROOT}/sys"
  mount -t tmpfs tmpfs "${CHROOT}/run"
  if [[ -d /sys/firmware/efi ]]; then
    mount --bind /sys/firmware/efi "${CHROOT}/sys/firmware/efi" 2>/dev/null || true
  fi
}

umount_chroot() {
  umount -lf "${CHROOT}/run" 2>/dev/null || true
  umount -lf "${CHROOT}/sys/firmware/efi" 2>/dev/null || true
  umount -lf "${CHROOT}/sys" 2>/dev/null || true
  umount -lf "${CHROOT}/proc" 2>/dev/null || true
  umount -lf "${CHROOT}/dev/pts" 2>/dev/null || true
  umount -lf "${CHROOT}/dev" 2>/dev/null || true
}

copy_project_to_chroot() {
  log "Copying ME.10 project files into chroot..."
  mkdir -p "${CHROOT}/opt/me10-src"
  rsync -a --exclude='build' --exclude='dist' --exclude='.git' \
    "${SCRIPT_DIR}/" "${CHROOT}/opt/me10-src/"
}

install_in_chroot() {
  log "Installing packages and configuring ME.10 inside chroot..."
  cat > "${CHROOT}/tmp/me10-chroot-install.sh" <<'CHROOT_EOF'
#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
export ME10_SRC=/opt/me10-src

# Locales
apt-get update -qq
apt-get install -y -qq locales keyboard-configuration
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen en_US.UTF-8
update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

hostnamectl set-hostname me10-pc 2>/dev/null || echo "me10-pc" > /etc/hostname
echo "127.0.0.1 me10-pc" >> /etc/hosts

# Install package lists (filter comments and empty lines)
install_list() {
  local file="$1"
  local pkgs
  pkgs=$(grep -v '^#' "$file" | grep -v '^[[:space:]]*$' | tr '\n' ' ')
  [[ -n "$pkgs" ]] && apt-get install -y -qq $pkgs || true
}

for list in base-packages desktop-packages gaming-packages creator-packages dev-packages; do
  echo "=== Installing ${list} ==="
  install_list "${ME10_SRC}/packages/${list}.txt" || true
done

# ME.10 branding & configuration
bash "${ME10_SRC}/scripts/chroot-setup.sh"

touch /etc/me10-build-stamp
CHROOT_EOF
  chmod +x "${CHROOT}/tmp/me10-chroot-install.sh"
  chroot "$CHROOT" /bin/bash /tmp/me10-chroot-install.sh
}

build_squashfs() {
  log "Creating squashfs (this may take 15-30 minutes)..."
  rm -f "$SQUASHFS"
  mksquashfs "$CHROOT" "$SQUASHFS" \
    -comp zstd -Xcompression-level 19 \
    -e boot -noappend
  du -h "$SQUASHFS"
}

prepare_iso_staging() {
  log "Preparing ISO staging..."
  cp "${CHROOT}/boot/vmlinuz-"* "${ISO_STAGING}/casper/vmlinuz" 2>/dev/null || \
    cp "${CHROOT}/boot/vmlinuz" "${ISO_STAGING}/casper/vmlinuz"
  cp "${CHROOT}/boot/initrd.img-"* "${ISO_STAGING}/casper/initrd" 2>/dev/null || \
    cp "${CHROOT}/boot/initrd.img" "${ISO_STAGING}/casper/initrd"

  du -sx --block-size=1 "$CHROOT" | cut -f1 > "${ISO_STAGING}/casper/filesystem.size"
  echo -n "$(md5sum "$SQUASHFS" | cut -d' ' -f1)" > "${ISO_STAGING}/casper/filesystem.md5"

  # GRUB config
  cp -r "${SCRIPT_DIR}/iso/boot" "${ISO_STAGING}/"
  cp -r "${SCRIPT_DIR}/iso/grub" "${ISO_STAGING}/boot/" 2>/dev/null || true
  cp "${SCRIPT_DIR}/iso/grub.cfg" "${ISO_STAGING}/boot/grub/grub.cfg"

  echo "ME.10 Pro ${ME10_VERSION}" > "${ISO_STAGING}/.disk/info"
  echo "1" > "${ISO_STAGING}/.disk/base"
  echo "ME.10 Pro ${ME10_VERSION} - ${ME10_BUILD}" > "${ISO_STAGING}/README.diskdefines"

  # Memtest if available
  if [[ -f "${CHROOT}/boot/memtest86+.bin" ]]; then
    cp "${CHROOT}/boot/memtest86+.bin" "${ISO_STAGING}/boot/memtest86+.bin"
  fi
}

build_iso() {
  log "Building ISO image..."
  mkdir -p "$DIST_DIR"
  local iso_path="${DIST_DIR}/${ME10_ISO_NAME}"

  xorriso -as mkisofs \
    -r -V "${ME10_LABEL}" \
    -o "$iso_path" \
    -J -l -cache-inodes \
    -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin 2>/dev/null || true \
    -partition_offset 16 \
    --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
    -append_partition 2 0xef "${CHROOT}/boot/grub/i386-pc/core.img" 2>/dev/null || true \
    -appended_part_as_gpt \
    -iso_mbr_part_type 0x00 \
    -c "/boot.catalog" \
    -b "/boot/grub/i386-pc/eltorito.img" \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    --grub2-bootboot "${CHROOT}/boot/grub/i386-pc/boot.img" \
    -eltorito-alt-boot \
    -e "--interval:appended_partition:2:all::" \
    -no-emul-boot \
    "$ISO_STAGING" 2>/dev/null || \
  grub-mkrescue -o "$iso_path" \
    --compress=xz \
    "${ISO_STAGING}/boot/grub/grub.cfg" \
    "$ISO_STAGING" 2>/dev/null || \
  genisoimage -r -V "${ME10_LABEL}" -cache-includes \
    -J -l -b isolinux/isolinux.bin -c isolinux/boot.cat \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    -o "$iso_path" "$ISO_STAGING"

  if [[ -f "$iso_path" ]]; then
    log "ISO built successfully: $iso_path ($(du -h "$iso_path" | cut -f1))"
  else
    die "ISO build failed"
  fi
}

main() {
  log "ME.10 Pro ISO Build — Version ${ME10_VERSION} Build ${ME10_BUILD}"
  check_deps
  prepare_dirs
  debootstrap_base
  mount_chroot
  trap umount_chroot EXIT
  copy_project_to_chroot
  install_in_chroot
  umount_chroot
  trap - EXIT
  build_squashfs
  prepare_iso_staging
  build_iso
  log "Done! Boot ${DIST_DIR}/${ME10_ISO_NAME} in VirtualBox/VMware."
}

main "$@"
