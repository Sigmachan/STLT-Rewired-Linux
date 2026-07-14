# Curated stack — Rewired Femboy

**Не пересобирает систему.** Ставит только **отсутствующие** пакеты (`pacman -S --needed`).  
Нет `pacman -Syu`, нет gamemode/mangohud/aur-мусора.

## Профили

| Profile | Что |
|---------|-----|
| `core` | git, curl, steam, python — **default** при `install.sh` |
| `perf` | только TKG/perf: proton-tkg, wine-tkg, cachy kernel |
| `all` | core + perf |

```bash
rewired stack --list
rewired stack                         # core
STACK_PROFILE=perf rewired stack      # когда нужен TKG-стек
```

## Источники для perf

Порядок в `rewired-stack.tsv`: **chaotic → aur → cachy**  
Сначала бинарник Chaotic-AUR (без локальной сборки), AUR только если нет в chaotic.

## Добавить свой perf-пакет

```
my-tkg-pkg	chaotic,aur	1	perf
```

`1` = optional. Редактируй под GPU (nvidia-dkms уже optional).

## Не сюда

- QoL (mangohud, gamemode, protonup-qt) — ставь сам через Shelly если надо
- UPM — отдельный проект
- `shelly upgrade` / полный `-Syu` — это ты сам, не Rewired
