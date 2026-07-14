# CachyOS / Arch — Rewired Femboy Edition

## Performance-only stack

**6 пакетов**, только perf — без mangohud/protonup/STL:

| Пакет | Эффект |
|-------|--------|
| gamemode | CPU boost в играх |
| lib32-vulkan + lib32-mesa | 32-bit GPU path |
| proton-tkg | TKG Proton |
| linux-cachyos (opt) | Cachy kernel, если ещё нет |

```bash
rewired stack --list
rewired stack
SKIP_STACK=1 bash install.sh    # Rewired без perf-пакетов
```

Manifest: `scripts/packages/rewired-stack.tsv`

## Repos (разово)

```bash
rewired repos    # Chaotic-AUR + ALHP — оптимизированные бинарники из реп
```

## Install + upstream

```bash
curl -fsSL .../install.sh | bash
rewired update-upstream --all
rewired
```

Rewired deps (git, steam, python) ставятся отдельно — не в perf-manifest.
