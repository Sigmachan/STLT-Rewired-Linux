# CachyOS / Arch — Rewired Femboy Edition

## Оптимизация (Chaotic-AUR + ALHP)

Prebuilt репозитории — **без** UPM и без лишних локальных сборок (кроме одноразового alhp-keyring через Shelly, если нет в кэше):

```bash
sudo bash scripts/setup-arch-repos.sh
# или
rewired repos
```

- **Chaotic-AUR** — бинарные пакеты с AUR (proton-tkg, kernel-tkg и т.д. ставишь сам, когда нужно)
- **ALHP** — `-O3`/LTO core/extra/multilib под твой `x86-64-v2/v3/v4` (авто по CPU / makepkg.conf)

Системные пакеты отдельно:

```bash
shelly upgrade --no-confirm
```

## Обновление Rewired с upstream

```bash
rewired update-upstream --check    # что отстаёт
rewired update-upstream            # только plugin (GitHub release)
rewired update-upstream --all      # plugin + enter-the-wired + Millennium
```

| Команда | Что тянет |
|---------|-----------|
| `rewired update` | Plugin zip / deploy |
| `rewired update-upstream` | Plugin + статус SLSsteam/ACCELA/Millennium |
| `rewired update-upstream --unlock` | + enter-the-wired |
| `rewired update-upstream --millennium` | + steambrew Millennium |
| `rewired update-upstream --all` | Всё выше |

UPM — **отдельный проект**, в Femboy Edition не встроен.

## Быстрый install

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
```

По умолчанию на Arch/CachyOS: deps → **Chaotic-AUR + ALHP** → unlock → plugin.

Отключить repos: `ENABLE_ARCH_REPOS=0 bash install.sh`

## Запуск Steam

```bash
rewired
```

## Flatpak Steam

```bash
export STEAM_PATH="$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
bash install.sh
```
