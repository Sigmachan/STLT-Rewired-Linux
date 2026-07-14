#!/usr/bin/env bash
# Update Rewired plugin (and optionally re-check unlock stack).
set -euo pipefail

if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  # shellcheck source=scripts/lib/common.sh
  source "$REPO_ROOT/scripts/lib/common.sh"
else
  FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
  FE_BRANCH="${FE_BRANCH:-main}"
  WORK_DIR="$(mktemp -d)"
  trap 'rm -rf "$WORK_DIR"' EXIT
  curl -fsSL "https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}/scripts/lib/common.sh" -o "$WORK_DIR/common.sh"
  # shellcheck source=/dev/null
  source "$WORK_DIR/common.sh"
fi

PLUGIN_UPDATE_URL="${PLUGIN_UPDATE_URL:-https://raw.githubusercontent.com/${REWIRED_OWNER}/${PLUGIN_REPO}/main/scripts/update.sh}"

main() {
  info "Updating Rewired plugin from ${PLUGIN_REPO}..."
  export REWIRED_OWNER PLUGIN_REPO STEAM_PATH="${STEAM_PATH:-}"
  curl -fsSL "$PLUGIN_UPDATE_URL" | bash

  if [[ "${REFRESH_UNLOCK:-0}" == "1" ]]; then
    warn "Re-running enter-the-wired (REFRESH_UNLOCK=1)..."
    curl -fsSL "$ENTER_THE_WIRED_URL" | bash
  fi

  if steam="$(detect_steam_root)"; then
    write_rewired_config "$steam"
  fi

  ok "Update complete. Restart Steam via scripts/launch-steam.sh"
}

main "$@"
