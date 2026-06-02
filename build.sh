#!/usr/bin/env bash
# ME.10 Pro ISO Builder
# Base: Ubuntu 24.04 LTS (noble) amd64
# Output: dist/ME.10-Pro-FINAL.iso
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

export ME10_VERSION="1.0"
export ME10_BUILD="2026.05"
export ME10_EDITION="ME.10 Pro"
export ME10_CODENAME="noble"
export ME10_ARCH="amd64"
export ME10_ISO_NAME="ME.10-Pro-FINAL.iso"
export ME10_LABEL="ME10_Pro_FINAL"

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
warn() { echo -e "\033[1;33m[WARNING]\033[0m $*" >&2; }
die() { echo -e "\033[1;31m[ERROR]\033[0m $*" >&2; exit 1; }

check_deps() {
  log "Checking build dependencies..."
  # Check actual executable commands, NOT package names
  local cmds=(debootstrap mksquashfs xorriso grub-mkrescue rsync wget qemu-img python3)
  local missing=()
  for c in "${cmds[@]}"; do
    if ! command -v "$c" >/dev/null 2>&1; then
      missing+=("$c")
    fi
  done

  if [[ ${#missing[@]} -gt 0 ]]; then
    die "Missing commands: ${missing[*]}
Install with: sudo apt install debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin grub-common mtools rsync wget qemu-utils python3"
  fi

  # Optional deps (warn but don't fail)
  for c in convert inkscape; do
    command -v "$c" >/dev/null 2>&1 || warn "Optional: $c not found (branding rasterization may be skipped)"
  done

  log "All required dependencies found."
}

prepare_dirs() {
  log "Preparing build directories..."
  mkdir -p "$CHROOT" "${ISO_STAGING}/casper" "${ISO_STAGING}/boot/grub" \
           "${ISO_STAGING}/install" "${ISO_STAGING}/.disk" \
           "$DIST_DIR" "$CACHE_DIR"
}

debootstrap_base() {
  if [[ -f "${CHROOT}/etc/me10-build-stamp" ]]; then
    log "Chroot exists, skipping debootstrap (delete build/chroot to rebuild fresh)"
    return
  fi
  log "Bootstrapping Ubuntu ${ME10_CODENAME} (${ME10_ARCH})..."
  debootstrap --arch="${ME10_ARCH}" --variant=minbase \
    --include=ca-certificates,gnupg \
    "${ME10_CODENAME}" "$CHROOT" "http://archive.ubuntu.com/ubuntu/"

  # Enable universe/multiverse
  cat > "${CHROOT}/etc/apt/sources.list" <<EOF
deb http://archive.ubuntu.com/ubuntu/ ${ME10_CODENAME} main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ ${ME10_CODENAME}-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ ${ME10_CODENAME}-security main restricted universe multiverse
EOF
}

mount_chroot() {
  log "Mounting chroot filesystems..."
  # Only mount if not already mounted
  mountpoint -q "${CHROOT}/dev" 2>/dev/null || mount --bind /dev "${CHROOT}/dev"
  mountpoint -q "${CHROOT}/dev/pts" 2>/dev/null || mount --bind /dev/pts "${CHROOT}/dev/pts"
  mountpoint -q "${CHROOT}/proc" 2>/dev/null || mount -t proc proc "${CHROOT}/proc"
  mountpoint -q "${CHROOT}/sys" 2>/dev/null || mount -t sysfs sysfs "${CHROOT}/sys"
  mountpoint -q "${CHROOT}/run" 2>/dev/null || mount -t tmpfs tmpfs "${CHROOT}/run"

  # Copy resolv.conf for network access inside chroot
  cp -L /etc/resolv.conf "${CHROOT}/etc/resolv.conf" 2>/dev/null || true
}

umount_chroot() {
  log "Unmounting chroot filesystems..."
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
  if [[ -z "$pkgs" ]]; then
    echo "  (empty package list: $file, skipping)"
    return 0
  fi
  echo "  Installing: $pkgs"
  # Show errors but don't abort the whole build for missing packages
  if ! apt-get install -y --no-install-recommends $pkgs; then
    echo "WARNING: Some packages in $file failed to install. Trying one-by-one..."
    for pkg in $pkgs; do
      apt-get install -y --no-install-recommends "$pkg" 2>&1 || \
        echo "  FAILED: $pkg (skipping)"
    done
  fi
}

for list in base-packages desktop-packages gaming-packages creator-packages dev-packages; do
  listfile="${ME10_SRC}/packages/${list}.txt"
  if [[ -f "$listfile" ]]; then
    echo "=== Installing ${list} ==="
    install_list "$listfile"
  else
    echo "=== Skipping ${list} (file not found) ==="
  fi
done

# Ensure critical boot packages are installed (must not fail)
echo "=== Ensuring critical boot packages ==="
if ! apt-get install -y linux-generic initramfs-tools casper; then
  echo "FATAL: Critical boot packages failed to install" >&2
  exit 1
fi

# Run depmod for installed kernel
KVER=$(ls /lib/modules/ | sort -V | tail -n 1)
if [[ -n "$KVER" ]]; then
  echo "Running depmod for kernel ${KVER}..."
  depmod -a "$KVER"
fi

# Install overlay module support
apt-get install -y kmod zstd || true

# ME.10 branding & configuration
bash "${ME10_SRC}/scripts/chroot-setup.sh"

touch /etc/me10-build-stamp
CHROOT_EOF
  chmod +x "${CHROOT}/tmp/me10-chroot-install.sh"
  chroot "$CHROOT" /bin/bash /tmp/me10-chroot-install.sh
}

verify_chroot() {
  log "Verifying chroot contents..."
  local errors=0

  # Check kernel
  local found_vmlinuz
  found_vmlinuz=$(find "${CHROOT}/boot" -maxdepth 1 -name "vmlinuz-*" -type f 2>/dev/null | head -1)
  if [[ -z "$found_vmlinuz" ]]; then
    warn "No vmlinuz found in chroot /boot/"
    errors=$((errors + 1))
  else
    log "  vmlinuz: $found_vmlinuz"
  fi

  # Check initrd
  local found_initrd
  found_initrd=$(find "${CHROOT}/boot" -maxdepth 1 -name "initrd.img-*" -type f 2>/dev/null | head -1)
  if [[ -z "$found_initrd" ]]; then
    warn "No initrd.img found in chroot /boot/"
    errors=$((errors + 1))
  else
    log "  initrd:  $found_initrd"
  fi

  # Check casper is installed
  if ! chroot "$CHROOT" dpkg -l casper 2>/dev/null | grep -q '^ii'; then
    warn "casper package not installed in chroot"
    errors=$((errors + 1))
  fi

  if [[ $errors -gt 0 ]]; then
    die "Chroot verification failed with $errors error(s)"
  fi
  log "Chroot verification passed."
}

build_squashfs() {
  log "Creating squashfs (this may take 15-30 minutes)..."
  rm -f "$SQUASHFS"
  mksquashfs "$CHROOT" "$SQUASHFS" \
    -comp zstd -Xcompression-level 19 \
    -e boot -noappend

  local sq_size
  sq_size=$(du -b "$SQUASHFS" | cut -f1)
  local sq_human
  sq_human=$(du -h "$SQUASHFS" | cut -f1)
  log "  squashfs size: $sq_human"

  # Warn if over 4GB (ISO9660 file size limit)
  if [[ "$sq_size" -gt 4294967296 ]]; then
    warn "filesystem.squashfs exceeds 4GB — ISO may have issues!"
  fi
}

prepare_iso_staging() {
  log "Preparing ISO staging..."

  # Copy kernel — use find for robust detection
  local vmlinuz
  vmlinuz=$(find "$CHROOT/boot" -maxdepth 1 -type f -name "vmlinuz-*" | sort -V | tail -n 1)
  if [[ -z "$vmlinuz" ]]; then
    # Fallback: try plain vmlinuz
    vmlinuz="${CHROOT}/boot/vmlinuz"
  fi
  if [[ ! -f "$vmlinuz" ]]; then
    die "Cannot find vmlinuz in ${CHROOT}/boot/"
  fi
  cp "$vmlinuz" "${ISO_STAGING}/casper/vmlinuz"
  log "  Copied kernel: $(basename "$vmlinuz")"

  # Copy initrd — use find for robust detection
  local initrd
  initrd=$(find "$CHROOT/boot" -maxdepth 1 -type f -name "initrd.img-*" | sort -V | tail -n 1)
  if [[ -z "$initrd" ]]; then
    initrd="${CHROOT}/boot/initrd.img"
  fi
  if [[ ! -f "$initrd" ]]; then
    die "Cannot find initrd.img in ${CHROOT}/boot/"
  fi
  cp "$initrd" "${ISO_STAGING}/casper/initrd"
  log "  Copied initrd: $(basename "$initrd")"

  # Filesystem size and checksum
  du -sx --block-size=1 "$CHROOT" | cut -f1 > "${ISO_STAGING}/casper/filesystem.size"
  md5sum "$SQUASHFS" | cut -d' ' -f1 > "${ISO_STAGING}/casper/filesystem.md5"

  # GRUB config — copy from repo iso/ directory
  mkdir -p "${ISO_STAGING}/boot/grub"
  cp "${SCRIPT_DIR}/iso/grub.cfg" "${ISO_STAGING}/boot/grub/grub.cfg"
  log "  GRUB config installed."

  # Disk info
  echo "ME.10 Pro ${ME10_VERSION}" > "${ISO_STAGING}/.disk/info"
  echo "1" > "${ISO_STAGING}/.disk/base"
  echo "ME.10 Pro ${ME10_VERSION} - ${ME10_BUILD}" > "${ISO_STAGING}/README.diskdefines"

  # Memtest if available
  if [[ -f "${CHROOT}/boot/memtest86+x64.bin" ]]; then
    cp "${CHROOT}/boot/memtest86+x64.bin" "${ISO_STAGING}/boot/memtest86+.bin"
  elif [[ -f "${CHROOT}/boot/memtest86+.bin" ]]; then
    cp "${CHROOT}/boot/memtest86+.bin" "${ISO_STAGING}/boot/memtest86+.bin"
  fi
}

build_iso() {
  log "Building ISO image..."
  mkdir -p "$DIST_DIR"
  local iso_path="${DIST_DIR}/${ME10_ISO_NAME}"

  # Use grub-mkrescue for reliable BIOS+UEFI hybrid ISO
  grub-mkrescue -o "$iso_path" "$ISO_STAGING" \
    --product-name="ME.10 Pro" \
    --product-version="${ME10_VERSION}" \
    -- -volid "${ME10_LABEL}"

  if [[ -f "$iso_path" ]]; then
    log "ISO built successfully: $iso_path ($(du -h "$iso_path" | cut -f1))"
  else
    die "ISO build failed — grub-mkrescue did not produce output"
  fi
}

validate_iso() {
  log "Validating build output..."
  local iso_path="${DIST_DIR}/${ME10_ISO_NAME}"
  local errors=0

  # Check ISO exists
  if [[ -f "$iso_path" ]]; then
    log "  ✓ ISO exists: $iso_path ($(du -h "$iso_path" | cut -f1))"
  else
    warn "  ✗ ISO not found: $iso_path"
    errors=$((errors + 1))
  fi

  # Check squashfs
  if [[ -f "$SQUASHFS" ]]; then
    log "  ✓ squashfs: $(du -h "$SQUASHFS" | cut -f1)"
  else
    warn "  ✗ squashfs not found"
    errors=$((errors + 1))
  fi

  # Check grub.cfg in staging
  if [[ -f "${ISO_STAGING}/boot/grub/grub.cfg" ]]; then
    log "  ✓ grub.cfg present"
  else
    warn "  ✗ grub.cfg missing from ISO staging"
    errors=$((errors + 1))
  fi

  # Check kernel/initrd in staging
  if [[ -f "${ISO_STAGING}/casper/vmlinuz" ]]; then
    log "  ✓ vmlinuz present"
  else
    warn "  ✗ vmlinuz missing from ISO staging"
    errors=$((errors + 1))
  fi

  if [[ -f "${ISO_STAGING}/casper/initrd" ]]; then
    log "  ✓ initrd present"
  else
    warn "  ✗ initrd missing from ISO staging"
    errors=$((errors + 1))
  fi

  if [[ $errors -gt 0 ]]; then
    warn "Validation completed with $errors warning(s)"
  else
    log "All validations passed."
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
  verify_chroot
  umount_chroot
  trap - EXIT
  build_squashfs
  prepare_iso_staging
  build_iso
  validate_iso
  log "Done! Boot ${DIST_DIR}/${ME10_ISO_NAME} in VirtualBox/VMware."
}

main "$@"
