#!/usr/bin/env bash
# STLT-Rewired — Femboy Edition (Linux)
# One-shot: enter-the-wired (SLSsteam + ACCELA) + Millennium + Rewired plugin.
#
#   curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
#
# Env:
#   SKIP_UNLOCK=1      Skip enter-the-wired
#   SKIP_PLUGIN=1      Skip Millennium + luatools plugin
#   SKIP_MILLENNIUM=1  Skip Millennium install
#   SKIP_CLI=1         Skip ~/.local/bin/rewired helper
#   ENABLE_ARCH_REPOS=1  Chaotic-AUR + ALHP on Arch/CachyOS (default on)
#   INSTALL_STACK=1      Perf packages only (default on)
#   STACK_PROFILE=perf   Only manifest in rewired-stack.tsv (perf-only)
#   STEAM_PATH=...     Override Steam root
#   GITHUB_TOKEN=...   Private repo / API rate limit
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
  # shellcheck source=/dev/null
  source "$WORK_DIR/common.sh"
  REPO_ROOT="$WORK_DIR"
else
  REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  # shellcheck source=scripts/lib/common.sh
  source "$REPO_ROOT/scripts/lib/common.sh"
fi

banner() {
  cat <<'EOF'
  ╭──────────────────────────────────────────╮
  │  STLT-Rewired — Femboy Edition (Linux)   │
  │  arch btw · enter-the-wired · luatools   │
  ╰──────────────────────────────────────────╯
EOF
}

install_arch_repos() {
  if [[ "${ENABLE_ARCH_REPOS:-1}" != "1" ]]; then
    warn "Skipping Chaotic-AUR + ALHP (ENABLE_ARCH_REPOS=0)."
    return 0
  fi
  local id
  id="$(detect_distro_id)"
  if [[ "$id" != *arch* && "$id" != "cachyos" && "$id" != "arch" ]]; then
    return 0
  fi
  if ! command -v pacman >/dev/null 2>&1; then
    return 0
  fi
  if [[ -f "$REPO_ROOT/scripts/setup-arch-repos.sh" ]]; then
    info "Setting up Chaotic-AUR + ALHP (optimized repos)..."
    sudo bash "$REPO_ROOT/scripts/setup-arch-repos.sh" || warn "Arch repos setup failed — continue manually: rewired repos"
  else
    curl -fsSL "$FE_RAW/scripts/setup-arch-repos.sh" | sudo bash || warn "Arch repos setup failed"
  fi
}

install_system_deps() {
  if [[ "${SKIP_DEPS:-0}" == "1" ]]; then
    warn "Skipping system deps (SKIP_DEPS=1)."
    return 0
  fi
  if [[ -f "$REPO_ROOT/scripts/install-deps.sh" ]]; then
    bash "$REPO_ROOT/scripts/install-deps.sh"
  else
    curl -fsSL "$FE_RAW/scripts/install-deps.sh" | bash
  fi
  if [[ "${SKIP_STACK:-0}" == "1" || "${INSTALL_STACK:-1}" != "1" ]]; then
    return 0
  fi
  if ! command -v pacman >/dev/null 2>&1; then
    return 0
  fi
  local stack_script="$REPO_ROOT/scripts/install-stack-packages.sh"
  info "Installing performance stack (gamemode, proton-tkg, lib32, …)..."
  if [[ -f "$stack_script" ]]; then
    STACK_PROFILE="${STACK_PROFILE:-perf}" bash "$stack_script"
  else
    curl -fsSL "$FE_RAW/scripts/install-stack-packages.sh" | STACK_PROFILE="${STACK_PROFILE:-perf}" bash
  fi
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

deploy_plugin_from_dir() {
  local repo_dir="$1"
  local steam
  steam="$(detect_steam_root)" || die "Steam not found. Install Steam or set STEAM_PATH."
  install_millennium_if_needed "$steam"
  bash "$repo_dir/scripts/deploy.sh"
}

install_plugin_stack() {
  if [[ "${SKIP_PLUGIN:-0}" == "1" ]]; then
    warn "Skipping plugin stack (SKIP_PLUGIN=1)."
    return 0
  fi
  need_cmd bash
  export STEAM_PATH="${STEAM_PATH:-}"

  if [[ -f "$REPO_ROOT/scripts/deploy.sh" && -d "$REPO_ROOT/backend" ]]; then
    info "Deploying Rewired from local checkout..."
    deploy_plugin_from_dir "$REPO_ROOT"
    ok "Plugin stack step finished (local deploy)."
    return 0
  fi

  if command -v git >/dev/null 2>&1; then
    need_cmd git
    local work
    work="$(mktemp -d)"
    info "Cloning ${FE_REPO} (shallow) for plugin deploy..."
    _git_clone_repo "$work/repo"
    deploy_plugin_from_dir "$work/repo"
    rm -rf "$work"
    ok "Plugin stack step finished (git clone deploy)."
    return 0
  fi

  need_cmd curl
  info "Installing Millennium + Rewired plugin from release zip..."
  export REWIRED_OWNER="${FE_REPO%%/*}" REWIRED_REPO="${FE_REPO##*/}" PLUGIN_ASSET
  export INSTALL_OST_HINT=0 SKIP_MILLENNIUM="${SKIP_MILLENNIUM:-0}"
  curl -fsSL "$PLUGIN_INSTALL_URL" | bash
  ok "Plugin stack step finished (release zip)."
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
Exec=${HOME}/.local/bin/rewired launch
Icon=steam
Terminal=false
Categories=Game;
StartupNotify=true
EOF
  ok "Desktop entry -> $apps_dir/rewired-femboy-steam.desktop"
}

install_cli_helper() {
  if [[ "${SKIP_CLI:-0}" == "1" ]]; then
    return 0
  fi
  if [[ -f "$REPO_ROOT/scripts/install-cli.sh" ]]; then
    bash "$REPO_ROOT/scripts/install-cli.sh"
    return 0
  fi
  curl -fsSL "$FE_RAW/scripts/install-cli.sh" | bash
}

main() {
  local steam
  banner
  info "Detected distro: $(detect_distro_id)"
  echo

  install_system_deps
  install_arch_repos
  install_unlock_stack
  install_plugin_stack

  steam="$(detect_steam_root)" || die "Steam not found after install. Set STEAM_PATH and re-run."
  write_rewired_config "$steam"
  install_cli_helper
  install_desktop_entry

  echo
  ok "Femboy Edition install complete."
  info "Docs: docs/CACHYOS.md in repo (or GitHub)"
  info "Health:  rewired health"
  info "Launch:  rewired"
  warn "Always start Steam through Rewired — not the plain Steam shortcut."
}

main "$@"
