#!/usr/bin/env bash
# ME.10 Pro — Finalize ISO (recovery script)
# Builds the final ISO from existing build/chroot and build/iso-staging
# WITHOUT rebuilding the chroot or re-installing packages.
#
# Usage: sudo ./scripts/finalize-iso.sh
#
# Use this when:
#   - The chroot is already built but ISO generation failed
#   - You want to regenerate squashfs + ISO after manual chroot changes
#   - You need to rebuild just the final ISO without a full rebuild
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SCRIPT_DIR"

export ME10_VERSION="1.0"
export ME10_ISO_NAME="ME.10-Pro-FINAL.iso"
export ME10_LABEL="ME10_Pro_FINAL"

BUILD_DIR="${SCRIPT_DIR}/build"
CHROOT="${BUILD_DIR}/chroot"
ISO_STAGING="${BUILD_DIR}/iso-staging"
SQUASHFS="${ISO_STAGING}/casper/filesystem.squashfs"
DIST_DIR="${SCRIPT_DIR}/dist"

log() { echo -e "\033[1;36m[ME.10 FINALIZE]\033[0m $*"; }
warn() { echo -e "\033[1;33m[WARNING]\033[0m $*" >&2; }
die() { echo -e "\033[1;31m[ERROR]\033[0m $*" >&2; exit 1; }

# Must run as root
if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  die "Run as root: sudo $0"
fi

# Verify chroot exists
[[ -d "$CHROOT" ]] || die "Chroot not found at ${CHROOT}. Run full build.sh first."
[[ -f "${CHROOT}/etc/me10-build-stamp" ]] || warn "Chroot may be incomplete (no build stamp)"

# Check tools
for cmd in mksquashfs grub-mkrescue; do
  command -v "$cmd" >/dev/null 2>&1 || die "Missing: $cmd"
done

log "=== ME.10 Pro — Finalize ISO ==="

# Step 1: Build squashfs
log "Step 1: Creating filesystem.squashfs..."
mkdir -p "${ISO_STAGING}/casper"
rm -f "$SQUASHFS"
mksquashfs "$CHROOT" "$SQUASHFS" \
  -comp zstd -Xcompression-level 19 \
  -e boot -noappend
log "  squashfs: $(du -h "$SQUASHFS" | cut -f1)"

# Step 2: Copy kernel and initrd
log "Step 2: Copying kernel and initrd..."
vmlinuz=$(find "$CHROOT/boot" -maxdepth 1 -type f -name "vmlinuz-*" | sort -V | tail -n 1)
[[ -z "$vmlinuz" ]] && vmlinuz="${CHROOT}/boot/vmlinuz"
[[ -f "$vmlinuz" ]] || die "vmlinuz not found"
cp "$vmlinuz" "${ISO_STAGING}/casper/vmlinuz"
log "  kernel: $(basename "$vmlinuz")"

initrd=$(find "$CHROOT/boot" -maxdepth 1 -type f -name "initrd.img-*" | sort -V | tail -n 1)
[[ -z "$initrd" ]] && initrd="${CHROOT}/boot/initrd.img"
[[ -f "$initrd" ]] || die "initrd not found"
cp "$initrd" "${ISO_STAGING}/casper/initrd"
log "  initrd: $(basename "$initrd")"

# Step 3: Metadata
log "Step 3: Writing ISO metadata..."
du -sx --block-size=1 "$CHROOT" | cut -f1 > "${ISO_STAGING}/casper/filesystem.size"
md5sum "$SQUASHFS" | cut -d' ' -f1 > "${ISO_STAGING}/casper/filesystem.md5"

mkdir -p "${ISO_STAGING}/boot/grub" "${ISO_STAGING}/.disk"
cp "${SCRIPT_DIR}/iso/grub.cfg" "${ISO_STAGING}/boot/grub/grub.cfg"
echo "ME.10 Pro ${ME10_VERSION}" > "${ISO_STAGING}/.disk/info"
echo "1" > "${ISO_STAGING}/.disk/base"

# Memtest
for f in "${CHROOT}/boot/memtest86+x64.bin" "${CHROOT}/boot/memtest86+.bin"; do
  if [[ -f "$f" ]]; then
    cp "$f" "${ISO_STAGING}/boot/memtest86+.bin"
    break
  fi
done

# Step 4: Build ISO
log "Step 4: Building ISO..."
mkdir -p "$DIST_DIR"
iso_path="${DIST_DIR}/${ME10_ISO_NAME}"

grub-mkrescue -o "$iso_path" "$ISO_STAGING" \
  --product-name="ME.10 Pro" \
  --product-version="${ME10_VERSION}" \
  -- -volid "${ME10_LABEL}"

if [[ -f "$iso_path" ]]; then
  log "=== ISO built successfully ==="
  log "  File: $iso_path"
  log "  Size: $(du -h "$iso_path" | cut -f1)"
else
  die "ISO build failed"
fi

# Step 5: Validate
log "Step 5: Validation..."
for f in "$SQUASHFS" "${ISO_STAGING}/casper/vmlinuz" "${ISO_STAGING}/casper/initrd" "${ISO_STAGING}/boot/grub/grub.cfg"; do
  if [[ -f "$f" ]]; then
    log "  ✓ $(basename "$f")"
  else
    warn "  ✗ $(basename "$f") missing"
  fi
done

log "Done! Boot ${iso_path} in VirtualBox/VMware."
