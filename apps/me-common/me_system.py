"""ME.10 Pro — System information and safe command helpers."""
from __future__ import annotations

import os
import re
import shutil
import subprocess
from pathlib import Path


def run(cmd: str | list[str], timeout: int = 30) -> tuple[int, str, str]:
    try:
        if isinstance(cmd, str):
            r = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=timeout)
        else:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return r.returncode, (r.stdout or "").strip(), (r.stderr or "").strip()
    except (subprocess.TimeoutExpired, FileNotFoundError) as e:
        return 1, "", str(e)


def read_file(path: str, default: str = "") -> str:
    try:
        return Path(path).read_text(encoding="utf-8", errors="ignore").strip()
    except OSError:
        return default


def cpu_info() -> str:
    info = read_file("/proc/cpuinfo")
    for line in info.splitlines():
        if "model name" in line:
            return line.split(":", 1)[1].strip()
    return "Unknown CPU"


def ram_info() -> tuple[str, float]:
    mem = read_file("/proc/meminfo")
    total_kb = 0
    avail_kb = 0
    for line in mem.splitlines():
        if line.startswith("MemTotal:"):
            total_kb = int(re.search(r"\d+", line).group())
        elif line.startswith("MemAvailable:"):
            avail_kb = int(re.search(r"\d+", line).group())
    total_gb = total_kb / 1024 / 1024
    used_pct = ((total_kb - avail_kb) / total_kb * 100) if total_kb else 0
    return f"{total_gb:.1f} GB", used_pct


def gpu_info() -> str:
    if shutil.which("lspci"):
        _, out, _ = run("lspci | grep -E 'VGA|3D' | head -1")
        if out:
            return out.split(":", 2)[-1].strip()
    return "Unknown GPU"


def disk_info() -> tuple[str, float]:
    _, out, _ = run("df -h / | tail -1")
    if out:
        parts = out.split()
        if len(parts) >= 5:
            return parts[1], float(parts[4].replace("%", ""))
    return "—", 0.0


def kernel_version() -> str:
    return read_file("/proc/version").split()[2] if Path("/proc/version").exists() else "—"


def os_version() -> str:
    return read_file("/etc/os-release").split('PRETTY_NAME="')[1].split('"')[0] if 'PRETTY_NAME=' in read_file("/etc/os-release") else "ME.10 Pro 1.0"


def uptime() -> str:
    _, out, _ = run("uptime -p")
    return out.replace("up ", "") if out else "—"


def cpu_usage() -> float:
    _, out, _ = run("grep 'cpu ' /proc/stat")
    if not out:
        return 0.0
    parts = [int(x) for x in out.split()[1:]]
    idle = parts[3]
    total = sum(parts)
    return round((1 - idle / total) * 100, 1) if total else 0.0


def temperature() -> str:
    for path in Path("/sys/class/thermal").glob("thermal_zone*/temp"):
        try:
            t = int(path.read_text()) / 1000
            if t > 0:
                return f"{t:.0f}°C"
        except (OSError, ValueError):
            continue
    if shutil.which("sensors"):
        _, out, _ = run("sensors | grep -E 'Package|Core 0|Tctl' | head -1")
        if out:
            m = re.search(r"\+?([\d.]+)", out)
            if m:
                return f"{m.group(1)}°C"
    return "N/A"


def ping_test(host: str = "8.8.8.8") -> str:
    _, out, _ = run(f"ping -c 1 -W 2 {host}")
    m = re.search(r"time=([\d.]+)", out)
    return f"{m.group(1)} ms" if m else "Timeout"


def firewall_status() -> str:
    _, out, _ = run("ufw status")
    if "active" in out.lower():
        return "Active"
    return "Inactive"


def gamemode_status() -> str:
    _, out, _ = run("systemctl is-active gamemoded")
    return "Running" if out == "active" else "Stopped"


def list_processes(limit: int = 15) -> list[tuple[str, str, str]]:
    _, out, _ = run(f"ps aux --sort=-%mem | head -n {limit + 1}")
    rows = []
    for line in out.splitlines()[1:]:
        parts = line.split(None, 10)
        if len(parts) >= 11:
            rows.append((parts[10][:40], parts[2], parts[3]))
    return rows


def apt_updates_count() -> int:
    run("apt-get update -qq", timeout=120)
    _, out, _ = run("apt list --upgradable 2>/dev/null | grep -c upgradable")
    try:
        return max(0, int(out) - 1)
    except ValueError:
        return 0


def flatpak_updates_count() -> int:
    if not shutil.which("flatpak"):
        return 0
    _, out, _ = run("flatpak remote-ls --updates 2>/dev/null | wc -l")
    try:
        return int(out.strip())
    except ValueError:
        return 0
