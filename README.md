# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.9** (`1142007` bytes, SHA-256 `822E48BF6A4E`)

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

## What's New in v3.2.9 / Что нового в v3.2.9

### Русский
- Очистка списка прерываемых и СС-ченнел скиллов (K.CHANNELS): убраны короткие и спам-способности вроде Powershot у Windranger, Primal Spring, Illuminate, Fortune's End, Impalement и Mana Drain; Tornado, Cold Snap и Auto-SS больше не тратятся впустую на них
- Фильтр Sun Strike для небезопасных ченнелов (K.SS_SKIP_CHANNELS): Auto-SS больше не бьет в Echo Stomp Титана или Solar Guardian ДБ, а также проверяет реальный остаток времени ченнела до приземления СС

### English
- Channel Interrupt & Auto-SS Cleanup (K.CHANNELS): removed short/spam abilities such as Windranger Powershot, Primal Spring, Illuminate, Fortune's End, Impalement, and Mana Drain so Tornado, Cold Snap, and Auto-SS are not wasted on them
- Auto-SS Channel Duration & Safety Filter (K.SS_SKIP_CHANNELS): skipped Echo Stomp and Solar Guardian for Auto-SS and enforced remaining channel duration check before firing Sun Strike
