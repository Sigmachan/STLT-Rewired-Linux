#!/usr/bin/env bash
# Bootstrap helper: source common.sh locally or fetch from GitHub (curl | bash).
set -euo pipefail

_fe_bootstrap_common() {
  local script_dir="${1:-}"
  FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
  FE_BRANCH="${FE_BRANCH:-main}"
  FE_RAW="https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}"

  if [[ -n "$script_dir" && -f "$script_dir/lib/common.sh" ]]; then
    # shellcheck source=lib/common.sh
    source "$script_dir/lib/common.sh"
    return 0
  fi

  local work
  work="$(mktemp -d)"
  trap 'rm -rf "$work"' RETURN
  curl -fsSL "$FE_RAW/scripts/lib/common.sh" -o "$work/common.sh"
  # shellcheck source=/dev/null
  source "$work/common.sh"
}
