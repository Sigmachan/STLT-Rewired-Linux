#!/usr/bin/env bash
# deploy.sh — install Rewired plugin into live Steam Millennium dir (Linux).
#   bash scripts/deploy.sh
#   STEAM_PATH=~/.local/share/Steam bash scripts/deploy.sh
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_NAME="luatools"

info() { printf '\033[36m%s\033[0m\n' "$*"; }
ok() { printf '\033[32m%s\033[0m\n' "$*"; }
warn() { printf '\033[33m%s\033[0m\n' "$*"; }
die() { printf '\033[31m%s\033[0m\n' "$*" >&2; exit 1; }

detect_steam() {
  if [[ -n "${STEAM_PATH:-}" && -d "$STEAM_PATH" ]]; then
    echo "$STEAM_PATH"
    return 0
  fi
  local p
  for p in "$HOME/.steam/root" "$HOME/.steam/steam" "$HOME/.local/share/Steam"; do
    if [[ -d "$p" && -f "$p/steam.sh" ]]; then
      echo "$p"
      return 0
    fi
  done
  return 1
}

main() {
  local steam dst backup_root backup preserved bundle
  steam="$(detect_steam)" || die "Steam not found. Set STEAM_PATH."
  dst="$steam/millennium/plugins/$PLUGIN_NAME"
  backup_root="$steam/millennium/_plugin-backups"
  backup="$backup_root/${PLUGIN_NAME}.backup-$(date +%Y%m%d-%H%M%S)"

  bundle="$REPO_ROOT/scripts/build_webkit_bundle.py"
  if [[ -f "$bundle" ]] && command -v python3 >/dev/null 2>&1; then
    info "Rebuilding webkit bundle..."
    python3 "$bundle"
  fi

  preserved=""
  if [[ -d "$dst/backend/data" ]]; then
    preserved="$(mktemp -d)"
    cp -a "$dst/backend/data" "$preserved/"
  fi

  if [[ -d "$dst" ]]; then
    mkdir -p "$backup_root"
    info "Backing up current plugin -> $backup"
    cp -a "$dst" "$backup"
    rm -rf "$dst"
  fi

  mkdir -p "$dst"
  for name in backend public .millennium plugin.json; do
    [[ -e "$REPO_ROOT/$name" ]] || die "Missing ship artifact: $name"
    cp -a "$REPO_ROOT/$name" "$dst/"
  done

  if [[ -n "$preserved" && -d "$preserved/data" ]]; then
    mkdir -p "$dst/backend/data"
    cp -a "$preserved/data/." "$dst/backend/data/"
    rm -rf "$preserved"
    ok "Preserved backend/data from previous deployment"
  fi

  ok "Deployed Rewired Femboy Edition -> $dst"
  warn "Restart Steam via scripts/launch-steam.sh (SLSsteam/ACCELA must load)."
}

main "$@"
