# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.4.5** (`1445617` bytes, SHA-256 `18AEDE702555`)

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
4. Если включён встроенный **`General -> Kill Stealer`** в Umbrella, отключите в нём скиллы Инвокера (минимум `Sun Strike`) и «подсчёт стила с руки» — иначе он отменяет тычки в комбо и мешает Авто-SS.
5. Дальше перекачивать ничего не нужно: встроенное автообновление само предложит скачать свежую версию прямо в меню.

## Quick Install (EN)
1. Click [`invoker_pro.lua`](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua) to download the latest release directly.
2. Place the file inside your Umbrella `scripts` folder.
3. Reload scripts, open **`Heroes -> Hero List -> Invoker Pro`**, and disable the default Invoker script.
4. If Umbrella's built-in **`General -> Kill Stealer`** is enabled, disable Invoker spells (at least `Sun Strike`) and right-click killsteal calculation inside it — otherwise KS can cancel combo attacks and conflict with Auto Sun Strike.
5. No manual re-downloads needed afterward — the built-in auto-updater notifies and updates inside Dota 2.

---

## What's New in v3.4.5 / Что нового в v3.4.5

### Русский
- Исправлено возможное залипание кликов мыши по слотам и кнопкам HUD: сброс залипшего состояния перехвата клика при новом нажатии ЛКМ и корректная обработка нулевого времени кадра, чтобы вкладки конструктора комбо и выдвижная панель слотов не переставали реагировать
- Исправлено перекрытие кликов на панели комбо: панель биндов больше не блокирует нажатия по слотам при наложении, а уголок растягивания не перехватывает клик по последнему слоту в режиме Динамики или без превью
- Синхронизировано переключение слотов при открытом конструкторе комбо: выбор слота на панели комбо, биндами или колесом мыши сразу переключает активную вкладку конструктора, а закрытие конструктора горячей клавишей корректно отменяет перетаскивание

### English
- Fixed mouse clicks potentially stopping on combo slots and HUD buttons: cleared stale click-swallow state on fresh LMB press and guarded zero frame-time steps so Combo Builder tabs and the expandable Combo Bar tray never freeze
- Fixed Combo Bar click blocking: Keybinds Panel no longer swallows clicks on overlapping Combo Bar slots, and the bottom-right resize grip yields to the last slot button when Dynamic mode or queue preview is hidden
- Synced slot switching with open Combo Builder: changing slots via Combo Bar, hotkeys, or mouse wheel immediately updates the open Builder tab, and closing Builder by hotkey cleanly cancels active dragging
