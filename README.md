# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.7** (`966901` bytes, SHA-256 `D56D69F5919D`)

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

## What's New in v3.1.7 / Что нового в v3.1.7

### Русский
- Авто-SS при своем телепорте: усилена проверка канала/TP (modifier_teleporting), сбрасываются отложенный и камерный авто Sun Strike при запуске TP и отменена стрельба по устаревшей точке после окончания телепорта
- Атос/Глейпнир и комбо-слоты: в фиксированных слотах Tornado больше не поднимает цель в полете или под рутом Атоса/Глейпнира, а в умных предметах Атос не перебивает Tornado только из-за диспела у врага
- Слот 9 (Tornado -> EMP -> SS -> Meteor): ускорен вылет EMP под приземление Tornado в таймингах и убран пропуск Chaos Meteor на длинном КД Invoke посреди уже запущенного комбо
- Автофарм и инвиз: расширен допуск позиции при блоке крипами перед стенкой (без вечной дергатни), а также убрана лишняя блокировка предкаста и задержка комбо сразу после ручного Ghost Walk

### English
- Auto-SS during Teleport: detects modifier_teleporting in channel checks, aborts queued/camera Auto Sun Strike on manual TP cast, and drops stale shots after teleporting
- Atos/Gleipnir & combo slots: fixed combo slots no longer lift targets already rooted or during Atos flight, and smart items no longer pre-cast Atos before Tornado solely for enemy dispels
- Slot 9 (Tornado -> EMP -> SS -> Meteor): allows EMP to pre-cast cleanly at the end of Tornado flight without stalling and stops skipping Chaos Meteor mid-combo on long Invoke cooldown
- Auto-Farm & invisibility: relaxes stand arrival tolerance when creeps block the farm spot (stopping move jitter), drops obsolete non-Ghost-Walk precast lock, and clears manual cast yield immediately on combo press
