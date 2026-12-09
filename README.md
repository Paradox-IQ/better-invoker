# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.10** (`1146407` bytes, SHA-256 `64B63655E5A9`)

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

## What's New in v3.2.10 / Что нового в v3.2.10

### Русский
- Ожидание попадания Tornado перед Meteor Hammer / Starforge: Хаммер больше не начинает кастоваться в момент полета ветров до поднятия цели и не уходит в неуязвимость
- Точная Ice Wall в автофарме и захват двойных кемпов: при стане (например, Spirit Breaker) таймеры разворота и шага к точке сбрасываются, разворот перед Стенкой выполняется на месте без забега вперед и без кривого каста, а оценка задевания крипов (и кемпов в тумане) сужена до реального радиуса Стенки
- Надежный Refresher после Auto-Cataclysm и агрессивный Auto-SS: исправлена отмена Refresher из-за задержки наложения КД / Humanizer и ручных кликов движения, добавлен учет ультимативных ченнелов в Катаклизм, а дефолтные тайминги Auto-SS снижены (бег 1.6с, стояние 1.2с)

### English
- Meteor Hammer / Starforge waits for Tornado hit: no longer starts channeling mid-Tornado-flight before lift confirms
- Accurate Auto-Farm Ice Wall & double-camp aggro: resets turn/move timers while stunned, turns in place cleanly without walking forward across the camp, re-checks facing dot before cast, and tightens wall reach estimates (plus fog aggro safety) so dual camps are not missed
- Reliable Auto-Cataclysm Refresher & tuned Auto-SS defaults: fixed Refresher cancellation during Humanizer / CD latency and move-click pauses, included channeled enemy ults in Cataclysm scoring, and tuned default Auto-SS walk (1.6s) / idle (1.2s) timers
