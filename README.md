# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.5** (`1554640` bytes, SHA-256 `57B76BD59DF9`)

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

## What's New in v3.5.5 / Что нового в v3.5.5

### Русский
- Исправлена постановка обычной Ice Wall поперек убегающего врага и промахи перед целью: скрипт теперь разворачивается боком вдоль пути отхода цели даже на ближней и средней дистанции и не отпускает стенку в пустоту при неполном развороте
- Исправлен выбор угла прыжка в Адаптивном Blink под Ice Wall: теперь прыжок оценивает расположение стенки вдоль движения противника, а не поперек
- Устранен сброс угла разворота Ice Wall во время паузы между кастами: при включенном сглаживании или обычной скорости комбо герой удерживает разворот под стенку вместо лишних тычек и поворотов в цель

### English
- Fixed normal Ice Wall being cast perpendicular in front of fleeing enemies or falling short: Invoker now turns sideways along the target's escape path even at close and mid range and avoids releasing the wall prematurely before turning
- Fixed Adaptive Blink angle scoring for Ice Wall: jump positions now reward aligning the wall along the enemy's movement direction instead of across it
- Fixed Ice Wall facing reset during cast gaps: in non-Burst or Humanizer profiles, Invoker now holds the wall alignment during the delay between casts instead of turning back toward the target
