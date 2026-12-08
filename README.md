# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.1** (`1071251` bytes, SHA-256 `843195A7E757`)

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

## What's New in v3.2.1 / Что нового в v3.2.1

### Русский
- Исправлена авто-подготовка спеллов (Prepare Spells) в невидимости: сферы Q/W/E и Invoke не сбивают инвиз, поэтому режимы Всегда и Авто (в бою) теперь свободно готовят стартовые спеллы во время Ghost Walk, Shadow Blade, Silver Edge, Glimmer Cape и руны инвиза (при этом Авто-Алакрити, авто-сбив, диспел и прочие активные касты по-прежнему не ломают невидимость)
- Каст Ghost Walk или предмета инвиза больше не держит 6-секундную паузу авто-прекаста от ручного Invoke и не сбрасывает активный запрос подготовки спеллов по клавише

### English
- Fixed Auto Prepare Spells while invisible: Q/W/E orbs and Invoke do not break invisibility, so Always and Auto (Combat) modes now prepare opening spells freely during Ghost Walk, Shadow Blade, Silver Edge, Glimmer Cape, and Invisibility Rune (while Auto-Alacrity, Auto-Interrupt, Auto-Dispel, and other active spell casts remain safely blocked in invis)
- Casting Ghost Walk or an invisibility item no longer holds the 6-second manual Invoke precast pause or clears an active By-Key prepare request
