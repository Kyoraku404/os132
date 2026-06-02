#!/bin/bash
# ME.10 Gaming Mode — safe, reversible optimizations
# Usage: me-gaming-mode on|off|status
set -euo pipefail

STATE_FILE="/var/lib/me10/gaming-mode"


save_original() {
  mkdir -p /var/lib/me10
  [[ -f "${STATE_FILE}.swappiness" ]] && return
  cat /proc/sys/vm/swappiness > "${STATE_FILE}.swappiness" 2>/dev/null || echo 10 > "${STATE_FILE}.swappiness"
  systemctl is-active gamemoded &>/dev/null && echo 1 > "${STATE_FILE}.gamemode" || echo 0 > "${STATE_FILE}.gamemode"
}

gaming_on() {
  save_original
  echo 1 > "$STATE_FILE"
  # CPU governor
  if command -v cpupower &>/dev/null; then
    cpupower frequency-set -g performance 2>/dev/null || true
  else
    for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
      echo performance > "$gov" 2>/dev/null || true
    done
  fi
  sysctl -w vm.swappiness=1 2>/dev/null || true
  systemctl start gamemoded 2>/dev/null || true
  # Low latency audio hint
  systemctl --user restart pipewire 2>/dev/null || true
  notify-send "ME.10" "Gaming Mode enabled" -i me10-gaming 2>/dev/null || true
  echo "Gaming mode: ON"
}

gaming_off() {
  if [[ -f "${STATE_FILE}.swappiness" ]]; then
    sysctl -w "vm.swappiness=$(cat "${STATE_FILE}.swappiness")" 2>/dev/null || true
  else
    sysctl -w vm.swappiness=10 2>/dev/null || true
  fi
  if command -v cpupower &>/dev/null; then
    cpupower frequency-set -g schedutil 2>/dev/null || true
  else
    for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
      echo schedutil > "$gov" 2>/dev/null || echo powersave > "$gov" 2>/dev/null || true
    done
  fi
  rm -f "$STATE_FILE"
  notify-send "ME.10" "Gaming Mode disabled" 2>/dev/null || true
  echo "Gaming mode: OFF"
}

case "${1:-status}" in
  on|enable|start) gaming_on ;;
  off|disable|stop) gaming_off ;;
  status)
    if [[ -f "$STATE_FILE" ]]; then echo "Gaming mode: ON"; else echo "Gaming mode: OFF"; fi
    ;;
  *) echo "Usage: $0 on|off|status"; exit 1 ;;
esac
