#!/bin/bash
# ZSH, Starship, ME terminal commands
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Configuring ME.10 shell environment..."

SKEL="/etc/skel"

# Default shell zsh
if command -v zsh &>/dev/null; then
  chsh -s "$(which zsh)" 2>/dev/null || true
fi

# Oh My Zsh — lightweight install for skel
export RUNZSH=no
export CHSH=no
if [[ ! -d /usr/share/oh-my-zsh ]]; then
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git /usr/share/oh-my-zsh 2>/dev/null || true
fi

cat > "${SKEL}/.zshrc" <<'EOF'
export ZSH="/usr/share/oh-my-zsh"
ZSH_THEME=""
plugins=(git sudo command-not-found)
source $ZSH/oh-my-zsh.sh

# ME.10
export ME10_VERSION="1.0"
eval "$(starship init zsh 2>/dev/null)" || true

me_welcome() {
  command -v fastfetch &>/dev/null && fastfetch --config ~/.config/fastfetch.jsonc 2>/dev/null
  echo ""
  echo "  Welcome to ME.10 Pro — Type me-help for commands"
  echo ""
}
me_welcome

alias ll='ls -alF'
alias mefiles='dolphin'
alias mestore='discover'
EOF

# Starship
mkdir -p "${SKEL}/.config"
cp "${ME10_SRC}/configs/shell/starship.toml" "${SKEL}/.config/starship.toml" 2>/dev/null || true
cp "${ME10_SRC}/configs/shell/fastfetch.jsonc" "${SKEL}/.config/fastfetch.jsonc" 2>/dev/null || true

# Install bin scripts
for script in mefetch me-info me-theme me-update me-performance me-gaming me-help; do
  [[ -f "${ME10_SRC}/scripts/bin/${script}" ]] && \
    install -m 755 "${ME10_SRC}/scripts/bin/${script}" "/usr/local/bin/${script}"
done

echo "ME.10 shell configured."
