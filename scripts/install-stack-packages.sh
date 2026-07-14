#!/usr/bin/env bash
# install-stack-packages.sh — curated useful packages (AUR → chaotic → cachy → extra).
#
#   bash scripts/install-stack-packages.sh
#   STACK_PROFILE=gaming bash scripts/install-stack-packages.sh
#   STACK_PROFILE=tkg bash scripts/install-stack-packages.sh --list
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/bootstrap.sh
source "$SCRIPT_DIR/lib/bootstrap.sh"
_fe_bootstrap_common "$SCRIPT_DIR"

MANIFEST="${MANIFEST:-$SCRIPT_DIR/packages/rewired-stack.tsv}"
STACK_PROFILE="${STACK_PROFILE:-gaming}"
LIST_ONLY=0
DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --list) LIST_ONLY=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --profile) STACK_PROFILE="${2:-gaming}"; shift 2 ;;
    -h|--help)
      cat <<'EOF'
Curated Rewired stack packages (AUR first, then chaotic/cachy/extra).

Profiles:
  core     — git curl steam python only
  gaming   — core + gamemode mangohud vulkan (default)
  tkg      — gaming + proton-tkg + optional cachy kernel
  full     — gaming + tkg + aur-tools + optional extras

  bash scripts/install-stack-packages.sh --list
  STACK_PROFILE=tkg bash scripts/install-stack-packages.sh
EOF
      exit 0
      ;;
    *) die "Unknown option: $1" ;;
  esac
done

profile_matches() {
  local tag="$1"
  case "$STACK_PROFILE" in
    core)   [[ "$tag" == "core" ]] ;;
    gaming) [[ "$tag" == "core" || "$tag" == "gaming" ]] ;;
    tkg)    [[ "$tag" == "core" || "$tag" == "gaming" || "$tag" == "tkg" ]] ;;
    full)   true ;;
    *) die "Unknown STACK_PROFILE: $STACK_PROFILE (core|gaming|tkg|full)" ;;
  esac
}

_pkg_installed() {
  pacman -Qi "$1" >/dev/null 2>&1
}

_try_aur() {
  local pkg="$1"
  if command -v shelly >/dev/null 2>&1; then
    shelly install "$pkg" --no-confirm && return 0
  fi
  if command -v paru >/dev/null 2>&1; then
    paru -S --needed --noconfirm "$pkg" && return 0
  fi
  if command -v yay >/dev/null 2>&1; then
    yay -S --needed --noconfirm "$pkg" && return 0
  fi
  return 1
}

_try_chaotic() {
  local pkg="$1"
  grep -q '^\[chaotic-aur\]' /etc/pacman.conf 2>/dev/null || return 1
  _pacman_install "chaotic-aur/$pkg" && return 0
  return 1
}

_try_cachy() {
  local pkg="$1"
  _pacman_install "cachyos/$pkg" && return 0
  _pacman_install "$pkg" && return 0
  return 1
}

_try_extra() {
  local pkg="$1"
  _pacman_install "$pkg" && return 0
  return 1
}

_pacman_install() {
  local spec="$1"
  if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    pacman -S --needed --noconfirm "$spec" 2>/dev/null
  else
    sudo pacman -S --needed --noconfirm "$spec" 2>/dev/null
  fi
}

_try_native() {
  local pkg="$1"
  # Flatpak Steam users may skip native steam package
  if [[ "${SKIP_NATIVE_STEAM:-0}" == "1" && "$pkg" == "steam" ]]; then
    return 0
  fi
  _try_extra "$pkg"
}

install_one() {
  local pkg="$1" sources="$2" optional="$3"
  local src

  if _pkg_installed "$pkg"; then
    ok "Already installed: $pkg"
    return 0
  fi

  if [[ "$DRY_RUN" == "1" ]]; then
    info "[dry-run] would install $pkg from [$sources]"
    return 0
  fi

  IFS=',' read -ra ORDER <<< "$sources"
  for src in "${ORDER[@]}"; do
    src="${src// /}"
    case "$src" in
      aur)      _try_aur "$pkg" && { ok "Installed $pkg (AUR)"; return 0; } ;;
      chaotic)  _try_chaotic "$pkg" && { ok "Installed $pkg (chaotic-aur)"; return 0; } ;;
      cachy)    _try_cachy "$pkg" && { ok "Installed $pkg (cachy/extra)"; return 0; } ;;
      extra)    _try_extra "$pkg" && { ok "Installed $pkg (extra)"; return 0; } ;;
      native)   _try_native "$pkg" && { ok "Installed $pkg"; return 0; } ;;
      *) warn "Unknown source '$src' for $pkg" ;;
    esac
  done

  if [[ "$optional" == "1" ]]; then
    warn "Optional skipped: $pkg"
    return 0
  fi
  warn "Failed: $pkg (tried: $sources)"
  return 1
}

list_manifest() {
  info "Profile: $STACK_PROFILE · manifest: $MANIFEST"
  printf '%-24s %-20s %s\n' "PACKAGE" "SOURCES" "TAG"
  while IFS=$'\t' read -r pkg sources optional tag; do
    [[ -z "$pkg" || "$pkg" =~ ^# ]] && continue
    profile_matches "$tag" || continue
    printf '%-24s %-20s %s\n' "$pkg" "$sources" "$tag"
  done < "$MANIFEST"
}

main() {
  command -v pacman >/dev/null 2>&1 || die "pacman not found — Arch/CachyOS only"
  [[ -f "$MANIFEST" ]] || die "Missing manifest: $MANIFEST"

  if [[ "$LIST_ONLY" == "1" ]]; then
    list_manifest
    exit 0
  fi

  info "Rewired stack install · profile=$STACK_PROFILE · AUR → chaotic → cachy → extra"
  info "Distro: $(detect_distro_id)"

  if command -v shelly >/dev/null 2>&1; then
    shelly sync --no-confirm 2>/dev/null || shelly sync || true
  else
    sudo pacman -Sy --noconfirm 2>/dev/null || true
  fi

  local pkg sources optional tag failed=0
  while IFS=$'\t' read -r pkg sources optional tag; do
    [[ -z "$pkg" || "$pkg" =~ ^# ]] && continue
    profile_matches "$tag" || continue
    install_one "$pkg" "$sources" "$optional" || failed=$((failed + 1))
  done < "$MANIFEST"

  echo
  if [[ "$failed" -eq 0 ]]; then
    ok "Stack profile '$STACK_PROFILE' complete."
  else
    warn "$failed required package(s) missing — see warnings above."
  fi
  info "Rewired plugin: rewired update-upstream"
  info "List all: bash scripts/install-stack-packages.sh --list"
}

main "$@"
