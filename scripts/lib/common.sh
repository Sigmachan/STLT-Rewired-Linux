#!/usr/bin/env bash
# Shared helpers for STLT-Rewired Femboy Edition (Linux control plane).
set -euo pipefail

REWIRED_OWNER="${REWIRED_OWNER:-Sigmachan}"
PLUGIN_REPO="${PLUGIN_REPO:-STLT-Rewired-Femboy-Edition}"
PLUGIN_ASSET="${PLUGIN_ASSET:-STLT-Rewired-Femboy.zip}"
PLUGIN_INSTALL_URL="${PLUGIN_INSTALL_URL:-https://raw.githubusercontent.com/${REWIRED_OWNER}/${PLUGIN_REPO}/main/scripts/install.sh}"
FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
FE_BRANCH="${FE_BRANCH:-main}"
FE_RAW="https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}"
ENTER_THE_WIRED_URL="${ENTER_THE_WIRED_URL:-https://raw.githubusercontent.com/ciscosweater/enter-the-wired/main/enter-the-wired}"
CONFIG_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/Rewired"
CONFIG_FILE="${CONFIG_DIR}/rewired.json"

if [[ -t 1 ]]; then
  C_INFO=$'\033[36m'
  C_OK=$'\033[32m'
  C_WARN=$'\033[33m'
  C_ERR=$'\033[31m'
  C_DIM=$'\033[2m'
  C_RESET=$'\033[0m'
else
  C_INFO=C_OK=C_WARN=C_ERR=C_DIM=C_RESET=''
fi

info()  { printf '%b%s%b\n' "$C_INFO" "$*" "$C_RESET"; }
ok()    { printf '%b%s%b\n' "$C_OK" "$*" "$C_RESET"; }
warn()  { printf '%b%s%b\n' "$C_WARN" "$*" "$C_RESET"; }
die()   { printf '%b%s%b\n' "$C_ERR" "$*" "$C_RESET" >&2; exit 1; }

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "Missing required command: $1"
}

detect_distro_id() {
  if [[ -f /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release
    if [[ -n "${ID_LIKE:-}" && "$ID_LIKE" == *arch* && "$ID" != arch ]]; then
      echo "${ID} (arch)"
      return
    fi
    echo "${ID:-unknown}"
    return
  fi
  echo "unknown"
}

detect_steam_root() {
  if [[ -n "${STEAM_PATH:-}" && -d "$STEAM_PATH" ]]; then
    echo "$STEAM_PATH"
    return 0
  fi
  local p
  for p in \
    "$HOME/.steam/root" \
    "$HOME/.steam/steam" \
    "$HOME/.local/share/Steam" \
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"; do
    if [[ -d "$p" && -f "$p/steam.sh" ]]; then
      echo "$p"
      return 0
    fi
  done
  return 1
}

install_millennium_if_needed() {
  local steam="$1"
  if [[ "${SKIP_MILLENNIUM:-0}" == "1" ]]; then
    warn "Skipping Millennium (SKIP_MILLENNIUM=1)."
    return 0
  fi
  if millennium_installed "$steam"; then
    info "Millennium already installed."
    return 0
  fi
  need_cmd curl
  info "Installing Millennium via steambrew.app..."
  curl -fsSL "https://steambrew.app/install.sh" | bash
}

_git_clone_repo() {
  local dest="$1"
  local url="https://github.com/${FE_REPO}.git"
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    url="https://x-access-token:${GITHUB_TOKEN}@github.com/${FE_REPO}.git"
  elif [[ -n "${GH_TOKEN:-}" ]]; then
    url="https://x-access-token:${GH_TOKEN}@github.com/${FE_REPO}.git"
  fi
  git clone --depth 1 --branch "${FE_BRANCH:-main}" "$url" "$dest"
}

_curl_auth_args() {
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    printf '%s' "-H" "Authorization: Bearer ${GITHUB_TOKEN}"
  elif [[ -n "${GH_TOKEN:-}" ]]; then
    printf '%s' "-H" "Authorization: Bearer ${GH_TOKEN}"
  fi
}

_sls_candidates() {
  printf '%s\n' \
    "$HOME/.local/share/SLSsteam" \
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/SLSsteam" \
    "$HOME/SLSsteam" \
    "/opt/SLSsteam"
}

find_slssteam_dir() {
  local d
  while IFS= read -r d; do
    [[ -f "$d/SLSsteam.so" ]] && { echo "$d"; return 0; }
  done < <(_sls_candidates)
  return 1
}

find_accela_dir() {
  local d
  for d in "$HOME/.local/share/ACCELA" "$HOME/accela"; do
    [[ -d "$d" ]] && { echo "$d"; return 0; }
  done
  return 1
}

find_accela_launcher() {
  local accela dir
  accela="$(find_accela_dir || true)"
  [[ -n "$accela" ]] || return 1
  for dir in launch_debug.sh run.sh; do
    [[ -f "$accela/$dir" ]] && { echo "$accela/$dir"; return 0; }
  done
  return 1
}

millennium_installed() {
  local steam="$1"
  [[ -d "$steam/millennium/bin" ]] && return 0
  [[ -f "$steam/wsock32.dll" || -f "$steam/millennium/wsock32.dll" ]] && return 0
  return 1
}

plugin_installed() {
  local steam="$1"
  [[ -d "$steam/millennium/plugins/luatools/backend" ]]
}

steam_has_ld_audit() {
  local steam="$1"
  local steam_sh="$steam/steam.sh"
  [[ -f "$steam_sh" ]] || return 1
  grep -q 'LD_AUDIT=.*SLSsteam' "$steam_sh" 2>/dev/null
}

write_rewired_config() {
  local steam="$1"
  local sls accela distro
  sls="$(find_slssteam_dir || echo "")"
  accela="$(find_accela_dir || echo "")"
  distro="$(detect_distro_id)"
  mkdir -p "$CONFIG_DIR"
  cat >"$CONFIG_FILE" <<EOF
{
  "version": 1,
  "edition": "femboy-linux",
  "distro": "$distro",
  "steamPath": "$steam",
  "unlockBackend": "slssteam-accela",
  "millenniumOptional": false,
  "pluginPath": "$steam/millennium/plugins/luatools",
  "slssteamDir": "$sls",
  "accelaDir": "$accela"
}
EOF
  ok "Config -> $CONFIG_FILE"
}
