#!/bin/bash
# Install ME.10 custom applications
set -euo pipefail
ME10_SRC="${ME10_SRC:-/opt/me10-src}"

echo "Installing ME.10 applications..."

INSTALL_ROOT="/opt/me10"
mkdir -p "${INSTALL_ROOT}/apps" "${INSTALL_ROOT}/bin" "${INSTALL_ROOT}/lib"

# Copy app sources
if [[ -d "${ME10_SRC}/apps" ]]; then
  rsync -a "${ME10_SRC}/apps/" "${INSTALL_ROOT}/apps/"
fi

# Python shared library path
cat > "${INSTALL_ROOT}/apps/me-common.pth" <<EOF
${INSTALL_ROOT}/apps/me-common
EOF

# Install each app
for app_dir in me-settings me-gaming-center me-ai me-security me-update-center me-performance; do
  src="${INSTALL_ROOT}/apps/${app_dir}"
  [[ -d "$src" ]] || continue
  chmod +x "${src}"/*.py 2>/dev/null || true
  chmod +x "${src}"/*.sh 2>/dev/null || true
done

# Binaries on PATH
cat > /usr/local/bin/me-settings <<'EOF'
#!/bin/bash
exec python3 /opt/me10/apps/me-settings/me-settings.py "$@"
EOF
cat > /usr/local/bin/me-gaming-center <<'EOF'
#!/bin/bash
exec python3 /opt/me10/apps/me-gaming-center/me-gaming-center.py "$@"
EOF
cat > /usr/local/bin/me-ai <<'EOF'
#!/bin/bash
exec python3 /opt/me10/apps/me-ai/me-ai.py "$@"
EOF
cat > /usr/local/bin/me-security <<'EOF'
#!/bin/bash
exec python3 /opt/me10/apps/me-security/me-security.py "$@"
EOF
cat > /usr/local/bin/me-update-center <<'EOF'
#!/bin/bash
exec python3 /opt/me10/apps/me-update-center/me-update-center.py "$@"
EOF
cat > /usr/local/bin/me-performance <<'EOF'
#!/bin/bash
exec python3 /opt/me10/apps/me-performance/me-performance.py "$@"
EOF

for bin in me-settings me-gaming-center me-ai me-security me-update-center me-performance; do
  chmod +x "/usr/local/bin/${bin}"
done

# CLI tools
install -m 755 "${ME10_SRC}/scripts/bin/mefetch" /usr/local/bin/mefetch 2>/dev/null || true
install -m 755 "${ME10_SRC}/scripts/bin/me-info" /usr/local/bin/me-info 2>/dev/null || true
install -m 755 "${ME10_SRC}/scripts/bin/me-theme" /usr/local/bin/me-theme 2>/dev/null || true
install -m 755 "${ME10_SRC}/scripts/bin/me-update" /usr/local/bin/me-update 2>/dev/null || true
install -m 755 "${ME10_SRC}/scripts/bin/me-performance" /usr/local/bin/me-performance 2>/dev/null || true
install -m 755 "${ME10_SRC}/scripts/bin/me-gaming" /usr/local/bin/me-gaming 2>/dev/null || true
install -m 755 "${ME10_SRC}/scripts/bin/me-help" /usr/local/bin/me-help 2>/dev/null || true

# Desktop entries
mkdir -p /usr/share/applications
for desktop in "${ME10_SRC}/apps/desktop/"*.desktop; do
  [[ -f "$desktop" ]] && cp "$desktop" /usr/share/applications/
done
update-desktop-database /usr/share/applications 2>/dev/null || true

# Gaming center script
install -m 755 "${ME10_SRC}/configs/gaming/gaming-mode.sh" /opt/me10/bin/gaming-mode.sh 2>/dev/null || true

echo "ME.10 applications installed."
