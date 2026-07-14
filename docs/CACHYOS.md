# CachyOS / Arch — Rewired Femboy Edition

## Пакеты — только нужное, без пересборки всего

По умолчанию `install.sh` ставит **core** (git, curl, steam, python).  
Уже установленное **пропускается**. Полного `pacman -Syu` нет.

### Perf / TKG (когда сама захочешь)

```bash
rewired stack --list
STACK_PROFILE=perf rewired stack
```

| Пакет | Зачем |
|-------|--------|
| `proton-tkg` | Proton с патчами (chaotic бинарник) |
| `wine-tkg-staging` | Wine для unlock/ACCELA (optional) |
| `linux-cachyos*` | Cachy kernel / sched (optional, один из) |

Источник: **chaotic-aur → aur → cachy** — без локальной сборки, если есть бинарник.

Gamemode, mangohud, protonup и прочий QoL **не в manifest** — не трогаем.

## Repos (разово)

```bash
rewired repos    # Chaotic-AUR + ALHP
```

## Rewired + upstream

```bash
curl -fsSL .../install.sh | bash
rewired update-upstream --all
rewired
```
