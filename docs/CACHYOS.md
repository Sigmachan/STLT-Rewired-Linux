# CachyOS / Arch — Rewired Femboy Edition

Copy-paste на свежей системе с нативным Steam (не Flatpak, если можешь — проще).

## 1. Зависимости

```bash
sudo pacman -S --needed git curl unzip python python3 steam
```

## 2. Полная установка (unlock + Millennium + плагин)

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
```

Если репо private и curl 404:

```bash
export GITHUB_TOKEN="$(gh auth token)"   # или свой PAT
curl -fsSL -H "Authorization: Bearer $GITHUB_TOKEN" \
  https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
```

Или из git:

```bash
git clone https://github.com/Sigmachan/STLT-Rewired-Femboy-Edition.git ~/STLT-Rewired-Femboy-Edition
cd ~/STLT-Rewired-Femboy-Edition
bash install.sh
```

## 3. CLI (опционально)

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/install-cli.sh | bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## 4. Запуск Steam

**Не** через обычную иконку Steam — только так:

```bash
rewired
# или
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/launch-steam.sh | bash
```

Или ярлык **Steam (Rewired)** в меню приложений (ставится install.sh).

## 5. Проверка

```bash
rewired health
```

Должны быть зелёные: SLSsteam, ACCELA, LD_AUDIT, Millennium, luatools.

## 6. Первый раз в Steam

1. Millennium → Plugins → **luatools (Rewired Femboy Edition)** — включить  
2. Rewired UI → Health/Setup — secrets (ManifestHub, Ryuu)  
3. Add game по AppID  

## 7. Обновление

```bash
rewired update
# или
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/update.sh | bash
```

## Flatpak Steam

Если Steam только Flatpak:

```bash
export STEAM_PATH="$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
bash install.sh
rewired launch
```

## Troubleshooting

| Проблема | Решение |
|----------|---------|
| curl 404 на install.sh | Репо private — `GITHUB_TOKEN` или `git clone` |
| Unlock не работает | Запускай только через `rewired` / ACCELA, не plain Steam |
| Нет Add button | Millennium включён? `rewired health` |
| API rate limit | `export GITHUB_TOKEN=...` перед install |

Конфиг: `~/.local/share/Rewired/rewired.json`  
Secrets: `~/.local/share/Steam/millennium/plugins/luatools/backend/data/secrets.local.json`
