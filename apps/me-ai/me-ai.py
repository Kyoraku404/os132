#!/usr/bin/env python3
"""ME AI — assistant interface with offline placeholder and API-ready config."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "me-common"))

from PyQt6.QtWidgets import (
    QApplication, QMainWindow, QWidget, QVBoxLayout, QHBoxLayout,
    QLabel, QPushButton, QTextEdit, QLineEdit, QListWidget,
)
from me_ui import apply_me10_theme, STYLESHEET, COLORS, GlassCard

CONFIG = Path.home() / ".config" / "me-ai" / "config.json"

RESPONSES = {
    "general": "I'm ME AI, your ME.10 assistant. Configure an API key in Settings for full AI responses.",
    "gaming": "Enable Gaming Mode from ME Gaming Center. Use MangoHud (Shift+F12) for FPS overlay.",
    "terminal": "Try: me-help, mefetch, me-theme, me-update. ME Terminal uses ZSH + Starship.",
    "linux": "ME.10 is based on Ubuntu 24.04 LTS with KDE Plasma. Updates via ME Update Center.",
    "creator": "OBS Studio, Krita, and Kdenlive are preinstalled for creators.",
}


def load_config() -> dict:
    if CONFIG.exists():
        return json.loads(CONFIG.read_text())
    return {"api_key": "", "provider": "offline", "model": "placeholder"}


def save_config(cfg: dict) -> None:
    CONFIG.parent.mkdir(parents=True, exist_ok=True)
    CONFIG.write_text(json.dumps(cfg, indent=2))


class MEAIWindow(QMainWindow):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("ME AI — ME.10 Pro")
        self.setMinimumSize(900, 600)
        self.setStyleSheet(STYLESHEET)
        self.cfg = load_config()
        self.mode = "general"

        central = QWidget()
        self.setCentralWidget(central)
        root = QHBoxLayout(central)

        sidebar = GlassCard()
        sidebar.setFixedWidth(220)
        sb = QVBoxLayout(sidebar)
        sb.addWidget(QLabel("ME AI"))
        self.modes = QListWidget()
        for m in ["General", "Gaming Coach", "Terminal Helper", "Linux Helper", "Creator Assistant", "Settings"]:
            self.modes.addItem(m)
        self.modes.currentRowChanged.connect(self.on_mode)
        sb.addWidget(self.modes)
        for prompt in ["Open ME Settings", "Enable gaming mode", "Check updates", "System info"]:
            b = QPushButton(prompt)
            b.clicked.connect(lambda _, p=prompt: self.send_prompt(p))
            sb.addWidget(b)

        main = QVBoxLayout()
        self.chat = QTextEdit()
        self.chat.setReadOnly(True)
        self.chat.append("<b>ME AI</b> — Welcome to ME.10 Pro assistant (offline mode)")
        self.input = QLineEdit()
        self.input.setPlaceholderText("Ask ME AI anything…")
        self.input.returnPressed.connect(self.send)
        send = QPushButton("Send")
        send.setObjectName("Accent")
        send.clicked.connect(self.send)
        row = QHBoxLayout()
        row.addWidget(self.input)
        row.addWidget(send)
        main.addWidget(self.chat, 1)
        main.addLayout(row)

        self.api_key = QLineEdit()
        self.api_key.setPlaceholderText("API key (optional)")
        self.api_key.setEchoMode(QLineEdit.EchoMode.Password)
        self.api_key.setText(self.cfg.get("api_key", ""))
        save = QPushButton("Save API Key")
        save.clicked.connect(self.save_key)
        main.addWidget(self.api_key)
        main.addWidget(save)

        root.addWidget(sidebar)
        root.addLayout(main, 1)

    def on_mode(self, row: int):
        modes = ["general", "gaming", "terminal", "linux", "creator", "settings"]
        if row < len(modes):
            self.mode = modes[row]

    def send_prompt(self, text: str):
        self.input.setText(text)
        self.send()

    def respond(self, msg: str) -> str:
        low = msg.lower()
        if self.cfg.get("api_key") and self.cfg.get("provider") != "offline":
            return f"[API mode] Configure provider in ~/.config/me-ai/config.json — query: {msg}"
        if "gaming" in low or self.mode == "gaming":
            return RESPONSES["gaming"]
        if "terminal" in low or "command" in low:
            return RESPONSES["terminal"]
        if "update" in low:
            return "Open ME Update Center or run: me-update check"
        if "settings" in low:
            return "Launch ME Settings with Super+I or me-settings command."
        return RESPONSES.get(self.mode, RESPONSES["general"])

    def send(self):
        msg = self.input.text().strip()
        if not msg:
            return
        self.chat.append(f"<span style='color:{COLORS['accent_blue']}'>You:</span> {msg}")
        self.chat.append(f"<span style='color:{COLORS['accent_purple']}'>ME AI:</span> {self.respond(msg)}")
        self.input.clear()

    def save_key(self):
        self.cfg["api_key"] = self.api_key.text()
        save_config(self.cfg)
        self.chat.append("<i>API key saved locally.</i>")


def main():
    app = QApplication(sys.argv)
    apply_me10_theme(app)
    win = MEAIWindow()
    win.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
