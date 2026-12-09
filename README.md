# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.4** (`1091119` bytes, SHA-256 `A11FE80D825D`)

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

## What's New in v3.2.4 / Что нового в v3.2.4

### Русский
- Комплексная чистка понятности меню без потери настроек: убран дубликат названия Прерывать способности в Авто-сбиве, переименованы неочевидные пункты (Добивать Динамиком после слота 1-12, Визуалы и летал-алерты SS, Приземления только на добивание, Защита от мисклика Ctrl + ЛКМ / Быстрый Alt + ЛКМ) и добавлена 21 подробная подсказка при наведении на ключевые настройки СС, Катаклизма, выбора цели, Hit-and-Run и панелей
- Автоскрытие неиспользуемых биндов слотов: на вкладке Binds теперь показываются только активные слоты по слайдеру Слотов в комбо (лишние скрываются без потери привязок), а заблокированные подпункты предметов и биндов корректно затемняются при выключении
- Оптимизация FPS и чистота кэшей: отключен лишний GPU Render.Blur на мелких плавающих плашках (индикатор D/F над головой и 1-сек тост слота, минус 33% проходов блюра в кадр), исправлено отображение D/F по клавише прекаста во всех режимах и добавлен полный сброс HUD-кэшей между матчами

### English
- Full menu clarity overhaul with 100% config compatibility: resolved duplicate label in Auto Interrupt, clarified ambiguous switches (Continue With Dynamic After Slot, SS Visuals & Lethal Alerts, Landings: Lethal Only, Misclick Guard Ctrl+Click / Quick Alt+Click), and added 21 hover tooltips across Auto Sun Strike, Cataclysm, Target Selection, Hit-and-Run, and Panel Settings
- Clean Binds tab & proper disabled states: unused slot binds above Slot Count are automatically hidden without losing bindings, and item condition / spell bind sub-options now grey out cleanly when disabled
- GPU FPS optimization & inter-match cache hygiene: skipped redundant Render.Blur passes on tiny floating pills (overhead D/F indicator and 1s slot toast, cutting steady-state blur passes by ~33%), fixed overhead D/F visibility while holding Preparation Key in all modes, and cleared all HUD caches on match end
