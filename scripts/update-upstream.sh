#!/usr/bin/env bash
# update-upstream.sh — refresh Rewired stack from upstream (plugin, unlock, Millennium).
# Does NOT run full system upgrade — use shelly upgrade / pacman -Syu for OS packages.
#
#   bash scripts/update-upstream.sh
#   bash scripts/update-upstream.sh --unlock --millennium
#   bash scripts/update-upstream.sh --check   # versions only
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib/bootstrap.sh
source "$SCRIPT_DIR/lib/bootstrap.sh"
_fe_bootstrap_common "$SCRIPT_DIR"

FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
FE_BRANCH="${FE_BRANCH:-main}"
FE_RAW="https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}"
STEAMBREW_INSTALL="https://steambrew.app/install.sh"

DO_PLUGIN=1
DO_UNLOCK=0
DO_MILLENNIUM=0
CHECK_ONLY=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all) DO_PLUGIN=1; DO_UNLOCK=1; DO_MILLENNIUM=1; shift ;;
    --plugin) DO_PLUGIN=1; shift ;;
    --unlock) DO_UNLOCK=1; shift ;;
    --millennium) DO_MILLENNIUM=1; shift ;;
    --check) CHECK_ONLY=1; shift ;;
    -h|--help)
      cat <<'EOF'
Usage: update-upstream.sh [options]

  (default)     Update luatools plugin from latest GitHub release
  --all         Plugin + enter-the-wired + Millennium (steambrew)
  --unlock      Re-run enter-the-wired (SLSsteam + ACCELA)
  --millennium  Re-run steambrew Millennium installer (idempotent)
  --check       Print installed vs upstream versions, no changes

Env: GITHUB_TOKEN, STEAM_PATH, SKIP_MILLENNIUM=1
EOF
      exit 0
      ;;
    *) die "Unknown option: $1" ;;
  esac
done

installed_plugin_version() {
  local steam="$1"
  local pj="$steam/millennium/plugins/luatools/plugin.json"
  [[ -f "$pj" ]] || return 1
  python3 -c "import json; print(json.load(open('$pj'))['version'])" 2>/dev/null
}

latest_github_release() {
  local owner="${FE_REPO%%/*}" repo="${FE_REPO##*/}" tag ver
  local headers=()
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then headers=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  elif [[ -n "${GH_TOKEN:-}" ]]; then headers=(-H "Authorization: Bearer ${GH_TOKEN}"); fi
  tag="$(curl -fsSL "${headers[@]}" "https://api.github.com/repos/${owner}/${repo}/releases/latest" \
    | python3 -c "import json,sys; print(json.load(sys.stdin).get('tag_name',''))" 2>/dev/null || true)"
  ver="${tag#v}"
  [[ -n "$ver" ]] && echo "$ver"
}

print_status() {
  local steam cur lat
  steam="$(detect_steam_root || echo "")"
  info "=== Rewired upstream status ==="
  if [[ -n "$steam" ]]; then
    cur="$(installed_plugin_version "$steam" || echo "?")"
    lat="$(latest_github_release || echo "?")"
    info "Plugin:  installed ${cur} · upstream ${lat}"
    if [[ "$cur" != "?" && "$lat" != "?" && "$cur" == "$lat" ]]; then
      ok "Plugin is up to date"
    elif [[ "$cur" != "?" && "$lat" != "?" ]]; then
      warn "Plugin update available: ${cur} → ${lat}"
    fi
    if find_slssteam_dir >/dev/null 2>&1; then ok "SLSsteam: installed"; else warn "SLSsteam: missing"; fi
    if find_accela_dir >/dev/null 2>&1; then ok "ACCELA: installed"; else warn "ACCELA: missing"; fi
    if millennium_installed "$steam"; then ok "Millennium: installed"; else warn "Millennium: missing"; fi
  else
    warn "Steam not found"
  fi
  if grep -q '^\[chaotic-aur\]' /etc/pacman.conf 2>/dev/null; then
    ok "Chaotic-AUR: enabled"
  else
    warn "Chaotic-AUR: not configured (sudo bash scripts/setup-arch-repos.sh)"
  fi
  if grep -q '^\[core-x86-64-v' /etc/pacman.conf 2>/dev/null; then
    ok "ALHP: enabled"
  else
    warn "ALHP: not configured"
  fi
}

update_plugin() {
  info "Updating Rewired plugin from ${FE_REPO}..."
  if [[ -f "$REPO_ROOT/scripts/deploy.sh" && -d "$REPO_ROOT/backend" ]]; then
    if command -v git >/dev/null 2>&1 && [[ -d "$REPO_ROOT/.git" ]]; then
      info "Git pull in checkout..."
      git -C "$REPO_ROOT" pull --ff-only origin "$FE_BRANCH" 2>/dev/null || warn "git pull skipped"
    fi
    bash "$REPO_ROOT/scripts/deploy.sh"
  elif command -v git >/dev/null 2>&1; then
    local work
    work="$(mktemp -d)"
    _git_clone_repo "$work/repo"
    bash "$work/repo/scripts/deploy.sh"
    rm -rf "$work"
  else
    export SKIP_MILLENNIUM=1 INSTALL_OST_HINT=0 SKIP_DEPS=1
    export REWIRED_OWNER="${FE_REPO%%/*}" REWIRED_REPO="${FE_REPO##*/}"
    curl -fsSL "$FE_RAW/scripts/install.sh" | bash
  fi
  ok "Plugin updated"
}

update_unlock() {
  need_cmd curl
  info "Refreshing unlock stack (enter-the-wired)..."
  curl -fsSL "$ENTER_THE_WIRED_URL" | bash
  ok "Unlock stack refreshed"
}

update_millennium() {
  if [[ "${SKIP_MILLENNIUM:-0}" == "1" ]]; then
    warn "Skipping Millennium (SKIP_MILLENNIUM=1)"
    return 0
  fi
  need_cmd curl
  local steam
  steam="$(detect_steam_root)" || die "Steam not found"
  info "Refreshing Millennium via steambrew (idempotent)..."
  curl -fsSL "$STEAMBREW_INSTALL" | bash
  ok "Millennium refresh done"
}

main() {
  print_status
  if [[ "$CHECK_ONLY" == "1" ]]; then
    exit 0
  fi

  [[ "$DO_PLUGIN" == "1" ]] && update_plugin
  [[ "$DO_UNLOCK" == "1" ]] && update_unlock
  [[ "$DO_MILLENNIUM" == "1" ]] && update_millennium

  if steam="$(detect_steam_root)"; then
    write_rewired_config "$steam"
  fi

  echo
  ok "Upstream update complete."
  info "Launch Steam: rewired"
  print_status
}

main "$@"
