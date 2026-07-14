#!/usr/bin/env bash
# install-gaming-stack.sh — curated packages from CachyOS / ALHP / Chaotic / AUR.
#
#   bash scripts/install-gaming-stack.sh              # profile rewired
#   GAMING_PROFILE=gaming bash scripts/install-gaming-stack.sh
#   GAMING_PROFILE=tkg bash scripts/install-gaming-stack.sh
#
# Profiles:
#   rewired  — Rewired + unlock deps (default)
#   gaming   — rewired + cachyos-gaming-meta (or picks)
#   tkg      — gaming + proton-tkg from Chaotic-AUR
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib/bootstrap.sh
source "$SCRIPT_DIR/lib/bootstrap.sh"
_fe_bootstrap_common "$SCRIPT_DIR"

CONF="${REPO_ROOT}/config/arch-gaming-stack.conf"
PROFILE="${GAMING_PROFILE:-rewired}"

# shellcheck source=/dev/null
[[ -f "$CONF" ]] && source "$CONF"

has_repo() {
  grep -q "^\[$1\]" /etc/pacman.conf 2>/dev/null
}

has_cachyos_repo() {
  has_repo cachyos || has_repo cachyos-v3 || has_repo cachyos-extra-v3
}

pkg_available() {
  local spec="$1"
  pacman -Sp "$spec" >/dev/null 2>&1
}

install_specs() {
  local label="$1"
  shift
  local specs=("$@")
  local to_install=()
  local spec

  [[ ${#specs[@]} -gt 0 ]] || return 0

  for spec in "${specs[@]}"; do
    [[ -n "$spec" && "$spec" != "#"* ]] || continue
    if pkg_available "$spec"; then
      to_install+=("$spec")
    else
      warn "  skip (not in repos): $spec"
    fi
  done

  if [[ ${#to_install[@]} -eq 0 ]]; then
    warn "Nothing to install for: $label"
    return 0
  fi

  info "Installing $label (${#to_install[@]} pkgs)..."
  if command -v shelly >/dev/null 2>&1; then
    shelly install "${to_install[@]}" --no-confirm
  else
    sudo pacman -S --needed --noconfirm "${to_install[@]}"
  fi
}

install_cachyos_meta() {
  if ! has_cachyos_repo; then
    warn "No [cachyos] repo — skip cachyos-gaming-meta (CachyOS repo or cachyos-mirrorlist required)"
    return 1
  fi
  local meta
  for meta in "${CACHYOS_META[@]}"; do
    if pkg_available "$meta" || pkg_available "cachyos/$meta"; then
      install_specs "CachyOS meta" "$meta"
      return 0
    fi
  done
  return 1
}

install_from_list_with_repo() {
  local repo="$1"
  local label="$2"
  shift 2
  local pkgs=("$@")
  local specs=()
  local p

  has_repo "$repo" || { warn "Repo [$repo] not enabled — skip $label"; return 0; }

  for p in "${pkgs[@]}"; do
    [[ -n "$p" ]] || continue
    if pkg_available "${repo}/${p}"; then
      specs+=("${repo}/${p}")
    elif pkg_available "$p"; then
      specs+=("$p")
    else
      warn "  skip: $p (not in $repo)"
    fi
  done

  install_specs "$label" "${specs[@]}"
}

install_aur_optional() {
  local pkgs=("${AUR_OPTIONAL[@]}")
  [[ ${#pkgs[@]} -gt 0 ]] || return 0
  if ! command -v shelly >/dev/null 2>&1; then
    warn "Shelly not found — skip AUR optional packages"
    return 0
  fi
  info "AUR optional (Shelly, may build once)..."
  for p in "${pkgs[@]}"; do
    shelly install "$p" --no-confirm 2>/dev/null || warn "  AUR skip: $p"
  done
}

sync_dbs() {
  if command -v shelly >/dev/null 2>&1; then
    shelly sync --no-confirm 2>/dev/null || shelly sync || true
  fi
  sudo pacman -Sy --noconfirm 2>/dev/null || pacman -Sy --noconfirm
}

profile_rewired() {
  install_specs "Rewired core" "${REWIRED_CORE[@]}"
  install_specs "Unlock stack (enter-the-wired)" "${UNLOCK_STACK[@]}"
}

profile_gaming() {
  profile_rewired
  if ! install_cachyos_meta; then
    install_specs "CachyOS gaming picks" "${CACHYOS_PICKS[@]}"
  fi
}

profile_tkg() {
  profile_gaming
  install_from_list_with_repo chaotic-aur "Chaotic *-tkg" "${CHAOTIC_TKG[@]}"
  info "Tip: linux-tkg / nvidia-tkg — install manually if needed: pacman -S chaotic-aur/linux-tkg-..."
  warn "Do not mix proton-tkg and proton-cachyos-slr as default — pick one in Steam."
}

main() {
  command -v pacman >/dev/null 2>&1 || die "pacman required (Arch/CachyOS)"

  info "Gaming stack profile: $PROFILE · distro: $(detect_distro_id)"
  sync_dbs

  case "$PROFILE" in
    rewired) profile_rewired ;;
    gaming)  profile_gaming ;;
    tkg)     profile_tkg ;;
    *)
      die "Unknown GAMING_PROFILE=$PROFILE (rewired|gaming|tkg)"
      ;;
  esac

  install_aur_optional

  ok "Gaming stack ($PROFILE) done."
  info "Rewired install continues separately — this only installs OS packages."
}

main "$@"
