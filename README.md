# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.3** (`1079326` bytes, SHA-256 `766FA1031D8A`)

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

## What's New in v3.2.3 / Что нового в v3.2.3

### Русский
- Исправлен кривой прогресс-бар перезарядки на иконках Spell Bar и Combo Bar: вместо искривляющейся рамки теперь рисуется ровный аккуратный нижний индикатор КД внутри иконки
- Добавлен новый режим предварительного каста Только слоты (1-12): авто-подготовка работает только когда выбран кастомный слот 1-12, а в Динамике (D) не вмешивается
- Улучшена читаемость меню: Атакующие предметы свернуты в аккуратный выпадающий MultiSelect как остальные списки, Предвар. каст в D переименован в Первый спелл в слот D, а Пауза авто-функций после каста отделена от задержки Автосфер и получила точное описание

### English
- Fixed crooked cooldown progress border on Spell Bar and Combo Bar icons: replaced with a crisp pixel-aligned bottom cooldown bar inside each icon
- Added Custom Slots Only (1-12) mode to Prepare Spells: auto-preparation runs only when a custom slot 1-12 is active and stays hands-off in Dynamic (D)
- Menu clarity polish: collapsed Offensive Items into a compact dropdown MultiSelect matching other item selectors, clarified First Spell in Slot D wording, and cleanly decoupled Manual Cast Auto-Pause from Auto Orbs delay with updated tooltips
