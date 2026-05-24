#!/usr/bin/env bash
# ME.10 Pro - Clean build artifacts
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Cleaning ME.10 build artifacts..."

if mountpoint -q "${SCRIPT_DIR}/build/chroot/proc" 2>/dev/null; then
  echo "Unmounting chroot..."
  sudo umount -lf "${SCRIPT_DIR}/build/chroot/run" 2>/dev/null || true
  sudo umount -lf "${SCRIPT_DIR}/build/chroot/sys" 2>/dev/null || true
  sudo umount -lf "${SCRIPT_DIR}/build/chroot/proc" 2>/dev/null || true
  sudo umount -lf "${SCRIPT_DIR}/build/chroot/dev/pts" 2>/dev/null || true
  sudo umount -lf "${SCRIPT_DIR}/build/chroot/dev" 2>/dev/null || true
fi

rm -rf "${SCRIPT_DIR}/build"
rm -rf "${SCRIPT_DIR}/dist"

echo "Clean complete."
