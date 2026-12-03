# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.0.10** (`861437` bytes, SHA-256 `3DD3650107D0`)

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

## What's New in v3.0.10 / Что нового в v3.0.10

### Русский
- Улучшен Chaos Meteor в Динамике и расчёт его траектории: скрипт больше не сливает Метеор в спину убегающему без контроля врагу, если тот по скорости выйдет из зоны падения, а при достижимой цели кидает без лишней оттяжки назад
- Исправлен ранний геймплей без Wex (W = 0): улучшен захват цели под дальность Cold Snap и Sun Strike, в Динамике на дистанции больше не навязывается подход вплотную ради Ice Wall раньше Cold Snap/Sun Strike, а Sun Strike теперь корректно летит под Cold Snap при активных тычках или Форжах

### English
- Improved Chaos Meteor in Dynamic mode and landing prediction: stops wasting Meteor on uncontrolled enemies running away faster than it can catch, and removes backwards pull-back when a fleeing target is still reachable
- Fixed early gameplay without Wex (W = 0): improved target acquisition range for Cold Snap and Sun Strike, stopped Dynamic from forcing melee Ice Wall before ranged Cold Snap/Sun Strike, and allowed Sun Strike on Cold-Snapped targets under active right-click or Forged Spirit pressure
