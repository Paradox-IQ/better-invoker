# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.0.8** (`849548` bytes, SHA-256 `8464C9E58133`)

## Download & Documentation / Скачать и документация

- **Direct Download (Always Latest / Всегда последняя версия):** [`invoker_pro.lua`](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua)
- **Full Feature Guide / Полное описание функций:** [English (`FEATURES_EN.md`)](FEATURES_EN.md) | [Русский (`FEATURES.md`)](FEATURES.md)
- **Full Release History / История всех обновлений:** [`CHANGELOG.md` (RU + EN)](CHANGELOG.md)
- **Raw Mirror Fallback:** [`invoker_pro.lua` (raw)](https://raw.githubusercontent.com/Paradox-IQ/better-invoker/main/invoker_pro.lua)

---

## Установка (RU)
1. Нажмите [`invoker_pro.lua`](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua) — браузер сразу скачает самую свежую версию.
2. Поместите файл в папку `scripts` вашего Umbrella.
3. Перезагрузите скрипты, откройте **`Heroes -> Hero List -> Invoker Pro`** и отключите стандартного Инвокера.
4. Дальше перекачивать ничего не нужно: встроенное автообновление само предложит скачать свежую версию прямо в меню.

## Quick Install (EN)
1. Click [`invoker_pro.lua`](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua) to download the latest release directly.
2. Place the file inside your Umbrella `scripts` folder.
3. Reload scripts, open **`Heroes -> Hero List -> Invoker Pro`**, and disable the default Invoker script.
4. No manual re-downloads needed afterward — the built-in auto-updater notifies and updates inside Dota 2.

---

## What's New in v3.0.8 / Что нового в v3.0.8

### Русский
- Добавлена отдельная вкладка Configs: слева конфиги слотов комбо (IVP1), справа полные конфиги всего скрипта (IVP2) с переносом всех настроек и опцией включения слотов 1-12
- Добавлены три встроенных профиля: Standard, Legit (плавный человечный каст и Sun Strike только в пределах камеры без резких снапов) и Rage (максимальный автокаст, стил Рошана/Торментора и автозащита)
- Настройки текущих пользователей при обновлении не сбрасываются; при наличии кастомных настроек автоматически создаётся профиль My Backup, а бинды клавиш и автообновление никогда не перезаписываются

### English
- Added a dedicated Configs tab: Combo Slots (IVP1) on the left and Full Script Configs (IVP2) on the right to export and import all script settings with an optional Include Combo Slots (1-12) toggle
- Added three built-in profiles: Standard, Legit (smooth cadence and camera-gated Sun Strike without sudden camera jumps), and Rage (maximum automation, objective steals, and auto defense)
- Existing user settings stay untouched on update; if custom settings are detected, a My Backup profile is auto-saved, and keybinds plus auto-update mode are never overwritten
