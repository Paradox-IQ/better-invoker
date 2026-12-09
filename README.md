# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.8** (`1140673` bytes, SHA-256 `5DBEEAD08C79`)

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

## What's New in v3.2.8 / Что нового в v3.2.8

### Русский
- Дальние касты без подхода в упор: EMP, Chaos Meteor (с прокаткой), Deafening Blast (волна 1000+), Meteor Hammer / Starforge (край радиуса) и векторная Ice Wall (с Аганимом) теперь клиппуются к дальней кромке каста и не тянут Инвокера пешком в мили-зону из-за упреждения
- Удержание дистанции во время каста и ожидания: при инвоке дальнего скилла, полете Tornado, ожидании циклона или Метеора перед Бластом комбо больше не бежит к цели на дистанцию тычки и не подходит вплотную из-за Keep Distance в move_step
- Оптимальная дистанция обычной Ice Wall: восстановлена нормальная дистанция сближения под Стенку без лишнего захода в упор (435-505 вместо 345)

### English
- True Max-Range Casting (No Point-Blank Walk-In): EMP, Chaos Meteor (roll reach), Deafening Blast (1000+ wave), Meteor Hammer / Starforge (edge reach), and Quas Scepter Ice Wall vectors now clamp to cast range without dragging Invoker into melee on predicted lead
- Hold Range During Invoke, Tornado Flight & Waits: combo no longer marches into 390-555u auto-attack range while invoking ranged spells, waiting for Tornado impact, or timing Cyclone/Meteor follow-ups
- Fixed Normal Ice Wall Spacing & move_step: restored comfortable Ice Wall approach distance (435-505u instead of 345u point-blank) and aligned move_step keep-distance floor with outer attack range
