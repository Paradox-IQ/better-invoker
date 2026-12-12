# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.30** (`1300255` bytes, SHA-256 `624962376CB9`)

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

## What's New in v3.2.30 / Что нового в v3.2.30

### Русский
- Добавлен перенос активного спелла из слота F в слот D по клику на Панели спеллов (Клик для создания) и по биндам Предварительного каста (в режиме подготовки без быстрого каста): если спелл уже находится в слоте F, клик или бинд меняет его местами со слотом D без траты кд Invoke (если уже в D, ничего лишнего не жмется)
- Ручной клик по Панели спеллов и бинды подготовки спелла теперь временно ставят на паузу Авто-предкаст (чтобы он сразу не перебивал выбранный вручную спелл) и сбрасывают активный автофарм; расширена зона клика в расширенном формате Панели спеллов (включая подпись D/F/рецепт)

### English
- Added free F-to-D slot swap when clicking an active slot-F spell on the Spell Bar (Click to Invoke) or pressing Quick Prepare Spell binds (Prepare mode without Quick Cast): re-invokes slot-F spell into slot D without triggering Invoke cooldown (no-op if already in slot D)
- Manual Spell Bar clicks and Quick Prepare Spell binds now pause Auto-Precast briefly so chosen spells are not immediately overwritten, cancel active Ice Wall auto-farm, and expand the Spell Bar click hitbox to include the D/F/recipe sub-label
