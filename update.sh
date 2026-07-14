#!/usr/bin/env bash
# update.sh — update Femboy Edition plugin (+ optional unlock refresh).
set -euo pipefail

_fe_via_pipe() {
  [[ -z "${BASH_SOURCE:-}" || ${#BASH_SOURCE[@]} -eq 0 || "${BASH_SOURCE[0]:-}" == "-" ]]
}

if _fe_via_pipe; then
  FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
  FE_BRANCH="${FE_BRANCH:-main}"
  FE_RAW="https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}"
  WORK_DIR="$(mktemp -d)"
  trap 'rm -rf "$WORK_DIR"' EXIT
  auth=()
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then auth=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  elif [[ -n "${GH_TOKEN:-}" ]]; then auth=(-H "Authorization: Bearer ${GH_TOKEN}"); fi
  curl -fsSL "${auth[@]}" "$FE_RAW/scripts/lib/common.sh" -o "$WORK_DIR/common.sh"
  source "$WORK_DIR/common.sh"
  REPO_ROOT="$WORK_DIR"
else
  REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  source "$REPO_ROOT/scripts/lib/common.sh"
fi

main() {
  if [[ -f "$REPO_ROOT/scripts/deploy.sh" && -d "$REPO_ROOT/backend" ]]; then
    info "Updating from local checkout..."
    bash "$REPO_ROOT/scripts/deploy.sh"
  elif command -v git >/dev/null 2>&1; then
    work="$(mktemp -d)"
    _git_clone_repo "$work/repo"
    bash "$work/repo/scripts/deploy.sh"
    rm -rf "$work"
  else
    export SKIP_MILLENNIUM=1 INSTALL_OST_HINT=0
    export REWIRED_OWNER="${FE_REPO%%/*}" REWIRED_REPO="${FE_REPO##*/}"
    curl -fsSL "$FE_RAW/scripts/install.sh" | bash
  fi

  if [[ "${REFRESH_UNLOCK:-0}" == "1" ]]; then
    warn "Re-running enter-the-wired (REFRESH_UNLOCK=1)..."
    curl -fsSL "$ENTER_THE_WIRED_URL" | bash
  fi

  if steam="$(detect_steam_root)"; then
    write_rewired_config "$steam"
  fi

  ok "Update complete. Launch: rewired"
}

main "$@"
