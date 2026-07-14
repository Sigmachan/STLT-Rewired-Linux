# Performance stack — Rewired Femboy

Только пакеты с **реальным** влиянием на производительность в играх/Steam.

| Пакет | Зачем |
|-------|--------|
| `gamemode` | CPU governor / приоритет процесса в игре |
| `lib32-vulkan-icd-loader` + `lib32-mesa` | 32-bit Vulkan/OpenGL path (Proton/Steam) |
| `proton-tkg` | TKG Proton — часто быстрее stock |
| `linux-cachyos` / `-lts` | Cachy kernel (optional, если ещё не стоит) |

**Не ставим:** mangohud, protonup, STL, obs, vulkan-tools — это не perf.

Rewired deps (`git`, `steam`, …) — отдельно через `install-deps.sh`.

```bash
rewired stack              # default: perf-only manifest
rewired stack --list
SKIP_STACK=1 bash install.sh   # без perf-пакетов
```

Редактируй `rewired-stack.tsv` если нужен только kernel или только proton.
