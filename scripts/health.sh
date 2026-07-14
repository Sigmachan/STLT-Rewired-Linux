#!/usr/bin/env bash
# Health check for Linux Rewired stack (unlock + Millennium + plugin).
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
  local steam="" issues=0
  info "Rewired Femboy Edition — health check"
  info "Distro: $(detect_distro_id)"
  echo

  if steam="$(detect_steam_root)"; then
    ok "Steam: $steam"
  else
    warn "Steam: not found (set STEAM_PATH)"
    issues=$((issues + 1))
    steam=""
  fi

  if sls="$(find_slssteam_dir)"; then
    ok "SLSsteam: $sls"
  else
    warn "SLSsteam: not installed"
    issues=$((issues + 1))
  fi

  if accela="$(find_accela_dir)"; then
    ok "ACCELA: $accela"
    if launcher="$(find_accela_launcher)"; then
      ok "ACCELA launcher: $launcher"
    else
      warn "ACCELA launcher: run.sh / launch_debug.sh missing"
      issues=$((issues + 1))
    fi
  else
    warn "ACCELA: not installed"
    issues=$((issues + 1))
  fi

  if [[ -n "$steam" ]]; then
    if steam_has_ld_audit "$steam"; then
      ok "steam.sh: LD_AUDIT patch present"
    else
      warn "steam.sh: LD_AUDIT patch missing (re-run enter-the-wired or SLSsteam installer)"
      issues=$((issues + 1))
    fi

    if millennium_installed "$steam"; then
      ok "Millennium: installed"
    else
      warn "Millennium: not detected"
      issues=$((issues + 1))
    fi

    if plugin_installed "$steam"; then
      ok "luatools plugin: $steam/millennium/plugins/luatools"
    else
      warn "luatools plugin: not installed"
      issues=$((issues + 1))
    fi
  fi

  if [[ -f "$CONFIG_FILE" ]]; then
    ok "Shared config: $CONFIG_FILE"
  else
    warn "Shared config: missing (run install.sh)"
    issues=$((issues + 1))
  fi

  echo
  if [[ "$issues" -eq 0 ]]; then
    ok "All checks passed. Launch Steam via: scripts/launch-steam.sh"
    exit 0
  fi
  warn "$issues issue(s). Fix with: curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash"
  exit 1
}

main "$@"
