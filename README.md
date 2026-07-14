# STLT-Rewired — Femboy Edition (Linux)

**Linux control plane** for [STLT-Rewired](https://github.com/Sigmachan/STLT-Rewired): one installer for the unlock stack (SLSsteam + ACCELA via [enter-the-wired](https://github.com/ciscosweater/enter-the-wired)) and the in-Steam Millennium plugin.

Windows users stay on the main repo + optional private Rewired Manager. This repo is **Linux-only** — Arch, CachyOS, and other distros where enter-the-wired works.

## Quick install

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
```

Then **launch Steam through Rewired**, not the plain shortcut:

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/launch-steam.sh | bash
```

Or use the desktop entry `Steam (Rewired)` after install.

## Update plugin only

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/update.sh | bash
```

Re-run unlock stack too:

```bash
REFRESH_UNLOCK=1 curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/update.sh | bash
```

## Health check

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/health.sh | bash
```

## What this repo is / isn't

| Layer | This repo | Main `STLT-Rewired` repo |
|-------|-----------|--------------------------|
| Unlock (SLSsteam + ACCELA) | Orchestrates enter-the-wired | Not bundled |
| Millennium + luatools plugin | Delegates to `install.sh` | Source of truth |
| In-Steam UI (Add/Manage/Settings) | Same plugin | Lua backend + `luatools.js` |
| Desktop “control plane” | `launch-steam.sh`, health | Windows: optional Manager (private) |

Plugin features (Ryuu, ManifestHub, fixes, history) live in **STLT-Rewired** — Femboy Edition only wires the Linux stack.

## Environment

| Variable | Default | Effect |
|----------|---------|--------|
| `SKIP_UNLOCK=1` | off | Skip enter-the-wired |
| `SKIP_PLUGIN=1` | off | Skip Millennium + plugin |
| `SKIP_MILLENNIUM=1` | off | Passed to plugin installer |
| `SKIP_DESKTOP=1` | off | Skip `~/.local/share/applications` entry |
| `STEAM_PATH` | auto-detect | Steam root |
| `GITHUB_TOKEN` | — | Higher API limit for plugin zip download |

Shared config: `~/.local/share/Rewired/rewired.json` (same path as Windows Rewired).

## Supported distros (target)

- **Arch / CachyOS / Garuda** — primary target (`arch btw`)
- Other distros supported by [enter-the-wired](https://github.com/ciscosweater/enter-the-wired) fix-deps (Fedora, Debian, Bazzite skip path, etc.)

## Docs

- [Architecture & ACCELA mapping](docs/ARCHITECTURE.md)
- [Upstream references](docs/REFERENCES.md)

## Name

Inside joke from the Rewired roadmap — a separate Linux repo so Windows-first `STLT-Rewired` stays clean. The plugin id remains `luatools`; branding in Steam is still **Rewired**.
