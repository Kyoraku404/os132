#!/usr/bin/env python3
"""ME Performance — system monitor and power modes."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "me-common"))

from PyQt6.QtWidgets import QApplication, QWidget, QVBoxLayout, QGridLayout, QPushButton, QTableWidget, QTableWidgetItem, QHeaderView
from me_ui import ME10AppWindow, StatCard, apply_me10_theme, create_header, run
from me_system import cpu_usage, ram_info, disk_info, temperature, gpu_info, list_processes


class PerformancePage(QWidget):
    def __init__(self):
        super().__init__()
        layout = QVBoxLayout(self)
        layout.addWidget(create_header("ME Performance", "Monitor and optimize your system"))
        grid = QGridLayout()
        ram, used = ram_info()
        disk, disk_used = disk_info()
        self.cpu = StatCard("CPU", f"{cpu_usage()}%")
        self.ram = StatCard("RAM", ram, f"{used:.0f}% used")
        self.disk = StatCard("Disk", disk, f"{disk_used:.0f}% used")
        self.temp = StatCard("Temperature", temperature())
        self.gpu = StatCard("GPU", gpu_info()[:24])
        for i, c in enumerate([self.cpu, self.ram, self.disk, self.temp, self.gpu]):
            grid.addWidget(c, i // 3, i % 3)
        layout.addLayout(grid)

        modes = QGridLayout()
        for label, cmd in [
            ("Performance Mode", "/usr/local/bin/me-performance performance"),
            ("Balanced Mode", "/usr/local/bin/me-performance balanced"),
            ("Battery Saver", "/usr/local/bin/me-performance battery"),
            ("Gaming Mode", "/usr/local/bin/me-gaming-mode on"),
        ]:
            b = QPushButton(label)
            b.setObjectName("Accent")
            b.clicked.connect(lambda _, c=cmd: run(c))
            modes.addWidget(b)
        layout.addLayout(modes)

        self.table = QTableWidget(0, 3)
        self.table.setHorizontalHeaderLabels(["Process", "CPU%", "MEM%"])
        self.table.horizontalHeader().setSectionResizeMode(0, QHeaderView.ResizeMode.Stretch)
        layout.addWidget(self.table)
        refresh = QPushButton("Refresh")
        refresh.clicked.connect(self.refresh)
        layout.addWidget(refresh)
        self.refresh()

    def refresh(self):
        ram, used = ram_info()
        disk, disk_used = disk_info()
        self.cpu.set_value(f"{cpu_usage()}%")
        self.ram.set_value(ram, f"{used:.0f}% used")
        self.disk.set_value(disk, f"{disk_used:.0f}% used")
        self.temp.set_value(temperature())
        procs = list_processes()
        self.table.setRowCount(len(procs))
        for i, (name, cpu, mem) in enumerate(procs):
            self.table.setItem(i, 0, QTableWidgetItem(name))
            self.table.setItem(i, 1, QTableWidgetItem(cpu))
            self.table.setItem(i, 2, QTableWidgetItem(mem))


def main():
    app = QApplication(sys.argv)
    apply_me10_theme(app)
    win = ME10AppWindow("ME Performance", [("Monitor", ""), ("Startup", "")])
    win.add_page(PerformancePage())
    p = QWidget()
    l = QVBoxLayout(p)
    l.addWidget(create_header("Startup", "Manage startup apps in ME Settings → System"))
    l.addStretch()
    win.add_page(p)
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
