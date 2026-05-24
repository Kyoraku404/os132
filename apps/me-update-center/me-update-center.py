#!/usr/bin/env python3
"""ME Update Center — apt and Flatpak updates."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "me-common"))

from PyQt6.QtWidgets import QApplication, QWidget, QVBoxLayout, QPushButton, QListWidget, QLabel, QProgressBar
from me_ui import ME10AppWindow, apply_me10_theme, create_header, GlassCard, run
from me_system import apt_updates_count, flatpak_updates_count


class UpdatesPage(QWidget):
    def __init__(self):
        super().__init__()
        layout = QVBoxLayout(self)
        layout.addWidget(create_header("ME Update Center", "System and application updates"))
        self.summary = QLabel()
        layout.addWidget(self.summary)
        self.list = QListWidget()
        layout.addWidget(self.list)
        self.progress = QProgressBar()
        self.progress.setVisible(False)
        layout.addWidget(self.progress)
        row = QVBoxLayout()
        check = QPushButton("Check for Updates")
        check.setObjectName("Accent")
        check.clicked.connect(self.check)
        install = QPushButton("Install All Updates")
        install.clicked.connect(self.install)
        row.addWidget(check)
        row.addWidget(install)
        layout.addLayout(row)
        self.check()

    def check(self):
        apt_n = apt_updates_count()
        flat_n = flatpak_updates_count()
        self.summary.setText(f"APT: {apt_n} updates · Flatpak: {flat_n} updates")
        self.list.clear()
        _, out, _ = run("apt list --upgradable 2>/dev/null | tail -n +2")
        for line in out.splitlines()[:50]:
            self.list.addItem(line.split("/")[0] if "/" in line else line)

    def install(self):
        self.progress.setVisible(True)
        self.progress.setRange(0, 0)
        run("pkexec apt-get upgrade -y")
        run("flatpak update -y 2>/dev/null")
        self.progress.setRange(0, 100)
        self.progress.setValue(100)
        self.check()


def main():
    app = QApplication(sys.argv)
    apply_me10_theme(app)
    win = ME10AppWindow("ME Update Center", [("Updates", ""), ("History", "")])
    win.add_page(UpdatesPage())
    p = QWidget()
    l = QVBoxLayout(p)
    l.addWidget(create_header("History", "Reboot may be required after kernel updates"))
    l.addStretch()
    win.add_page(p)
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
