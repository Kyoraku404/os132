"""ME.10 Pro — Shared UI framework for custom applications."""
from __future__ import annotations

import sys
from pathlib import Path

# Allow imports from me-common
sys.path.insert(0, str(Path(__file__).resolve().parent))

from PyQt6.QtCore import Qt, QPropertyAnimation, QEasingCurve, pyqtProperty
from PyQt6.QtGui import QFont, QColor, QPalette, QLinearGradient, QPainter, QBrush
from PyQt6.QtWidgets import (
    QApplication, QMainWindow, QWidget, QVBoxLayout, QHBoxLayout,
    QLabel, QPushButton, QFrame, QScrollArea, QStackedWidget,
    QLineEdit, QProgressBar, QTextEdit, QListWidget, QListWidgetItem,
    QComboBox, QSlider, QCheckBox, QGridLayout, QSizePolicy,
)

# ME.10 Design tokens
COLORS = {
    "bg": "#0a0a0f",
    "bg_secondary": "#12121a",
    "card": "#1a1a28",
    "card_hover": "#222233",
    "border": "#2a2a3d",
    "accent_blue": "#3b82f6",
    "accent_purple": "#8b5cf6",
    "accent_glow": "#6366f1",
    "text": "#f0f0f5",
    "text_muted": "#8888aa",
    "success": "#22c55e",
    "warning": "#f59e0b",
    "danger": "#ef4444",
    "morocco_red": "#c1272d",
    "morocco_green": "#006233",
}

ME10_VERSION = "1.0"
ME10_BUILD = "2026.05"
ME10_EDITION = "ME.10 Pro"
ME10_CREATOR = "Mohamed Elbouihi"


def apply_me10_theme(app: QApplication) -> None:
    app.setStyle("Fusion")
    palette = QPalette()
    palette.setColor(QPalette.ColorRole.Window, QColor(COLORS["bg"]))
    palette.setColor(QPalette.ColorRole.WindowText, QColor(COLORS["text"]))
    palette.setColor(QPalette.ColorRole.Base, QColor(COLORS["card"]))
    palette.setColor(QPalette.ColorRole.AlternateBase, QColor(COLORS["bg_secondary"]))
    palette.setColor(QPalette.ColorRole.Text, QColor(COLORS["text"]))
    palette.setColor(QPalette.ColorRole.Button, QColor(COLORS["card"]))
    palette.setColor(QPalette.ColorRole.ButtonText, QColor(COLORS["text"]))
    palette.setColor(QPalette.ColorRole.Highlight, QColor(COLORS["accent_blue"]))
    palette.setColor(QPalette.ColorRole.HighlightedText, QColor("#ffffff"))
    app.setPalette(palette)
    app.setFont(QFont("Inter", 10))


STYLESHEET = f"""
QMainWindow, QWidget {{
    background-color: {COLORS['bg']};
    color: {COLORS['text']};
    font-family: 'Inter', 'Noto Sans', sans-serif;
}}
QScrollArea {{
    border: none;
    background: transparent;
}}
QFrame#GlassCard {{
    background-color: rgba(26, 26, 40, 0.85);
    border: 1px solid {COLORS['border']};
    border-radius: 16px;
}}
QFrame#Sidebar {{
    background-color: {COLORS['bg_secondary']};
    border-right: 1px solid {COLORS['border']};
}}
QPushButton {{
    background-color: {COLORS['card']};
    border: 1px solid {COLORS['border']};
    border-radius: 10px;
    padding: 10px 18px;
    color: {COLORS['text']};
    font-weight: 500;
}}
QPushButton:hover {{
    background-color: {COLORS['card_hover']};
    border-color: {COLORS['accent_purple']};
}}
QPushButton#Accent {{
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0,
        stop:0 {COLORS['accent_blue']}, stop:1 {COLORS['accent_purple']});
    border: none;
    color: white;
    font-weight: 600;
}}
QPushButton#Accent:hover {{
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0,
        stop:0 #4f8ff7, stop:1 #9d6ff8);
}}
QPushButton#NavButton {{
    text-align: left;
    padding: 12px 16px;
    border-radius: 8px;
    border: none;
    background: transparent;
}}
QPushButton#NavButton:hover, QPushButton#NavButton[active="true"] {{
    background-color: rgba(99, 102, 241, 0.2);
    border-left: 3px solid {COLORS['accent_purple']};
}}
QLabel#Title {{
    font-size: 22px;
    font-weight: 700;
    color: {COLORS['text']};
}}
QLabel#Subtitle {{
    font-size: 13px;
    color: {COLORS['text_muted']};
}}
QLabel#CardTitle {{
    font-size: 14px;
    font-weight: 600;
}}
QLabel#StatValue {{
    font-size: 28px;
    font-weight: 700;
    color: {COLORS['accent_blue']};
}}
QLineEdit, QTextEdit, QComboBox {{
    background-color: {COLORS['card']};
    border: 1px solid {COLORS['border']};
    border-radius: 8px;
    padding: 8px 12px;
    color: {COLORS['text']};
}}
QProgressBar {{
    border: none;
    border-radius: 6px;
    background: {COLORS['bg_secondary']};
    height: 8px;
    text-align: center;
}}
QProgressBar::chunk {{
    border-radius: 6px;
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0,
        stop:0 {COLORS['accent_blue']}, stop:1 {COLORS['accent_purple']});
}}
QListWidget {{
    background: transparent;
    border: none;
    outline: none;
}}
QListWidget::item {{
    padding: 10px;
    border-radius: 8px;
}}
QListWidget::item:selected {{
    background: rgba(99, 102, 241, 0.25);
}}
QSlider::groove:horizontal {{
    height: 6px;
    background: {COLORS['border']};
    border-radius: 3px;
}}
QSlider::handle:horizontal {{
    width: 16px;
    margin: -5px 0;
    border-radius: 8px;
    background: {COLORS['accent_purple']};
}}
"""


