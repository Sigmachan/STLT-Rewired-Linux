#!/usr/bin/env bash
# setup-arch-repos.sh — Chaotic-AUR + ALHP (optimized binary repos, Arch/CachyOS).
# Idempotent. Does NOT touch UPM or compile random AUR — ALHP keyring via Shelly/pacman once.
#
#   sudo bash scripts/setup-arch-repos.sh
#   ALHP_LEVEL=v4 sudo bash scripts/setup-arch-repos.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/bootstrap.sh
source "$SCRIPT_DIR/lib/bootstrap.sh"
_fe_bootstrap_common "$SCRIPT_DIR"

CHAOTIC_KEY=3056513887B78AEB
CHAOTIC_KEYRING_URL="https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst"
CHAOTIC_MIRRORLIST_URL="https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst"

need_root() {
  [[ "${EUID:-$(id -u)}" -eq 0 ]] || die "Run as root: sudo bash scripts/setup-arch-repos.sh"
}

detect_alhp_level() {
  if [[ -n "${ALHP_LEVEL:-}" ]]; then
    echo "$ALHP_LEVEL"
    return 0
  fi
  local from_makepkg
  from_makepkg="$(grep -oE 'x86-64-v[234]' /etc/makepkg.conf 2>/dev/null | head -1 || true)"
  if [[ -n "$from_makepkg" ]]; then
    echo "${from_makepkg#x86-64-}"
    return 0
  fi
  if grep -q avx512 /proc/cpuinfo 2>/dev/null; then echo v4; return 0; fi
  if grep -Eq 'avx2' /proc/cpuinfo 2>/dev/null; then echo v3; return 0; fi
  echo v2
}

install_pkg() {
  local pkgs=("$@")
  if command -v shelly >/dev/null 2>&1; then
    shelly install "${pkgs[@]}" --no-confirm
    return 0
  fi
  pacman -S --needed --noconfirm "${pkgs[@]}"
}

setup_chaotic_aur() {
  if grep -q '^\[chaotic-aur\]' /etc/pacman.conf 2>/dev/null; then
    ok "Chaotic-AUR already in pacman.conf"
    return 0
  fi
  info "Enabling Chaotic-AUR (prebuilt AUR binaries)..."
  pacman-key --recv-key "$CHAOTIC_KEY" --keyserver keyserver.ubuntu.com 2>/dev/null \
    || pacman-key --recv-key "$CHAOTIC_KEY" --keyserver keys.openpgp.org 2>/dev/null \
    || pacman-key --recv-key "$CHAOTIC_KEY"
  pacman-key --lsign-key "$CHAOTIC_KEY"
  pacman -U --noconfirm "$CHAOTIC_KEYRING_URL" "$CHAOTIC_MIRRORLIST_URL"
  printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' >> /etc/pacman.conf
  ok "Chaotic-AUR enabled"
}

setup_alhp_packages() {
  if pacman -Qi alhp-keyring >/dev/null 2>&1 && pacman -Qi alhp-mirrorlist >/dev/null 2>&1; then
    ok "alhp-keyring + alhp-mirrorlist already installed"
    return 0
  fi
  info "Installing ALHP keyring + mirrorlist..."
  pacman -Sy --noconfirm
  if ! install_pkg alhp-keyring alhp-mirrorlist; then
    warn "Could not install alhp-keyring via pacman/Shelly."
    warn "Try: shelly install alhp-keyring alhp-mirrorlist --no-confirm"
    return 1
  fi
  ok "ALHP packages installed"
}

setup_alhp_repos() {
  local level="$1"
  if grep -q "^\[core-x86-64-${level}\]" /etc/pacman.conf 2>/dev/null; then
    ok "ALHP repos (x86-64-${level}) already in pacman.conf"
    return 0
  fi
  info "Adding ALHP x86-64-${level} repos above [core]..."
  cp -a /etc/pacman.conf "/etc/pacman.conf.rewired-backup-$(date +%Y%m%d-%H%M%S)"
  awk -v level="$level" '
    /^\[core\]/ && !done {
      print "[core-x86-64-" level "]"
      print "Include = /etc/pacman.d/alhp-mirrorlist"
      print ""
      print "[extra-x86-64-" level "]"
      print "Include = /etc/pacman.d/alhp-mirrorlist"
      print ""
      print "[multilib-x86-64-" level "]"
      print "Include = /etc/pacman.d/alhp-mirrorlist"
      print ""
      done = 1
    }
    { print }
  ' /etc/pacman.conf > /etc/pacman.conf.new
  mv /etc/pacman.conf.new /etc/pacman.conf
  ok "ALHP repos configured (x86-64-${level})"
}

sync_repos() {
  info "Syncing package databases..."
  if command -v shelly >/dev/null 2>&1; then
    shelly sync --no-confirm 2>/dev/null || shelly sync || true
  fi
  pacman -Sy --noconfirm
  ok "Repositories synced"
}

main() {
  need_root
  command -v pacman >/dev/null 2>&1 || die "pacman not found — Arch/CachyOS only"

  local level
  level="$(detect_alhp_level)"
  info "Distro: $(detect_distro_id) · ALHP level: x86-64-${level}"

  setup_chaotic_aur
  setup_alhp_packages || true
  setup_alhp_repos "$level"
  sync_repos

  echo
  ok "Arch repos ready: Chaotic-AUR + ALHP (x86-64-${level})"
  info "Install curated packages: GAMING_PROFILE=gaming bash scripts/install-gaming-stack.sh"
  info "Or full install.sh (runs gaming stack by default on Arch)"
}

main "$@"
