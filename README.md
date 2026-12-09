# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.5** (`1120198` bytes, SHA-256 `EC5AEE58D260`)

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

## What's New in v3.2.5 / Что нового в v3.2.5

### Русский
- Защита от захода в Chronosphere и Black Hole: комбо, атака, сближение под дистанцию каста и выравнивание Ice Wall больше не заводят Инвокера пешком в купол Войда или ульту Энигмы и обходят край опасной зоны
- Улучшенная логика Динамика и кнопки Top-Bar SS: кнопка SS сверху теперь ждёт падения цели из Tornado/Eul (повторный клик отменяет); добавлена реализация дальности прокатки Chaos Meteor (700+) и волны Deafening Blast (1000+); повышен приоритет добивания Blast по low-HP; убраны рисковые Sun Strike под конец контроля и пустые Tornado в конце 1х1 комбо; в паузе ожидания Blast/циклона докидываются готовые спеллы; добавлена связка Cold Snap + Tornado против уклонений и после ветров
- Фланговый развод Forged Spirits против клива и AoE: при игре против Kunkka, Sven, Timbersaw, Magnus, Battle Fury и др. форжи разводятся по боковым флангам вокруг цели вдали от оси Инвокера и не сбиваются командой атаки

### English
- Chronosphere & Black Hole walk-in protection: combo movement, attack-chasing, cast-range approach, and Ice Wall alignment no longer walk Invoker into Void Chrono or enemy Black Hole
- Dynamic Combo & Top-Bar SS overhaul: Top-Bar SS clicks wait cleanly for Tornado/Eul drop timers (click again to cancel); long-range Chaos Meteor (700 + roll) and Deafening Blast (1000+ wave) fire without forced walking; Blast prioritizes lethal low-HP kills; removed risky late-control Sun Strikes and pointless end-of-combo Tornadoes; wait windows weave ready fillers; added Cold Snap <-> Tornado sequencing
- Anti-cleave Forged Spirit flanking: against Kunkka, Sven, Timbersaw, Magnus, Battle Fury, and similar cleave/AoE threats, Forged Spirits spread to side flanks away from Invoker's axis without being cancelled by attack orders
