# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.6.1** (`1701326` bytes, SHA-256 `7DEF619FCF53`)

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

## What's New in v3.6.1 / Что нового в v3.6.1

### Русский
- После резкой остановки врага Tornado перестаёт целиться по прежнему направлению бега. Скрипт дольше отслеживает полёт, если цель отдаляется
- Авто Sun Strike сравнивает доступные цели, учитывает входящих в круг крипов и повторно проверяет урон и контроль после Invoke и перевода камеры
- Если один неподвижный крип мешает добить стоящую цель, Авто Sun Strike может немного сместить прицел. Подсказка над героем показывает деление урона
- После Refresher учитываются обе зоны EMP. Перед приоритетным Blast скрипт оценивает, сколько раз Meteor заденет цель после отталкивания
- Форж дожидается вылета снаряда по ручной команде. Выбор точки фарма Ice Wall больше не зависит от отрисовки подсказок
- Добавлены метки активных нейтральных предметов. Подсказка на метке показывает автоприменение, сбитие Линки и явные шаги в слотах

### English
- Tornado stops leading a target that has come to a halt. Flight tracking follows a retreating target for longer when needed
- Auto Sun Strike compares eligible targets, accounts for creeps entering the area and checks damage and control again after Invoke and camera movement
- Auto Sun Strike can adjust its aim to avoid splitting lethal damage with one stationary creep. The health bar hint shows damage sharing
- Both EMP zones are tracked after Refresher. Before prioritizing Blast, the script estimates how knockback would affect Meteor hits
- A manually ordered Forged Spirit can launch its attack before rejoining the combo. Ice Wall farming chooses its spot independently of HUD updates
- Active neutral items now have inventory badges. Hover over a badge to see automatic use, Linken's breaking and explicit combo steps
