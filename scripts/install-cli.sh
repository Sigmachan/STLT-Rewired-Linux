#!/usr/bin/env bash
# Install `rewired` CLI to ~/.local/bin (launch / health / update).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/bootstrap.sh
source "$SCRIPT_DIR/lib/bootstrap.sh"
_fe_bootstrap_common "$SCRIPT_DIR"

FE_REPO="${FE_REPO:-Sigmachan/STLT-Rewired-Femboy-Edition}"
FE_BRANCH="${FE_BRANCH:-main}"
FE_RAW="https://raw.githubusercontent.com/${FE_REPO}/${FE_BRANCH}"
BIN_DIR="${HOME}/.local/bin"
CLI="${BIN_DIR}/rewired"

mkdir -p "$BIN_DIR"
cat >"$CLI" <<EOF
#!/usr/bin/env bash
set -euo pipefail
FE_RAW="${FE_RAW}"
case "\${1:-}" in
  launch|start|steam|"")
    exec bash <(curl -fsSL "\${FE_RAW}/scripts/launch-steam.sh") "\${@:2}"
    ;;
  health|doctor|check)
    exec bash <(curl -fsSL "\${FE_RAW}/scripts/health.sh") "\${@:2}"
    ;;
  update|upgrade)
    exec bash <(curl -fsSL "\${FE_RAW}/update.sh") "\${@:2}"
    ;;
  update-upstream|upstream)
    shift
    exec bash <(curl -fsSL "\${FE_RAW}/scripts/update-upstream.sh") "\$@"
    ;;
  repos|setup-repos)
    exec sudo bash <(curl -fsSL "\${FE_RAW}/scripts/setup-arch-repos.sh") "\${@:2}"
    ;;
  gaming|stack)
    shift
    exec bash <(curl -fsSL "\${FE_RAW}/scripts/install-gaming-stack.sh") "\$@"
    ;;
  install)
    exec bash <(curl -fsSL "\${FE_RAW}/install.sh") "\${@:2}"
    ;;
  *)
    cat <<USAGE
Rewired Femboy Edition — ~/.local/bin/rewired

  rewired              Launch Steam (SLSsteam + ACCELA)
  rewired launch       Same
  rewired health       Stack health check
  rewired update       Update plugin (release)
  rewired update-upstream [--all]  Plugin + optional unlock/Millennium
  rewired repos        Enable Chaotic-AUR + ALHP (sudo)
  rewired gaming       Install curated gaming stack (GAMING_PROFILE=gaming)
  rewired stack        Same as gaming
  rewired install      Full stack install
USAGE
    ;;
esac
EOF
chmod +x "$CLI"
ok "CLI installed -> $CLI"

if [[ ":${PATH}:" != *":${BIN_DIR}:"* ]]; then
  warn "Add to PATH (e.g. in ~/.bashrc): export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
