# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.36** (`1326200` bytes, SHA-256 `F91352296A33`)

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

## What's New in v3.2.36 / Что нового в v3.2.36

### Русский
- Улучшена логика Meteor Hammer и Sun Strike после Tornado: против врагов с готовым эскейпом или защитным предметом (Doppelganger, Force Staff, Eul, BKB, Manta, Blink и др.) скрипт больше не тратит их впустую, пока уровень Quas не позволяет приземлить удар точно в тайминг без окна на побег
- Исправлено подвисание Инвокера на месте после каста дальнего Tornado: теперь герой сразу сближается с целью во время полета и подъема ветров, чтобы вовремя дать продолжение комбо
- Переработан Deafening Blast в Динамическом комбо: скрипт больше не отталкивает убегающую цель с достаточным запасом ХП без Meteor и без летала, а при влете врагов и получении урона вблизи отдает Бласту высокий защитный приоритет, чтобы оттолкнуть и обезоружить нападающего
- Исправлен быстрый каст Deafening Blast и Tornado по бинду: теперь волна всегда летит точно в текущую сторону курсора без промахов из-за движения героя во время Invoke и без лишней подбежки при далеком клике
- Улучшено срабатывание Авто Sun Strike: скрипт теперь видит нейтральные эскейп-предметы врагов, корректно бьет по бегущим целям без блинка/дэша, надежнее ловит короткие станы по целям без эскейпа и не тратит СС в окно приземления из ветров против эскейп-героев

### English
- Improved Meteor Hammer and Sun Strike logic after Tornado: against enemies with a ready escape ability or defensive item (Doppelganger, Force Staff, Eul, BKB, Manta, Blink, etc.), they are no longer wasted until Quas level allows a zero-gap landing hit
- Fixed Invoker standing still after casting long-range Tornado: hero now smoothly closes distance during Tornado flight and lift to follow up cleanly
- Reworked Deafening Blast in Dynamic combo: stops knocking fleeing non-lethal targets farther away without Meteor or peel need, and gives Blast high defensive priority when enemies jump and attack Invoker at close range
- Fixed Quick-Cast Deafening Blast and Tornado spell binds: waves now always fire immediately in the live cursor direction without shooting sideways or backwards from hero movement during Invoke
- Improved Auto Sun Strike reliability: detects enemy neutral dodge items, no longer blocks moving shots on heroes without real blink/dash skills, catches safe short stuns on immobile targets, and avoids landing-gap shots after cyclones against escape heroes
