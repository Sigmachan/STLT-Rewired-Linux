# STLT-Rewired — Femboy Edition (Linux)

**Full Rewired on Linux** — same Lua Millennium plugin as [STLT-Rewired](https://github.com/Sigmachan/STLT-Rewired), plus the **SLSsteam + ACCELA** unlock stack and one-shot installers. `arch btw`.

| Layer | This repo |
|-------|-----------|
| Unlock | [enter-the-wired](https://github.com/ciscosweater/enter-the-wired) orchestrated by `install.sh` |
| In-Steam UI | `backend/` + `public/luatools.js` + `.millennium/` (identical feature set) |
| Control plane | `scripts/launch-steam.sh`, `health.sh`, `deploy.sh` |

Windows stays on `STLT-Rewired` + optional private Manager.

## Quick install (full stack)

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
```

Launch Steam **through Rewired** (LD_AUDIT must load):

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/launch-steam.sh | bash
```

## Update

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/update.sh | bash
```

Refresh unlock stack too: `REFRESH_UNLOCK=1` before the curl.

## Health

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/health.sh | bash
```

## Local dev (from git checkout)

```bash
git clone https://github.com/Sigmachan/STLT-Rewired-Femboy-Edition.git
cd STLT-Rewired-Femboy-Edition
bash install.sh                    # full stack
# or plugin only:
STEAM_PATH=~/.local/share/Steam bash scripts/deploy.sh
```

Build release zip:

```bash
python3 scripts/build_webkit_bundle.py
bash scripts/build_release.sh
# Windows: pwsh -NoProfile -File scripts/build_release.ps1
```

## CachyOS / Arch

**Copy-paste guide:** [`docs/CACHYOS.md`](docs/CACHYOS.md)

- Steam (native Linux client)
- Millennium 3.x (installed by `install.sh` via steambrew if missing)
- SLSsteam + ACCELA (installed by `install.sh` via enter-the-wired)

## Docs

- `docs/HANDOFF.md` — **handoff** (status, gaps, sync, agent notes)
- `docs/CACHYOS.md` — CachyOS/Arch quickstart
- `docs/ARCHITECTURE.md` — stack mapping
- `docs/INSTALL.md` — install URLs and options
- `docs/REFERENCES.md` — upstream Linux ecosystem
- `REWIRED-PLAN.md` — plugin roadmap (shared lineage)

## Config

`~/.local/share/Rewired/rewired.json` — Steam path, SLSsteam/ACCELA dirs, plugin path.

Plugin secrets: `backend/data/secrets.local.json` (never commit).

## Sync with Windows Rewired

This repo is a **Linux fork** of the plugin tree. Feature work lands here for Linux-first testing; parity merges back to `STLT-Rewired` when stable.
