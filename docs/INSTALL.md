# Quick install — Femboy Edition (Linux)

## Full stack (recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/launch-steam.sh | bash
```

## Plugin only (unlock already installed)

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/install.sh | bash
```

## Update

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/update.sh | bash
```

## Environment

| Variable | Effect |
|----------|--------|
| `SKIP_UNLOCK=1` | Skip enter-the-wired on full install |
| `SKIP_PLUGIN=1` | Skip Millennium + plugin |
| `SKIP_MILLENNIUM=1` | Do not install Millennium |
| `STEAM_PATH` | Override Steam root |
| `GITHUB_TOKEN` | Higher GitHub API limit for release zip fallback |
| `REFRESH_UNLOCK=1` | Re-run enter-the-wired during update |

## Auto-update

In-plugin updater reads `backend/update.json` → GitHub release `STLT-Rewired-Femboy.zip` on this repo.

## Maintainers

```bash
python3 scripts/build_webkit_bundle.py
bash scripts/build_release.sh
gh release create v0.1.6 releases/STLT-Rewired-Femboy.zip --title "Rewired Femboy Edition v0.1.6"
```

Windows build host: `pwsh -NoProfile -File scripts/publish_release.ps1 -Version 0.1.6`