class GlassCard(QFrame):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.setObjectName("GlassCard")
        self.setFrameShape(QFrame.Shape.StyledPanel)


class StatCard(GlassCard):
    def __init__(self, title: str, value: str = "—", parent=None):
        super().__init__(parent)
        layout = QVBoxLayout(self)
        layout.setContentsMargins(20, 16, 20, 16)
        self.title_label = QLabel(title)
        self.title_label.setObjectName("CardTitle")
        self.value_label = QLabel(value)
        self.value_label.setObjectName("StatValue")
        self.sub_label = QLabel("")
        self.sub_label.setObjectName("Subtitle")
        layout.addWidget(self.title_label)
        layout.addWidget(self.value_label)
        layout.addWidget(self.sub_label)

    def set_value(self, value: str, sub: str = ""):
        self.value_label.setText(value)
        self.sub_label.setText(sub)


class ME10AppWindow(QMainWindow):
    """Base window with sidebar navigation."""

    def __init__(self, app_name: str, nav_items: list[tuple[str, str]], parent=None):
        super().__init__(parent)
        self.app_name = app_name
        self.nav_buttons: list[QPushButton] = []
        self.setWindowTitle(f"{app_name} — ME.10 Pro")
        self.setMinimumSize(1100, 720)
        self.setStyleSheet(STYLESHEET)

        central = QWidget()
        self.setCentralWidget(central)
        root = QHBoxLayout(central)
        root.setContentsMargins(0, 0, 0, 0)
        root.setSpacing(0)

        # Sidebar
        sidebar = QFrame()
        sidebar.setObjectName("Sidebar")
        sidebar.setFixedWidth(240)
        sb_layout = QVBoxLayout(sidebar)
        sb_layout.setContentsMargins(12, 24, 12, 24)

        logo = QLabel("ME.10")
        logo.setStyleSheet(f"font-size: 24px; font-weight: 800; color: {COLORS['accent_purple']};")
        sb_layout.addWidget(logo)
        app_lbl = QLabel(app_name)
        app_lbl.setObjectName("Subtitle")
        sb_layout.addWidget(app_lbl)
        sb_layout.addSpacing(20)

        self.stack = QStackedWidget()
        for i, (label, _icon) in enumerate(nav_items):
            btn = QPushButton(label)
            btn.setObjectName("NavButton")
            btn.setProperty("active", "false")
            btn.clicked.connect(lambda checked, idx=i: self._navigate(idx))
            self.nav_buttons.append(btn)
            sb_layout.addWidget(btn)
        sb_layout.addStretch()

        ver = QLabel(f"v{ME10_VERSION} · {ME10_BUILD}")
        ver.setObjectName("Subtitle")
        sb_layout.addWidget(ver)

        root.addWidget(sidebar)
        root.addWidget(self.stack, 1)

        if nav_items:
            self._navigate(0)

    def add_page(self, widget: QWidget) -> None:
        self.stack.addWidget(widget)

    def _navigate(self, index: int) -> None:
        self.stack.setCurrentIndex(index)
        for i, btn in enumerate(self.nav_buttons):
            btn.setProperty("active", "true" if i == index else "false")
            btn.style().unpolish(btn)
            btn.style().polish(btn)


def create_header(title: str, subtitle: str = "") -> QWidget:
    w = QWidget()
    layout = QVBoxLayout(w)
    layout.setContentsMargins(24, 20, 24, 8)
    t = QLabel(title)
    t.setObjectName("Title")
    layout.addWidget(t)
    if subtitle:
        s = QLabel(subtitle)
        s.setObjectName("Subtitle")
        layout.addWidget(s)
    return w
