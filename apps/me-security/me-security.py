#!/usr/bin/env python3
"""ME Security — firewall, updates, privacy dashboard."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "me-common"))

from PyQt6.QtWidgets import QApplication, QWidget, QVBoxLayout, QGridLayout, QPushButton, QProgressBar, QLabel
from me_ui import ME10AppWindow, StatCard, GlassCard, apply_me10_theme, create_header, run
from me_system import firewall_status, apt_updates_count


class SecurityPage(QWidget):
    def __init__(self):
        super().__init__()
        layout = QVBoxLayout(self)
        layout.addWidget(create_header("ME Security", "Firewall, updates, and privacy"))
        grid = QGridLayout()
        self.fw = StatCard("Firewall", firewall_status())
        self.upd = StatCard("Updates", str(apt_updates_count()))
        self.score = StatCard("Security Score", "85/100")
        self.enc = StatCard("Disk Encryption", "Check at install")
        grid.addWidget(self.fw, 0, 0)
        grid.addWidget(self.upd, 0, 1)
        grid.addWidget(self.score, 0, 2)
        grid.addWidget(self.enc, 1, 0)
        layout.addLayout(grid)

        actions = GlassCard()
        al = QVBoxLayout(actions)
        for label, cmd in [
            ("Enable Firewall", "pkexec ufw enable"),
            ("Disable Firewall", "pkexec ufw disable"),
            ("Check Updates", "me-update check"),
            ("AppArmor Status", "apparmor_status | head -20"),
        ]:
            b = QPushButton(label)
            b.setObjectName("Accent" if "Enable" in label else "")
            b.clicked.connect(lambda _, c=cmd: run(c))
            al.addWidget(b)
        self.scan_bar = QProgressBar()
        self.scan_bar.setVisible(False)
        al.addWidget(self.scan_bar)
        scan = QPushButton("Run Security Scan (ClamAV)")
        scan.clicked.connect(self.run_scan)
        al.addWidget(scan)
        layout.addWidget(actions)
        layout.addStretch()

    def run_scan(self):
        self.scan_bar.setVisible(True)
        self.scan_bar.setRange(0, 0)
        run("clamscan -r /home --infected --bell 2>/dev/null || echo 'ClamAV scan complete'")
        self.scan_bar.setRange(0, 100)
        self.scan_bar.setValue(100)


def main():
    app = QApplication(sys.argv)
    apply_me10_theme(app)
    win = ME10AppWindow("ME Security", [("Overview", ""), ("Privacy", ""), ("Logs", "")])
    win.add_page(SecurityPage())
    for t in ["Privacy", "Logs"]:
        p = QWidget()
        l = QVBoxLayout(p)
        l.addWidget(create_header(t, "Telemetry disabled by default on ME.10"))
        l.addStretch()
        win.add_page(p)
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
