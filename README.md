# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.29** (`1297943` bytes, SHA-256 `9B0705236DE7`)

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

## What's New in v3.2.29 / Что нового в v3.2.29

### Русский
- Добавлена интеграция Авто-сфер с Umbrella [v2] Last Hit Helper (настройка Exort при Last Hit Helper, включена по умолчанию): пока активна клавиша ластхита, скрипт сразу ставит и держит три Exort (~50мс), чтобы Last Hit Helper заранее считал полный урон и сферы не мигали туда-сюда
- Приоритет Exort при удержании клавиши Last Hit Helper работает независимо от типа работы сфер и паузы после ручных нажатий (в режиме Toggle пауза после ручного нажатия Q/W/E сохраняется, чтобы не мешать ручному Invoke), при неизученном Exort сферы не трогаются, после отпускания сразу возвращается обычная логика Авто-сфер

### English
- Added Auto Orbs integration with Umbrella [v2] Last Hit Helper (Exort on Last Hit Helper switch, enabled by default): while the Last Hit Helper key is active, the script bursts and holds triple Exort (~50ms) so Last Hit Helper calculates full Exort damage upfront without flickering orbs
- In Hold mode Exort priority bypasses Orb Work Mode and manual pause (in Toggle mode manual Q/W/E presses still pause briefly so manual Invoke is never interrupted); if Exort is not learned orbs are left untouched, and releasing the key immediately restores normal Auto Orbs logic
