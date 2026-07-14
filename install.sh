#!/usr/bin/env bash
# STLT-Rewired — Femboy Edition (Linux)
# One-shot: enter-the-wired (SLSsteam + ACCELA) + Millennium + Rewired plugin.
#
#   curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
#
# Env:
#   SKIP_UNLOCK=1      Skip enter-the-wired (unlock stack only)
#   SKIP_PLUGIN=1      Skip Millennium + luatools plugin
#   SKIP_MILLENNIUM=1  Passed to plugin installer
#   STEAM_PATH=...     Override Steam root
#   GITHUB_TOKEN=...   Higher GitHub API rate limit for plugin zip
set -euo pipefail

FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
FE_BRANCH="${FE_BRANCH:-main}"
FE_RAW="https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}"

if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  # shellcheck source=scripts/lib/common.sh
  source "$REPO_ROOT/scripts/lib/common.sh"
else
  WORK_DIR="$(mktemp -d)"
  trap 'rm -rf "$WORK_DIR"' EXIT
  curl -fsSL "$FE_RAW/scripts/lib/common.sh" -o "$WORK_DIR/common.sh"
  # shellcheck source=/dev/null
  source "$WORK_DIR/common.sh"
  REPO_ROOT="$WORK_DIR"
fi

banner() {
  cat <<'EOF'
  ╭──────────────────────────────────────────╮
  │  STLT-Rewired — Femboy Edition (Linux)   │
  │  arch btw · enter-the-wired · luatools   │
  ╰──────────────────────────────────────────╯
EOF
}

install_unlock_stack() {
  if [[ "${SKIP_UNLOCK:-0}" == "1" ]]; then
    warn "Skipping unlock stack (SKIP_UNLOCK=1)."
    return 0
  fi
  need_cmd curl
  need_cmd bash
  info "Installing unlock stack (enter-the-wired: SLSsteam + ACCELA)..."
  curl -fsSL "$ENTER_THE_WIRED_URL" | bash
  ok "Unlock stack step finished."
}

install_plugin_stack() {
  if [[ "${SKIP_PLUGIN:-0}" == "1" ]]; then
    warn "Skipping plugin stack (SKIP_PLUGIN=1)."
    return 0
  fi

  need_cmd bash
  export STEAM_PATH="${STEAM_PATH:-}"
  export SKIP_MILLENNIUM="${SKIP_MILLENNIUM:-0}"

  if [[ -f "$REPO_ROOT/scripts/deploy.sh" && -d "$REPO_ROOT/backend" ]]; then
    info "Deploying Rewired from local checkout..."
    bash "$REPO_ROOT/scripts/deploy.sh"
    if [[ "$SKIP_MILLENNIUM" != "1" ]]; then
      local steam
      steam="$(detect_steam_root)" || true
      if [[ -n "$steam" ]] && ! millennium_installed "$steam"; then
        need_cmd curl
        info "Installing Millennium via steambrew.app..."
        curl -fsSL "https://steambrew.app/install.sh" | bash
      fi
    fi
    ok "Plugin stack step finished (local deploy)."
    return 0
  fi

  local work=""
  if command -v git >/dev/null 2>&1; then
    need_cmd git
    work="$(mktemp -d)"
    info "Cloning ${FE_REPO} (shallow) for plugin deploy..."
    git clone --depth 1 --branch "$FE_BRANCH" "https://github.com/${FE_REPO}.git" "$work/repo"
    bash "$work/repo/scripts/deploy.sh"
    if [[ "$SKIP_MILLENNIUM" != "1" ]]; then
      local steam
      steam="$(detect_steam_root)" || true
      if [[ -n "$steam" ]] && ! millennium_installed "$steam"; then
        need_cmd curl
        curl -fsSL "https://steambrew.app/install.sh" | bash
      fi
    fi
    rm -rf "$work"
    ok "Plugin stack step finished (git clone deploy)."
    return 0
  fi

  need_cmd curl
  info "Installing Millennium + Rewired plugin from release zip..."
  export REWIRED_OWNER="${FE_REPO%%/*}" REWIRED_REPO="${FE_REPO##*/}" PLUGIN_ASSET
  export INSTALL_OST_HINT=0
  curl -fsSL "$PLUGIN_INSTALL_URL" | bash
  ok "Plugin stack step finished."
}

install_desktop_entry() {
  if [[ "${SKIP_DESKTOP:-0}" == "1" ]]; then
    return 0
  fi
  local apps_dir="$HOME/.local/share/applications"
  mkdir -p "$apps_dir"
  cat >"$apps_dir/rewired-femboy-steam.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Steam (Rewired)
Comment=Launch Steam with SLSsteam/ACCELA + Millennium luatools
Exec=bash -lc 'curl -fsSL ${FE_RAW}/scripts/launch-steam.sh | bash'
Icon=steam
Terminal=false
Categories=Game;
StartupNotify=true
EOF
  ok "Desktop entry -> $apps_dir/rewired-femboy-steam.desktop"
}

main() {
  local steam
  banner
  info "Detected distro: $(detect_distro_id)"
  echo

  install_unlock_stack
  install_plugin_stack

  steam="$(detect_steam_root)" || die "Steam not found after install. Set STEAM_PATH and re-run."
  write_rewired_config "$steam"
  install_desktop_entry

  echo
  ok "Femboy Edition install complete."
  info "Run health check: bash scripts/health.sh (or curl .../scripts/health.sh | bash)"
  info "Launch Steam:     bash scripts/launch-steam.sh"
  warn "Always start Steam through Rewired/ACCELA — not the plain desktop shortcut — so LD_AUDIT loads."
}

main "$@"
