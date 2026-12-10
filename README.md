# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.14** (`1173635` bytes, SHA-256 `AEEFEBC40805`)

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

## What's New in v3.2.14 / Что нового в v3.2.14

### Русский
- Закрепление вкладки Invoker Pro сверху во вкладке Герои: добавлена привязка LinkHero к Инвокеру (интеллект), чтобы скрипт сразу появлялся наверху при пике Инвокера без сброса настроек и биндов
- Точный Meteor Hammer и Starforge после Tornado: во время подброса в ветрах Инвокер подходит в радиус каста и кидает молоток ровно по центру цели, а при экстренном касте издалека убран перелет за край зоны (минимальный запас внутрь круга увеличен с 45 до 180, чтобы враг не мог выбежать)
- Исправлены промахи Sun Strike по стоящим, замедленным и задетым Cold Snap / Ice Wall целям: добавлена жесткая проверка неподвижности перед упреждением, убрано ложное смещение от затухающей скорости и от сорванного Deafening Blast, а Auto-SS по стоящей цели теперь бьет ровно в центр и отменяется, если цель начала бежать до каста

### English
- Pinned Invoker Pro tab at the top of Heroes menu: added LinkHero binding for Invoker (Intellect) so the script surfaces at the top during Invoker matches without resetting configs or binds
- Accurate Meteor Hammer & Starforge after Tornado: Invoker now walks into true cast range during Tornado lift to drop Meteor Hammer dead-center, and emergency edge-casts keep the target at least 180u inside the 400u impact zone instead of grazing the outer edge
- Fixed Sun Strike misses on standing, slowed, Cold Snapped, and post-Blast enemies: enforced stationary check before leading, removed phantom drift from decaying velocity and aborted Deafening Blast, and made Auto-SS lock dead-center on idle targets and cancel if they start moving
