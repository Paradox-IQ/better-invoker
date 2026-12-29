# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.11** (`1601766` bytes, SHA-256 `15110A41E264`)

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

## What's New in v3.5.11 / Что нового в v3.5.11

### Русский
- Исправлено постоянное пересоздание темы интерфейса в каждом кадре при закрытом меню и убран двойной проход подготовки точек автофарма в одном тике
- Исправлен перехват призванных духов во время комбо: после смерти прошлого крипа утилита духов больше не уводит их с вражеского героя обратно на крипов, сохраняя пробуждение союзников от Nightmare
- Исправлена ошибка, из-за которой при выключенных автоатаках в комбо скрипт мог подавлять Sun Strike и Chaos Meteor по врагу с низким здоровьем, а также учтен запрет атаки в Blade Mail
- Исправлены ложные засчитанные промахи и пауза Авто Sun Strike после отмены каста, а попадания теперь точнее отличают Sun Strike от обычных тычек; авто-Refresher после Катаклизма теперь ждет свободного окна героя
- Объединено переключение слотов (колесико, горячие клавиши и клики по панелям): ручной вызов заклинания больше не сбивается прокруткой, а зависший предкаст старого слота очищается везде одинаково
- Улучшены HUD и конфиги: Alt+ЛКМ снова свободно пингует предметы при выключенном переключении по Alt и поддерживает правый Alt; в режиме панели Только КД ожидающее вызова заклинание остается видимым; исправлен импорт битого кода, проверка записи файла экспорта, защита длинных русских названий профилей и удаление старых дубликатов скрипта
- Расширена отладочная запись последнего комбо при включенном Debug log (нулевая нагрузка в обычной игре)

### English
- Fixed UI theme rebuilding every frame while the menu is closed and prevented double auto-farm spot builder steps in a single update tick
- Fixed Forged Spirit utility retargeting back to creeps during combos after a previous creep dies, while keeping ally Nightmare wake-up active
- Fixed combos suppressing Sun Strike and Chaos Meteor on low-HP enemies when combo auto-attacks are turned off, and prevented attack-finish checks from ignoring Blade Mail blocks
- Fixed false Auto Sun Strike miss counts and pauses after cancelled casts, tightened hit detection to separate Sun Strike from normal attacks, and made auto-Refresher after Cataclysm wait until the hero is free
- Unified slot switching across scroll wheel, hotkeys, and panel clicks so manual invocations are no longer cancelled by scrolling and stale precast queues always clear consistently
- Improved HUD and configs: Alt+LMB pings pass through when Alt badge toggling is off with Right Alt support, Spell Bar Cooldown Only keeps pending queued invocations visible, and fixed broken code import fallback, export write error reporting, long Cyrillic profile name collisions, and strict updater duplicate cleanup
- Added last-combo diagnostic summary logging when Debug log is enabled with zero overhead when off
