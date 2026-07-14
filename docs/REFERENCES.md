# References — Linux LuaTools ecosystem

Research sources for Femboy Edition. **Reference only** — Rewired ships its own Lua plugin from `STLT-Rewired`.

## Unlock stack

| Project | URL | Notes |
|---------|-----|-------|
| enter-the-wired | https://github.com/ciscosweater/enter-the-wired | Combo installer (ACCELA + Headcrab/SLSsteam) |
| SLSsteam | https://github.com/AceSLS/SLSsteam | `LD_AUDIT` injection, `config/stplug-in` |
| ACCELA-Next | https://github.com/LTR77/ACCELA-Next | Fork with updates |

## LuaTools lineages

| Project | URL | Notes |
|---------|-----|-------|
| STLT-Rewired | https://github.com/Sigmachan/STLT-Rewired | **Plugin source of truth** (Lua, Millennium 3.x) |
| LuaToolsLinux | https://github.com/Star123451/LuaToolsLinux | Archived; `linux_platform.py`, `slssteam_config.py` |
| ltsteamplugin | https://github.com/madoiscool/ltsteamplugin | Upstream Python reference |
| piqseu/ltsteamplugin | https://github.com/piqseu/ltsteamplugin | Lua port base for Rewired |

## Useful files in LuaToolsLinux (for porting ideas)

- `backend/linux_platform.py` — Steam root, SLSsteam/ACCELA paths, `LD_AUDIT` verify
- `backend/slssteam_config.py` — `PlayNotOwnedGames`, YAML config
- `backend/platform_bridge.py` — platform abstraction

Rewired v0 reimplements the **installer/launch** slice in bash (`scripts/lib/common.sh`), not Python.

## Millennium

- https://steambrew.app — Linux installer used by `STLT-Rewired/scripts/install.sh`

## Related Sigmachan repos (not bundled)

- `Sigmachan/STLT` (private) — legacy Python STLT with full Linux stack
- `Sigmachan/Rewired-Manager` (private) — Windows recovery control plane
