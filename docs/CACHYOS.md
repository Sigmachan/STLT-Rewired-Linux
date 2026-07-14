# CachyOS / Arch — Rewired Femboy Edition

## Curated stack (AUR → chaotic → cachy)

Не просто «включить репы» — **manifest** с полезным софтом для Steam/Rewired.

Приоритет: **AUR** (Shelly) → **chaotic-aur** (бинарник) → **cachy** → **extra**.

```bash
rewired stack --list
rewired stack                          # profile gaming (default)
STACK_PROFILE=tkg rewired stack        # + proton-tkg, optional cachy kernel
STACK_PROFILE=full rewired stack       # + aur-tools (protonup-qt, STL, …)
```

Manifest: `scripts/packages/rewired-stack.tsv` — правь под себя (AMD/NVIDIA lib32).

| Profile | Пакеты |
|---------|--------|
| `core` | git, curl, steam, python |
| `gaming` | + gamemode, mangohud, vulkan |
| `tkg` | + proton-tkg, wine-tkg (chaotic fallback) |
| `full` | + protonup-qt, steamtinkerlaunch, … |

## Repos (разово)

```bash
rewired repos    # Chaotic-AUR + ALHP
```

## Full Rewired install

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
# STACK_PROFILE=tkg SKIP_STACK=1  — overrides
```

## Upstream (plugin / unlock)

```bash
rewired update-upstream --check
rewired update-upstream --all
rewired
```

UPM — отдельный проект, сюда не входит.
