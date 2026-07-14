# Curated package stack — Rewired Femboy Edition

Приоритет источников **слева направо** в `rewired-stack.tsv`:

1. **aur** — Shelly / paru / yay (AUR в первую очередь)
2. **chaotic** — `chaotic-aur/pkg` (бинарник, без локальной сборки)
3. **cachy** — репозиторий CachyOS
4. **extra** — официальный Arch

## Профили

| Profile | Что ставит |
|---------|------------|
| `core` | git, curl, steam, python — минимум для Rewired |
| `gaming` | core + gamemode, mangohud, vulkan (default) |
| `tkg` | gaming + proton-tkg (+ опционально linux-cachyos) |
| `full` | всё из manifest, включая aur-tools |

```bash
bash scripts/install-stack-packages.sh --list
STACK_PROFILE=tkg bash scripts/install-stack-packages.sh
STACK_PROFILE=full bash scripts/install-stack-packages.sh --dry-run
```

## Добавить пакет

Строка в `rewired-stack.tsv`:

```
pkgname	aur,chaotic,cachy	0|1	tag
```

- `0` = желательно поставить
- `1` = optional (пропустить если нет)

## Не сюда

- UPM — отдельный проект
- Случайные AUR без пользы для Steam/Rewired
- `base-devel` — только если Shelly сам тянет для AUR build

Редактируй manifest под свой железо (AMD/NVIDIA lib32 drivers).
