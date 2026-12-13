# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.37** (`1326794` bytes, SHA-256 `3C7EBB668E5F`)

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
4. Если включён встроенный **`General -> Kill Stealer`** в Umbrella, отключите в нём скиллы Инвокера (минимум `Sun Strike`) и «подсчёт стила с руки» — иначе он отменяет тычки в комбо и мешает Авто-SS.
5. Дальше перекачивать ничего не нужно: встроенное автообновление само предложит скачать свежую версию прямо в меню.

## Quick Install (EN)
1. Click [`invoker_pro.lua`](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua) to download the latest release directly.
2. Place the file inside your Umbrella `scripts` folder.
3. Reload scripts, open **`Heroes -> Hero List -> Invoker Pro`**, and disable the default Invoker script.
4. If Umbrella's built-in **`General -> Kill Stealer`** is enabled, disable Invoker spells (at least `Sun Strike`) and right-click killsteal calculation inside it — otherwise KS can cancel combo attacks and conflict with Auto Sun Strike.
5. No manual re-downloads needed afterward — the built-in auto-updater notifies and updates inside Dota 2.

---

## What's New in v3.2.37 / Что нового в v3.2.37

### Русский
- Исправлена работа Sun Strike и Cataclysm против BKB и иммунитета к эффектам: чистый урон полностью пробивает BKB, поэтому Катаклизм, СС в комбо и Авто Sun Strike больше не пропускают цели из-за активного или готового BKB, Minotaur Horn, Rage, Blade Fury или Repel
- Логика для Meteor Hammer сохранена корректной: магический урон и оглушение по-прежнему учитывают готовый BKB и иммунитет к эффектам после Tornado, чтобы не тратить молоток впустую без гарантированного тайминга
- Убрана лишняя блокировка Авто Sun Strike по бегущим героям с блинками и дэшами: скрипт теперь стреляет по любой ровно бегущей цели вне зависимости от наличия способностей перемещения

### English
- Fixed Sun Strike and Cataclysm against BKB and Debuff Immunity: pure damage pierces BKB, so Cataclysm, combo Sun Strike, and Auto Sun Strike no longer skip targets because of active or ready BKB, Minotaur Horn, Rage, Blade Fury, or Repel
- Kept Meteor Hammer dodge logic intact: magical damage and stun still respect ready BKB and Debuff Immunity after Tornado so Hammer is not wasted without a zero-gap landing timing
- Removed the unnecessary Auto Sun Strike block on moving targets with blink or dash abilities: moving shots now trigger on any steadily running enemy
