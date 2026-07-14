# Handoff — STLT-Rewired Femboy Edition (Linux)

> Snapshot: **2026-07-14**. Док для возврата на CachyOS / передачи другому агенту.
> Живой репозиторий: https://github.com/Sigmachan/STLT-Rewired-Femboy-Edition

## TL;DR

**Femboy Edition** = полный **Rewired** plugin (Lua/Millennium) + Linux control plane (install/launch/health).
Windows остаётся в [`Sigmachan/STLT-Rewired`](https://github.com/Sigmachan/STLT-Rewired).
Manager (`Rewired.exe`) — private, Linux не использует.

**Статус: BETA** — install/скрипты готовы, **E2E на реальном CachyOS не прогоняли**.

---

## Репозитории

| Repo | Visibility | Роль |
|------|------------|------|
| [STLT-Rewired-Femboy-Edition](https://github.com/Sigmachan/STLT-Rewired-Femboy-Edition) | **public** | Linux: plugin + installers |
| [STLT-Rewired](https://github.com/Sigmachan/STLT-Rewired) | public | Windows plugin (source of truth для фич) |
| Rewired-Manager | private | Windows recovery only |
| STLT | private | Legacy Python STLT + linux_platform reference |
| SWACloud-RE | private | RE notes, не шипить |

**Локальные пути (Windows dev machine):**

- `F:\STLT-Rewired` — Windows plugin
- `F:\STLT-Rewired-Femboy-Edition` — Linux fork (sync вручную из Rewired)

---

## Архитектура (3 слоя)

```
enter-the-wired  →  SLSsteam (LD_AUDIT) + ACCELA (depot keys)
Millennium       →  luatools plugin (backend/*.lua + public/luatools.js)
Femboy scripts   →  install.sh, deploy.sh, launch-steam.sh, health.sh, rewired CLI
```

| Linux | Windows |
|-------|---------|
| SLSsteam + ACCELA | OpenSteamTool DLLs |
| `rewired` / ACCELA `run.sh` | Plugin-first / optional Manager |
| `config/stplug-in` + `.lua` | `config/lua` + `.lua` |
| `~/.local/share/Rewired/rewired.json` | `%LOCALAPPDATA%\Rewired\rewired.json` |

---

## Версии и релиз

- **Plugin version:** `0.1.6` (`plugin.json`)
- **GitHub release:** [v0.1.6](https://github.com/Sigmachan/STLT-Rewired-Femboy-Edition/releases/tag/v0.1.6)
- **Asset:** `STLT-Rewired-Femboy.zip` (~1.3 MB)
- **Updater:** `backend/update.json` → этот repo + asset (не STLT-Rewired)

**Последние коммиты Femboy:**

- `d12f36c` — CachyOS finish: public, `rewired` CLI, `docs/CACHYOS.md`
- `80f2f8f` — full plugin tree sync from STLT-Rewired
- `9fdfacc` — bootstrap control plane

---

## Install на CachyOS (copy-paste)

```bash
# Shelly (CachyOS) или pacman
shelly install git curl unzip python steam --no-confirm
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
rewired health
rewired    # НЕ обычный Steam shortcut
```

Подробнее: [`docs/CACHYOS.md`](CACHYOS.md) — **Shelly**, Flatpak Steam.

**v0.1.7+:** in-Steam Health → SLSsteam/ACCELA (не Windows OST).

**Flatpak Steam:**

```bash
export STEAM_PATH="$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
bash install.sh
```

**Private clone fallback:**

```bash
export GITHUB_TOKEN="$(gh auth token)"
git clone https://github.com/Sigmachan/STLT-Rewired-Femboy-Edition.git
cd STLT-Rewired-Femboy-Edition && bash install.sh
```

---

## Ключевые файлы

| Path | Назначение |
|------|------------|
| `install.sh` | Full stack: enter-the-wired + millennium + deploy |
| `update.sh` | Plugin update (`REFRESH_UNLOCK=1` — re-enter-the-wired) |
| `scripts/deploy.sh` | Copy plugin → `Steam/millennium/plugins/luatools` |
| `scripts/launch-steam.sh` | ACCELA launcher или patched `steam.sh` |
| `scripts/health.sh` | Shell health (SLSsteam, ACCELA, LD_AUDIT, Millennium, plugin) |
| `scripts/lib/common.sh` | Steam paths, SLSsteam/ACCELA detection, config write |
| `scripts/setup-arch-repos.sh` | Chaotic-AUR + ALHP (sudo, idempotent) |
| `scripts/update-upstream.sh` | Plugin/unlock/Millennium from upstream |
| `backend/update.json` | In-plugin updater URLs → Femboy repo |
| `backend/health.lua` | **⚠ Windows-biased** (OST/LumaCore) — см. Known gaps |
| `deploy.ps1` | Windows deploy (если билдить с Windows) |

**Secrets (never commit):** `backend/data/secrets.local.json`  
**Runtime data:** `backend/data/settings.json`, `download_history.json`, etc.

---

## Deploy / release (maintainers)

**Linux (на машине с Steam):**

```bash
cd ~/STLT-Rewired-Femboy-Edition
python3 scripts/build_webkit_bundle.py   # после правок public/luatools.js
bash scripts/deploy.sh
```

**Release zip (Linux или WSL):**

```bash
bash scripts/build_release.sh
gh release create v0.1.7 releases/STLT-Rewired-Femboy.zip --title "Rewired Femboy Edition 0.1.7"
```

**Windows host:**

```powershell
cd F:\STLT-Rewired-Femboy-Edition
python scripts/build_webkit_bundle.py
pwsh -NoProfile -File scripts/publish_release.ps1 -Version 0.1.7
```

**Sync фич с Windows:** копировать `backend/`, `public/` из `F:\STLT-Rewired` → Femboy, bump `plugin.json` + `update.json`, rebuild webkit, release.

---

## Known gaps (не production)

1. **E2E не тестировали** на CachyOS/Arch.
2. **`backend/health.lua`** — Linux unlock checks добавлены в **v0.1.7**; E2E всё ещё нужен.
3. **Drift** — Femboy = fork; фичи (e.g. library fix match `865bbba` на STLT-Rewired) могут отставать, пока не sync.
4. **Third-party stack** — [enter-the-wired](https://github.com/ciscosweater/enter-the-wired), Headcrab/SLSsteam, ACCELA — вне нашего контроля.
5. **Нет CI** — нет автоматического smoke на Linux.
6. **Старый STLT Linux glue** (`linux_platform.py`, `slssteam_config.py` в [LuaToolsLinux](https://github.com/Star123451/LuaToolsLinux)) — **не портирован** в Lua plugin; только bash helpers.

---

## E2E checklist (CachyOS sign-off)

- [ ] `rewired health` — все пункты OK
- [ ] Steam стартует только через `rewired` / ACCELA
- [ ] Millennium → luatools enabled
- [ ] Rewired UI открывается в Steam
- [ ] Secrets (ManifestHub, Ryuu) сохраняются в `secrets.local.json`
- [ ] Add game по AppID → `.lua` в `config/stplug-in`
- [ ] Depot download / игра в library
- [ ] `rewired update` не ломает `backend/data`

---

| `scripts/install-cli.sh` | `~/.local/bin/rewired` |

**UPM** — отдельный проект (Distendo), **не** часть Femboy Edition.

## Next work (priority)

1. **Прогнать E2E на CachyOS** — зафиксировать баги.
2. ~~Linux branch в `health.lua`~~ — v0.1.7+
3. **`rewired update-upstream --all`** после возврата на CachyOS
4. Sync library fix match с STLT-Rewired → Femboy
4. **Optional:** port depot-download handoff to ACCELA `run.sh` (old STLT 10.1 flow).
5. **Optional:** AUR package `stlt-rewired-femboy`.
6. **Optional:** CI smoke — `bash scripts/health.sh` dry-run in container (limited value without Steam).

---

## Связанные docs

- [`docs/CACHYOS.md`](CACHYOS.md) — user quickstart
- [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) — stack map
- [`docs/REFERENCES.md`](REFERENCES.md) — LuaToolsLinux, SLSsteam, enter-the-wired
- [`docs/INSTALL.md`](INSTALL.md) — URLs and env vars
- Windows: `STLT-Rewired/docs/ACCELA_STYLE.md`, `docs/INSTALL.md`

---

## Agent notes

- Общаться с user **по-русски** по умолчанию.
- **Не коммить:** secrets, `.cursor/`, `AGENTS.md`, swacloud RE artifacts.
- Plugin id остаётся **`luatools`** (Millennium compat).
- Launch Steam на Linux **только через stack** — иначе LD_AUDIT не грузится.
- При правках UI: `python3 scripts/build_webkit_bundle.py` перед deploy.
- User Windows live deploy: `deploy.ps1` → `C:\Program Files (x86)\Steam\millennium\plugins\luatools`.

---

## Chat context

Решение родилось из идеи **«STLT Rewired Femboy edition»** (arch btw) — отдельный Linux repo, чтобы Windows-first `STLT-Rewired` не тащил SLSsteam/ACCELA.
Cursor transcript (Jul 2026): поиск «femboy edition» → bootstrap → full plugin sync → public + CACHYOS docs.
