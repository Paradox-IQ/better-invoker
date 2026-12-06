# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.8** (`977481` bytes, SHA-256 `994AA146D2F2`)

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

## What's New in v3.1.8 / Что нового в v3.1.8

### Русский
- Оптимизация FPS в Авто Sun Strike: кэширование позиций фонтанов 1 раз за матч, перевод подсчета сплита урона (ss_split_count) с полного NPCs.GetAll() на локальный NPCs.InRadius, ранний выход по контролю и летальному урону до тяжелых проверок сетки и союзников, фильтрация Рошана/Торментора по флагам
- Оптимизация FPS в визуалах и рендере: кэширование расчетов ассистента Sun Strike (индикатор HP и круг предикта) на 0.08с с отключением тяжелого поиска пути GridNav.BuildPath в OnDraw, отсечение внеэкранных колец и кемпов до проекции WorldToScreen, кэширование всех Render.TextSize и редкий опрос Panorama HUD
- Оптимизация OnUpdate и частиц: ленивый разбор модификаторов врагов без лишних вызовов API на пассивных баффах, пропуск скана Spirit Bear при отсутствии вражеского Lone Druid, кэш способностей врагов, перевод проверки блинка PA/Riki/Marci на NPCs.InRadius, ускорение кэша строений/саммонов и мгновенный выход колбэков частиц без FFI

### English
- Auto Sun Strike FPS optimization: caches fountain coordinates once per match, replaces full-map NPCs.GetAll() in ss_split_count with local NPCs.InRadius, short-circuits control and moving lethal branches before split/overkill/pathing work, and filters Roshan/Tormentor via native unit flags
- Visuals & render FPS optimization: caches Sun Strike visual assistant math (HP badge & prediction ring) at 0.08s and disables heavy GridNav.BuildPath detours during OnDraw, culls off-screen rings and farm spots before WorldToScreen projection, caches all Render.TextSize calls, and relaxes Panorama HUD rect polling
- OnUpdate & particle callback optimization: lazy modifier ability/caster resolution skipping passive buffs, skips Spirit Bear map scans when no enemy Lone Druid is present, caches enemy Counterspell/Teleportation ability lookups, switches PA/Riki/Marci blink target scan to NPCs.InRadius, speeds up structure/summon scans, and adds zero-FFI fast exits to particle callbacks
