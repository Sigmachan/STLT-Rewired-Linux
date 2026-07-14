#!/usr/bin/env bash
# install-deps.sh — OS packages for Rewired Femboy Edition (Shelly / pacman / apt / dnf).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/bootstrap.sh
source "$SCRIPT_DIR/lib/bootstrap.sh"
_fe_bootstrap_common "$SCRIPT_DIR"

DEPS=(git curl unzip python python3 steam)

install_with_shelly() {
  info "Installing deps via Shelly (CachyOS)..."
  shelly sync --no-confirm 2>/dev/null || shelly sync || true
  shelly install "${DEPS[@]}" --no-confirm
}

install_with_pacman() {
  info "Installing deps via pacman..."
  sudo pacman -Sy --noconfirm
  sudo pacman -S --needed --noconfirm "${DEPS[@]}"
}

install_with_apt() {
  info "Installing deps via apt..."
  sudo apt-get update -qq
  sudo apt-get install -y git curl unzip python3 python3-minimal
  if ! command -v steam >/dev/null 2>&1; then
    warn "Steam not in apt — install manually from https://store.steampowered.com/about/"
  fi
}

install_with_dnf() {
  info "Installing deps via dnf..."
  sudo dnf install -y git curl unzip python3
  if ! command -v steam >/dev/null 2>&1; then
    warn "Steam not in dnf — install manually or enable RPM Fusion."
  fi
}

main() {
  if [[ "${SKIP_DEPS:-0}" == "1" ]]; then
    warn "Skipping system deps (SKIP_DEPS=1)."
    return 0
  fi

  info "Distro: $(detect_distro_id)"

  if command -v shelly >/dev/null 2>&1; then
    install_with_shelly
  elif command -v pacman >/dev/null 2>&1; then
    install_with_pacman
  elif command -v apt-get >/dev/null 2>&1; then
    install_with_apt
  elif command -v dnf >/dev/null 2>&1; then
    install_with_dnf
  else
    warn "Unknown package manager — install manually: ${DEPS[*]}"
    return 0
  fi

  ok "System dependencies installed."
}

main "$@"
