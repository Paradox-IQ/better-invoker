# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.9** (`983659` bytes, SHA-256 `A002B942977A`)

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

## What's New in v3.1.9 / Что нового в v3.1.9

### Русский
- Синхронизация фонового OnUpdate с тиком сервера Dota 2 (30 Гц): тяжелые проверки врагов, Авто-SS и фоновых помощников больше не гоняются вхолостую по 3-8 раз на один и тот же серверный тик, при этом бинды, активное комбо, Invoke и Cast Guard остаются на полной частоте кадров без задержек
- Ускорение авто-прерывания, нейтральных сейвов и трекера врагов: в Auto Interrupt проверка союзных ульт теперь идет только при реальном TP/ченнеле врага, в нейтральных сейвах кэшируется наличие активной защитной нейтралки до скана героев, убраны лишние аллокации таблиц в enemy_hp_mem и расширен запас радиуса ss_split_count (195 -> 240) для перепадов высот
- Облегчение OnDraw и HUD-панелей: вдвое меньше треугольников и проекций WorldToScreen в визуализаторе двойных кемпов, O(1) поиск способностей и кэш смещения HP-бара над головой, кэш кулдаунов панели спеллов (0.05с) и бейджей инвентаря (0.08с с мгновенным обновлением по клику/смене слота)

### English
- Synced background OnUpdate loops with Dota 2's 30 Hz server tick: enemy tracking, Auto-SS, and background assists no longer run redundantly 3-8x on the same server tick, while keybinds, active combos, Invoke, and Cast Guard remain at full frame rate with zero added latency
- Faster Auto-Interrupt, neutral saves & enemy tracker: Auto-Interrupt now checks ally teamfight locks only when an enemy is actually channeling/TPing, neutral saves cache owned defensive neutrals before scanning heroes, enemy_hp_mem updates in place with less GC churn, and ss_split_count widens its InRadius pre-filter (195 -> 240) for cliff elevation safety
- Lighter OnDraw & HUD panels: halved WorldToScreen projections and triangles in the Double-Camp Visualizer, O(1) ability-to-spell lookup and cached overhead HP-bar offset, 0.05s spell bar cooldown cache, and 0.08s inventory badge cache with instant invalidation on click or inventory change
