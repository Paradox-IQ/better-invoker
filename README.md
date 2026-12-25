# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.6** (`1560642` bytes, SHA-256 `6D34AC5AE37D`)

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

## What's New in v3.5.6 / Что нового в v3.5.6

### Русский
- Исправлен приоритет Chaos Meteor и Deafening Blast в Динамике: после Cold Snap с Ice Wall, Forge Spirit или Hex скрипт больше не кидает Blast раньше Meteor, честно учитывает полное горение и тики Meteor, а также учитывает только что скастованную Ice Wall
- Восстановлена защита от преждевременного Deafening Blast в планировщике: Blast теперь не отталкивает врага со стенки и раньше Meteor, но по-прежнему применяется для добивания, защиты от атаки вплотную и сбития телепортов или каналов
- Улучшен Плавный темп для нажатия сфер: при включенном режиме Мягкий или Естественный сферы больше не прожимаются мгновенно даже при выбранной скорости Быстрая (Бурст), а тайминги Tornado и Eul автоматически учитывают выбранный темп

### English
- Fixed Chaos Meteor vs Deafening Blast priority in Dynamic combos: after Cold Snap with Ice Wall, Forge Spirit, or Hex, the planner no longer casts Blast ahead of Meteor, accounts for full Meteor burn and realistic contacts, and recognizes a freshly cast Ice Wall
- Restored premature Deafening Blast protection in the planner: Blast no longer knocks enemies off Ice Wall ahead of Meteor, while still triggering for kills, close-range peel, and TP or channel interrupts
- Improved Smooth Humanizer orb pacing: when Soft or Natural is enabled, orb presses are spaced out naturally instead of firing instantly even with Fast (Burst) combo speed selected, and Tornado/Eul timings stay synced
