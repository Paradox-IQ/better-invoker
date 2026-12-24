# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.2** (`1548995` bytes, SHA-256 `78DAE825ACA6`)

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
4. Если включён встроенный **Основной -> Килл-стиллер** (`General -> Kill Stealer`) и он мешает Авто-SS или сбивает тычки в комбо, просто выключите в нём главный тумблер **Включить** (или отключите в игровой панели КС на время матча).
5. Дальше перекачивать ничего не нужно: встроенное автообновление само предложит скачать свежую версию прямо в меню.

## Quick Install (EN)
1. Click [`invoker_pro.lua`](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua) to download the latest release directly.
2. Place the file inside your Umbrella `scripts` folder.
3. Reload scripts, open **`Heroes -> Hero List -> Invoker Pro`**, and disable the default Invoker script.
4. If Umbrella's built-in **General -> Kill Stealer** causes Auto Sun Strike delays or interrupts combo attacks, simply turn off its main **Enable** toggle (or disable it in the in-game KS panel during the match).
5. No manual re-downloads needed afterward — the built-in auto-updater notifies and updates inside Dota 2.

---

## What's New in v3.5.2 / Что нового в v3.5.2

### Русский
- Исправлен завышенный приоритет Forge Spirit в Динамике и автоподготовке: планировщик больше не вызывает и не кастует форжей раньше основных боевых заклинаний и предметов, а использует их только в самом конце, когда все остальные заклинания на перезарядке или недоступны
- Убрана промежуточная вставка Forge Spirit в окнах ожидания таймингов Tornado и Meteor, а также автоподготовка форжей в слоты D/F при наличии доступных боевых заклинаний

### English
- Fixed Forge Spirit taking priority over real combat spells in Dynamic mode and auto-preparation: the planner no longer invokes or casts Forge Spirit ahead of core spells and items, saving it strictly for the end when no other spells are available
- Removed mid-combo Forge Spirit wait-window filler casts during Tornado and Meteor timings and stopped auto-precast from loading Forge Spirit into D/F while combat spells are ready
