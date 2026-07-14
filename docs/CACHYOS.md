# CachyOS / Arch — Rewired Femboy Edition

## Curated стек (не пустые репы)

После Chaotic-AUR + ALHP ставим **конкретные пакеты** из `config/arch-gaming-stack.conf`:

| Профиль | Что ставит |
|---------|------------|
| `rewired` | git, steam, unlock deps (SLSsteam/ACCELA) |
| `gaming` | **+ `cachyos-gaming-meta`** (proton-cachyos-slr, wine, mangohud, vulkan…) |
| `tkg` | **+ `chaotic-aur/proton-tkg`** и др. *-tkg |

```bash
# repos
rewired repos

# пакеты
GAMING_PROFILE=rewired bash scripts/install-gaming-stack.sh
GAMING_PROFILE=gaming  rewired gaming
GAMING_PROFILE=tkg      GAMING_PROFILE=tkg rewired gaming
```

Полный install по умолчанию: repos + **profile gaming**.

Только Rewired без gaming meta: `GAMING_PROFILE=rewired bash install.sh`

Редактируй списки: [`config/arch-gaming-stack.conf`](../config/arch-gaming-stack.conf)

### Откуда что тянется

| Источник | Примеры |
|----------|---------|
| **CachyOS `[cachyos]`** | `cachyos-gaming-meta`, `proton-cachyos-slr`, `wine-cachyos-opt` |
| **ALHP** | оптимизированные core/extra/multilib (авто через repos setup) |
| **Chaotic-AUR** | `proton-tkg`, `proton-ge-custom-bin` (профиль `tkg`) |
| **AUR** | `AUR_OPTIONAL` в conf — через Shelly, только если добавишь |

UPM — отдельный проект, не здесь.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
```

## Upstream update

```bash
rewired update-upstream --check
rewired update-upstream --all
```

## Steam

```bash
rewired
```

Proton: на CachyOS обычно **proton-cachyos-slr**; для tkg — `GAMING_PROFILE=tkg` и в Steam выбери один Proton, не оба.
