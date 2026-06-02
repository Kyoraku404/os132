#!/usr/bin/env bash
# ME.10 Pro - Clean build artifacts
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Cleaning ME.10 build artifacts..."

CHROOT="${SCRIPT_DIR}/build/chroot"

# Unmount all possible chroot bind mounts
for mp in "${CHROOT}/run" "${CHROOT}/sys/firmware/efi" "${CHROOT}/sys" "${CHROOT}/proc" "${CHROOT}/dev/pts" "${CHROOT}/dev"; do
  if mountpoint -q "$mp" 2>/dev/null; then
    echo "  Unmounting ${mp}..."
    sudo umount -lf "$mp" 2>/dev/null || true
  fi
done

rm -rf "${SCRIPT_DIR}/build"
rm -rf "${SCRIPT_DIR}/dist"

echo "Clean complete."
