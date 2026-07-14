#!/usr/bin/env bash
# Launch Steam through the Linux unlock stack (ACCELA-style).
set -euo pipefail

_fe_via_pipe() {
  [[ -z "${BASH_SOURCE:-}" || ${#BASH_SOURCE[@]} -eq 0 || "${BASH_SOURCE[0]:-}" == "-" ]]
}

if _fe_via_pipe; then
  FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
  FE_BRANCH="${FE_BRANCH:-main}"
  FE_RAW="https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}"
  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
  curl -fsSL "$FE_RAW/scripts/lib/common.sh" -o "$work/common.sh"
  # shellcheck source=/dev/null
  source "$work/common.sh"
else
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  # shellcheck source=lib/bootstrap.sh
  source "$SCRIPT_DIR/lib/bootstrap.sh"
  _fe_bootstrap_common "$SCRIPT_DIR"
fi

main() {
  local steam launcher
  steam="$(detect_steam_root)" || die "Steam not found. Set STEAM_PATH."

  if launcher="$(find_accela_launcher)"; then
    info "Launching via ACCELA: $launcher"
    exec bash "$launcher"
  fi

  if ! find_slssteam_dir >/dev/null; then
    die "SLSsteam not installed. Run install.sh first."
  fi

  if ! steam_has_ld_audit "$steam"; then
    warn "steam.sh lacks LD_AUDIT — attempting plain steam.sh (unlock may not load)"
  fi

  info "Launching Steam: $steam/steam.sh"
  exec "$steam/steam.sh" "$@"
}

main "$@"
