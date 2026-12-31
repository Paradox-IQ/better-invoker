# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.6.0** (`1669619` bytes, SHA-256 `0C4ABC1487B8`)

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

## What's New in v3.6.0 / Что нового в v3.6.0

### Русский
- Улучшен прицел Tornado по быстро бегущим целям: касательное упреждение учитывает реальный разворот героя и радиус смерча (включая скорости выше 580 MS), без ухудшения на ближних целях и резких остановках
- Исправлены ранние срабатывания заклинаний в воздух: устранена ошибка знака таймера Chaos Meteor (-27..-53 мс в неуязвимость на каждом Tornado/Eul), ранний EMP на длинных подъемах, переоценка разворота Meteor Hammer, Cold Snap в полет Eul, неподвижный прогноз по движущемуся Wind Waker и ложный ранний сброс полета Tornado
- Добавлен учет таймера подъема цели под курсором в режиме Комбо по курсору, а также исправлен учет быстрого бинда Tornado
- Исправлены боевые баги: недостижимые предметы в режиме Без движения, двойной EMP после Refresher, физический барьер при добивании с руки в воздухе, авто-Refresher без продолжения, разворот EBlade, стенка за спину, отмена старого Invoke при смене слота, Shift-очередь, подтверждение Ghost Walk, сбитие канала Hammer и устаревшая точка Авто-SS
- Усилена защита от потери правленных локальных копий скрипта и конфликтов хранилища слотов; улучшены выбор цели авто-сбива, защита активных SS/Meteor/EMP от своего Blast, расчет тиков Meteor и деления SS, отмена ложных промахов Авто-SS, отключение нейтралок без задержки и очистка кэша атак союзников
- Исправлен захват жестов в редакторе слотов (с кнопкой Отмена на 1 шаг), перекрытие кнопок SS над портретами при масштабе 150%, отображение источника таймера Eul/Waker/Tornado и отметка выключенной группы в инвентаре

### English
- Improved Tornado aim against fast runners: tangent lead accounts for hero turn time and Tornado radius (including speeds above 580 MS) without harming close targets or sudden stops
- Fixed premature spell hits into airborne targets: resolved the Chaos Meteor timer sign bug (-27..-53 ms early on every Tornado/Eul lift), early EMP on long lifts, Meteor Hammer turn overestimation, Cold Snap into Eul flight, zero lead on moving Wind Waker, and false premature Tornado miss resets
- Synced lift timing for unambiguous targets in Cursor Combo and tracked quick-bind Tornado flights
- Fixed combat bugs: out-of-range items in No Movement mode, double EMP after Refresher, physical barriers in air attack-finish checks, unplayable auto-Refresher casts, EBlade turn timing, backwards Ice Wall fallback, stale Invoke on slot switch, Shift-queued orders, Ghost Walk confirmation, stunned Hammer channels, and stale Auto-SS positions
- Hardened local edited copy protection and slot store conflict guards; improved best-reachable auto-interrupt, active SS/Meteor/EMP protection from own Blast, Meteor lethal tick timing, SS split forecasting, false Auto-SS miss prevention, instant neutral uncheck, and ally attack cache cleanup
- Fixed Combo Builder gesture ownership (with 1-step Undo), 150% topbar SS pill overlap, Eul/Waker/Tornado world timer sources, and disabled-group inventory badge labels
