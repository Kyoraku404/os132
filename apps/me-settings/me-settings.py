#!/usr/bin/env python3
"""ME Settings — ME.10 Pro system settings application."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "me-common"))

from PyQt6.QtWidgets import QApplication, QWidget, QVBoxLayout, QHBoxLayout, QLabel, QPushButton, QComboBox, QScrollArea, QGridLayout
from me_ui import ME10AppWindow, GlassCard, apply_me10_theme, create_header, COLORS, ME10_VERSION, ME10_BUILD, ME10_CREATOR
from me_system import cpu_info, ram_info, gpu_info, disk_info, kernel_version, os_version, run


class SystemPage(QWidget):
    def __init__(self):
        super().__init__()
        layout = QVBoxLayout(self)
        layout.addWidget(create_header("System", "Device information and OS details"))
        scroll = QScrollArea()
        scroll.setWidgetResizable(True)
        content = QWidget()
        grid = QGridLayout(content)
        ram, _ = ram_info()
        disk, _ = disk_info()
        items = [
            ("Device name", "me10-pc"), ("OS", os_version()), ("Edition", "ME.10 Pro"),
            ("Version", ME10_VERSION), ("Build", ME10_BUILD), ("Kernel", kernel_version()),
            ("CPU", cpu_info()), ("RAM", ram), ("GPU", gpu_info()), ("Storage", disk),
            ("Desktop", "ME Plasma"), ("Creator", ME10_CREATOR),
        ]
        for i, (k, v) in enumerate(items):
            card = GlassCard()
            cl = QVBoxLayout(card)
            cl.addWidget(QLabel(k))
            vl = QLabel(v)
            vl.setStyleSheet(f"font-weight:600;color:{COLORS['accent_blue']};")
            cl.addWidget(vl)
            grid.addWidget(card, i // 3, i % 3)
        scroll.setWidget(content)
        layout.addWidget(scroll)


class PersonalizationPage(QWidget):
    def __init__(self):
        super().__init__()
        layout = QVBoxLayout(self)
        layout.addWidget(create_header("Personalization", "Themes, wallpaper, and appearance"))
        card = GlassCard()
        cl = QVBoxLayout(card)
        cl.addWidget(QLabel("Theme"))
        self.theme = QComboBox()
        self.theme.addItems(["ME Dark", "ME Light", "Cyber Purple", "Neon Blue", "Esports Black", "Morocco Fusion", "Glass Pro"])
        cl.addWidget(self.theme)
        apply_btn = QPushButton("Apply Theme")
        apply_btn.setObjectName("Accent")
        apply_btn.clicked.connect(lambda: run(f"/usr/local/bin/me-theme apply '{self.theme.currentText()}'"))
        cl.addWidget(apply_btn)
        layout.addWidget(card)
        layout.addStretch()


class AboutPage(QWidget):
    def __init__(self):
        super().__init__()
        layout = QVBoxLayout(self)
        layout.addWidget(create_header("About ME.10", "System information"))
        card = GlassCard()
        cl = QVBoxLayout(card)
        logo = QLabel("ME.10 Pro")
        logo.setStyleSheet(f"font-size:36px;font-weight:800;color:{COLORS['accent_purple']};")
        cl.addWidget(logo)
        for line in [
            f"Version {ME10_VERSION} · Build {ME10_BUILD}",
            f"Created by {ME10_CREATOR}",
            "Linux-based 64-bit operating system",
            "Desktop: ME Plasma (KDE Plasma)",
            f"Kernel: {kernel_version()}",
            "License: Open source components · ME.10 branding © Mohamed Elbouihi",
        ]:
            cl.addWidget(QLabel(line))
        layout.addWidget(card)
        layout.addStretch()


def main():
    app = QApplication(sys.argv)
    apply_me10_theme(app)
    nav = [("System", ""), ("Display", ""), ("Personalization", ""), ("Network", ""), ("Sound", ""), ("Gaming", ""), ("Privacy", ""), ("Updates", ""), ("About", "")]
    win = ME10AppWindow("ME Settings", nav)
    win.add_page(SystemPage())
    for title, cmd in [("Display", "systemsettings5 kcm_kscreen"), ("Network", "systemsettings5 kcm_networkmanagement"),
                       ("Sound", "systemsettings5 kcm_pulseaudio"), ("Gaming", "me-gaming-center"),
                       ("Privacy", "systemsettings5 kcm_privacy"), ("Updates", "me-update-center")]:
        p = QWidget()
        l = QVBoxLayout(p)
        l.addWidget(create_header(title))
        btn = QPushButton(f"Open {title} in KDE Settings")
        btn.setObjectName("Accent")
        btn.clicked.connect(lambda c, x=cmd: run(x))
        l.addWidget(btn)
        l.addStretch()
        win.add_page(p)
    win.add_page(PersonalizationPage())
    win.add_page(AboutPage())
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
