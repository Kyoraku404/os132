#!/usr/bin/env python3
"""ME Gaming Center — gaming dashboard and optimizations."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "me-common"))

from PyQt6.QtWidgets import QApplication, QWidget, QVBoxLayout, QGridLayout, QPushButton, QHBoxLayout
from me_ui import ME10AppWindow, StatCard, apply_me10_theme, create_header, run
from me_system import cpu_usage, ram_info, gamemode_status, ping_test, temperature, gpu_info


class DashboardPage(QWidget):
    def __init__(self):
        super().__init__()
        layout = QVBoxLayout(self)
        layout.addWidget(create_header("Gaming Center", "Performance, launchers, and gaming mode"))
        grid = QGridLayout()
        self.cpu = StatCard("CPU Usage")
        self.ram = StatCard("RAM")
        self.gpu = StatCard("GPU")
        self.ping = StatCard("Network Ping")
        self.temp = StatCard("Temperature")
        self.gm = StatCard("GameMode")
        for i, c in enumerate([self.cpu, self.ram, self.gpu, self.ping, self.temp, self.gm]):
            grid.addWidget(c, i // 3, i % 3)
        layout.addLayout(grid)
        self.refresh()
        btn_row = QHBoxLayout()
        for label, cmd in [
            ("Enable Gaming Mode", "/usr/local/bin/me-gaming-mode on"),
            ("Disable Gaming Mode", "/usr/local/bin/me-gaming-mode off"),
            ("Launch Steam", "steam"),
            ("Launch Lutris", "lutris"),
            ("Launch Heroic", "heroic"),
            ("Launch OBS", "obs"),
        ]:
            b = QPushButton(label)
            b.setObjectName("Accent" if "Gaming Mode" in label and "Enable" in label else "")
            b.clicked.connect(lambda _, c=cmd: run(c))
            btn_row.addWidget(b)
        layout.addLayout(btn_row)
        refresh = QPushButton("Refresh Stats")
        refresh.clicked.connect(self.refresh)
        layout.addWidget(refresh)
        layout.addStretch()

    def refresh(self):
        ram, used = ram_info()
        self.cpu.set_value(f"{cpu_usage()}%")
        self.ram.set_value(ram, f"{used:.0f}% used")
        self.gpu.set_value(gpu_info()[:20] + "…" if len(gpu_info()) > 20 else gpu_info())
        self.ping.set_value(ping_test())
        self.temp.set_value(temperature())
        self.gm.set_value(gamemode_status())


def main():
    app = QApplication(sys.argv)
    apply_me10_theme(app)
    win = ME10AppWindow("Gaming Center", [("Dashboard", ""), ("Launchers", ""), ("Overlay", "")])
    win.add_page(DashboardPage())
    for title in ["Launchers", "Overlay"]:
        p = QWidget()
        l = QVBoxLayout(p)
        l.addWidget(create_header(title, "MangoHud: Shift+F12 · GameMode daemon active when gaming mode on"))
        l.addStretch()
        win.add_page(p)
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
