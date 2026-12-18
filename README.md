# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.4.2** (`1422201` bytes, SHA-256 `0C0A87DCB9EF`)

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

## What's New in v3.4.2 / Что нового в v3.4.2

### Русский
- Исправлен экспорт и импорт конфигов: флаг приземлений Sun Strike больше не конфликтует со слотами комбо и не сбрасывает сохраненные связки, а фильтры Auto Sun Strike корректно сохраняются и загружаются из базы
- Повышена надежность автообновления и защиты копий: обновление не заменяет файл при сбое резервной копии, не удаляет локально измененные копии той же версии, а случайное отпускание кнопки мыши вне кнопки в карточке больше не запускает действие
- Исправлены ошибки Cataclysm и Refresher: враги в Astral и Disruption больше не считаются уязвимыми раньше времени выхода, цель и число врагов перепроверяются после Invoke, отложенный Refresher соблюдает все ограничения и ману, а в курсор-динамике Refresher и Refresher Shard не тратятся в пустую землю
- Исправлены боевые баги и тайминги: инвертированный знак смещения тайминга падения из Tornado и Eul, отказ от добивающих спеллов под обезоруживанием, пауза при уходе в невидимость, ложный Ghost Walk при открытии чата или магазина, лишние прыжки Blink в режиме инициации, обнаружение вражеского канала Meteor Hammer и учет магического барьера в анти-оверкилле
- Исправлены ошибки интерфейса и стабильности: клики сквозь окно конструктора комбо, ложный индикатор KILL при перезарядке Invoke, таймер активного Sun Strike, подсветка переключателей в панели биндов, сортировка Форжей и утечки глобальных переменных

### English
- Fixed config export and import: the Sun Strike landing flag no longer collides with combo slots or wipes saved combos, and Auto Sun Strike skill filters load and save properly from storage
- Hardened auto-updater and duplicate safety: updates abort instead of overwriting if backup creation fails, same-version copies with local changes are never deleted as duplicates, and releasing mouse click from outside an update card button never triggers it
- Fixed Cataclysm and Refresher logic: enemies banished in Astral or Disruption are no longer counted as vulnerable before exiting banishment, targets and quorum are re-validated after Invoke, delayed Refresher respects all locks and mana checks, and cursor dynamic combos never waste Refresher Orb or Shard on empty ground
- Fixed combat bugs and timings: corrected inverted Tornado/Eul drop offset slider sign, stopped disarmed Invoker from skipping lethal spells for right-clicks, fixed invisibility pause initialization, prevented Ghost Walk when opening chat or shop, fixed close-range Blink in initiation mode, added enemy Meteor Hammer channel detection, and fixed magic barrier accounting in anti-overkill
- Fixed HUD and stability issues: blocked click-through inside the Combo Builder window, fixed false KILL indicator while Invoke is on cooldown, fixed active Sun Strike timer display, fixed toggle highlight in Keybinds Panel, fixed Forged Spirits sort ordering, and removed accidental global leaks
