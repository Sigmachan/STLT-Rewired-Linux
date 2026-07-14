# CachyOS / Arch — Rewired Femboy Edition

Copy-paste на свежей **CachyOS April 2026+** (Shelly) или любом Arch.

## 0. Пакетный менеджер: Shelly

CachyOS по умолчанию ставит **Shelly** (Rust/libalpm) вместо Octopi. CLI:

```bash
shelly sync
shelly install git curl unzip python steam --no-confirm
```

Наш installer сам выберет Shelly → pacman → apt → dnf:

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/install-deps.sh | bash
```

Классический pacman тоже ок:

```bash
sudo pacman -S --needed git curl unzip python steam
```

## 1. Полная установка (unlock + Millennium + плагин)

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/install.sh | bash
```

Без системных deps (если уже стоят): `SKIP_DEPS=1 bash install.sh`

## 2. CLI

```bash
curl -fsSL https://raw.githubusercontent.com/Sigmachan/STLT-Rewired-Femboy-Edition/main/scripts/install-cli.sh | bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
```

## 3. Запуск Steam

**Не** через обычную иконку Steam — только:

```bash
rewired
```

Или ярлык **Steam (Rewired)** в меню.

## 4. Проверка

```bash
rewired health          # shell
```

В Steam: Health Scan → **System setup** теперь показывает SLSsteam/ACCELA (не OST).

## 5. Первый раз в Steam

1. Millennium → Plugins → **luatools (Rewired Femboy Edition)** — ON  
2. Rewired UI → Setup — ManifestHub / Ryuu  
3. Add game по AppID  

## 6. Обновление

```bash
rewired update
```

## Flatpak Steam

```bash
export STEAM_PATH="$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
bash install.sh
rewired launch
```

## Troubleshooting

| Проблема | Решение |
|----------|---------|
| Unlock не работает | Только `rewired` / ACCELA, не plain Steam |
| Health в Steam ругался на OST | Обновись до v0.1.7+ |
| Shelly не находит steam | Установи Steam через Shelly GUI или `shelly install steam` |

Ссылки: [Shelly on GitHub](https://github.com/Seafoam-Labs/Shelly-ALPM) · [CachyOS post-install](https://wiki.cachyos.org/configuration/post_install_setup/)
