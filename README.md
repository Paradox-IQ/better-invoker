# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.24** (`1276999` bytes, SHA-256 `CA7B3357816C`)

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

## What's New in v3.2.24 / Что нового в v3.2.24

### Русский
- Исправлен пропуск агра второго кемпа при автофарме Ice Wall: сброс базовой метки вылета тычки (aggro_launch_base) и проверка цели снаряда больше не засчитывают тычку по первому кемпу как атаку второго кемпа на следующем тике
- Исправлена кривая Стенка и уход с кружка ВСТАТЬ: герой немедленно фиксируется HoldPosition (bypass = true) при завершении поворота или дрифте дальше 30 юнитов во время Инвока, ужесточен возврат к точке, а подбор угла Стенки придерживается разметки в узком секторе +-8 градусов без ложного штрафа ближних крипов
- Исправлен промах Meteor Hammer / Starforge в пустую воду при одном живом кемпе: убран ранний сброс в базовую точку и ограничение смещения 220 юнитами, добавлен поиск лучшего кластера по реальному радиусу падения и пропуск каста без целей
- Ускорено прохождение кемпов в тумане и при боди-агре: снижен порог остановки в тумане, ускорено подтверждение пустого кемпа и добавлено мгновенное распознавание уже сагренных крипов без ожидания лишней тычки

### English
- Fixed skipped aggro on the second camp in Ice Wall auto-farm: snapshotting aggro_launch_base and checking the launched projectile target prevents camp 1's attack projectile from completing camp 2 on the next tick
- Fixed crooked Ice Wall angles and hero drifting past the STAND circle: sends HoldPosition (bypass = true) immediately on turn completion or >30u drift during Invoke, tightens stand re-centering, and keeps angle sweep within +-8 deg around the preset frame without penalizing close melee creeps
- Fixed Meteor Hammer / Starforge landing on empty river ground when only one camp is visible: removed early anchor fallback and the 220u tether, picking the best predicted creep cluster across full cast range and skipping cast if 0 creeps are hit
- Eliminated fog and body-aggro stalls: lowered fog walk stop distance, shortened empty-camp confirmation timers, and immediately marks chasing body-aggroed creeps as pulled without winding up a redundant right-click
