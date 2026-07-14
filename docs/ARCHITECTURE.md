# Architecture — Femboy Edition

## Three layers (same as ecosystem)

This repo ships **all three** on Linux — not just an installer wrapper.

```mermaid
flowchart TB
  subgraph unlock["1. Unlock"]
    SLS[SLSsteam / Headcrab LD_AUDIT]
    ACC[ACCELA depot keys]
  end
  subgraph host["2. Host — in this repo"]
    M[Millennium]
    P[backend/ + public/ + .millennium/]
  end
  subgraph ui["3. In-Steam UI"]
    JS[luatools.js]
  end
  FE[install.sh] --> unlock
  FE --> host
  M --> P --> JS
  ACC --> SLS
  SLS --> Steam[steam.sh launch]
```

## ACCELA-style mapping

| Linux (this repo) | Windows (STLT-Rewired) |
|-------------------|------------------------|
| `install.sh` + enter-the-wired | Plugin install + OST in Health |
| SLSsteam `LD_AUDIT` | OpenSteamTool DLLs |
| ACCELA `run.sh` | — (Manager optional, private) |
| `scripts/launch-steam.sh` | Launch Steam via Rewired.exe (legacy) |
| Full plugin tree in-repo | Full plugin tree in-repo |

## Install order

1. **enter-the-wired** — dependencies, ACCELA, Headcrab/SLSsteam, `steam.sh` patch
2. **`scripts/deploy.sh`** — copy `backend/`, `public/`, `.millennium/`, `plugin.json` into Steam
3. **Millennium** — steambrew installer if missing
4. **Config** — `~/.local/share/Rewired/rewired.json`
5. **Launch** — always via ACCELA launcher or patched `steam.sh`

## Explicit non-goals (v0)

- No closed ACCELA binaries repackaged in this repo
- No Python HTTP bridge (dropped in Rewired; native Lua IPC only)
- No Proton/compat tooling in the installer
- Plugin source lives **in this repo** (not pulled from STLT-Rewired releases during git-clone install)
- Release zip: `STLT-Rewired-Femboy.zip` for curl-only installs without git

## Future (optional)

- TUI wrapper (ratatui) like LTBox — health + launch in one binary
- AUR package `stlt-rewired-femboy` pointing at these scripts
- Hook plugin RPC to call ACCELA for depot download after `.lua` write (old STLT 10.1 flow)
