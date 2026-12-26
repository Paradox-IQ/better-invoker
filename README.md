# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.7** (`1563845` bytes, SHA-256 `57D9B74BA86E`)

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

## What's New in v3.5.7 / Что нового в v3.5.7

### Русский
- Ускорен бросок Кровавой гранаты в файтах: граната больше не ждет Tornado и получает повышенный приоритет для раннего замедления цели, сохраняя приоритет Eul, контроля, Meteor Hammer и защиты от Blade Mail
- Исправлен старт комбо при новом нажатии из невидимости: свежее нажатие клавиши комбо сразу снимает защитную паузу от Ghost Walk или Shadow Blade в самом комбо, а при удержании комбо свежий инвиз по-прежнему не сбивается
- Защищен ранний порядок Ice Wall перед Sun Strike, Cataclysm и Chaos Meteor: скрипт не пропускает Ice Wall в слоте при долгой перезарядке Invoke, если следующие спеллы реально готовы, и не кидает готовый Sun Strike в обход стенки вблизи без контроля

### English
- Improved Blood Grenade responsiveness in fights: it no longer waits on Tornado and gets boosted early-slow priority inside the planner while still respecting Eul, hard CC, Meteor Hammer, and Blade Mail
- Fixed starting a combo from invisibility: a fresh Combo press immediately ignores the recent Ghost Walk / Shadow Blade hold guard inside combo execution, while pressing invis mid-hold still protects stealth
- Protected early Ice Wall before Sun Strike / Cataclysm / Chaos Meteor order: custom slots keep Ice Wall on longer Invoke cooldowns when those follow-ups are actually ready, and close-range Sun Strike no longer cuts ahead of Ice Wall without control
