#!/usr/bin/env bash
# install-deps.sh — OS packages for Rewired Femboy Edition.
# On Arch/CachyOS delegates to install-gaming-stack.sh (curated Cachy/ALHP/Chaotic).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib/bootstrap.sh
source "$SCRIPT_DIR/lib/bootstrap.sh"
_fe_bootstrap_common "$SCRIPT_DIR"

main() {
  if [[ "${SKIP_DEPS:-0}" == "1" ]]; then
    warn "Skipping system deps (SKIP_DEPS=1)."
    return 0
  fi

  info "Distro: $(detect_distro_id)"

  if command -v pacman >/dev/null 2>&1; then
    export GAMING_PROFILE="${GAMING_PROFILE:-gaming}"
    bash "$SCRIPT_DIR/install-gaming-stack.sh"
    return 0
  fi

  if command -v apt-get >/dev/null 2>&1; then
    info "Installing deps via apt..."
    sudo apt-get update -qq
    sudo apt-get install -y git curl unzip python3 python3-minimal
    command -v steam >/dev/null 2>&1 || warn "Install Steam manually"
    ok "System dependencies installed."
    return 0
  fi

  if command -v dnf >/dev/null 2>&1; then
    info "Installing deps via dnf..."
    sudo dnf install -y git curl unzip python3
    command -v steam >/dev/null 2>&1 || warn "Install Steam manually"
    ok "System dependencies installed."
    return 0
  fi

  warn "Unknown package manager — install manually: git curl unzip python steam"
}

main "$@"
