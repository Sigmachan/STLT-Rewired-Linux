# Architecture — Femboy Edition

## Three layers (same as ecosystem)

```mermaid
flowchart TB
  subgraph unlock["1. Unlock"]
    SLS[SLSsteam / Headcrab LD_AUDIT]
    ACC[ACCELA depot keys]
  end
  subgraph host["2. Host"]
    M[Millennium]
    P[luatools plugin — STLT-Rewired]
  end
  subgraph ui["3. In-Steam UI"]
    JS[luatools.js — Add / Manage / Settings]
  end
  FE[Femboy Edition install.sh] --> unlock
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
| Millennium + plugin | Same |

## Install order

1. **enter-the-wired** — dependencies, ACCELA, Headcrab/SLSsteam, `steam.sh` patch
2. **STLT-Rewired `install.sh`** — Millennium (steambrew) if missing, deploy `luatools` plugin zip
3. **Config** — `~/.local/share/Rewired/rewired.json` with Linux paths
4. **Launch** — always via ACCELA launcher or patched `steam.sh`

## Explicit non-goals (v0)

- No closed ACCELA binaries repackaged in this repo
- No Python HTTP bridge (dropped in Rewired; native Lua IPC only)
- No Proton/compat tooling in the installer
- Plugin source is **not** duplicated — pulled from GitHub releases of `STLT-Rewired`

## Future (optional)

- TUI wrapper (ratatui) like LTBox — health + launch in one binary
- AUR package `stlt-rewired-femboy` pointing at these scripts
- Hook plugin RPC to call ACCELA for depot download after `.lua` write (old STLT 10.1 flow)
