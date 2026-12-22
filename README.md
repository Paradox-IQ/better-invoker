# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.0** (`1549860` bytes, SHA-256 `B0B08BB03186`)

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

## What's New in v3.5.0 / Что нового в v3.5.0

### Русский
- Переработана Динамика и совместный планировщик: расчет цепочек заклинаний, предметов и второй прокрутки через Refresher на горизонте до 4.5 с с адаптивной глубиной, учетом маны, перезарядок, времени Invoke, текущих D/F, контроля и кнопок защиты врага; работает при обоих положениях приоритета D/F и снижает лишнее перебирание слотов при смещении дистанции
- Добавлен четвертый режим Blink (Адаптивный): сам подбирает дистанцию и оптимальный угол прыжка вокруг цели под Ice Wall, Chaos Meteor, Deafening Blast и Tornado с проверкой препятствий, перепадов высоты, опасных зон и лишних врагов рядом; прежние режимы и ручной Blink в слоте сохранены
- Добавлена настройка Атаковать в Blade Mail (выключена по умолчанию): скрипт защищает атаки, комбо, Авто-SS и форжей от возврата урона при активном Blade Mail; доработаны связки Hex -> EMP с Shard -> Meteor Hammer / Starforge и окна продления контроля
- Усилена защита фиксированных слотов и прицеливание: исправлен режим Только слот (без обходов через авто-Blink и посторонние предметы), защищены старт Cold Snap -> Ice Wall -> Sun Strike / Cataclysm и приоритет Tornado; улучшены постановка Ice Wall по движущейся цели, ближний Chaos Meteor, синхронизация Blast с прокатом Meteor и притяжением EMP, а также прогноз Sun Strike и дальности Hammer после отталкивания
- Улучшены HUD, ввод и надежность хранения: метки предметов в инвентаре переключаются только полноценным кликом по одной метке (перетаскивание предметов больше не сбивает настройки), в Динамике убрано мелькание частых статусов каста, обновлены переносы подсказок EN/RU, все 32 бинда обновляют подписи при смене языка, а сохранение переведено на чистый db с одноразовым переносом старого профиля

### English
- Overhauled Dynamic combo planner: joint 4.5s adaptive-depth search across all 10 spells, offensive items, and Refresher second rotations accounting for mana, cooldowns, Invoke time, current D/F, control windows, and enemy defenses; active with Ready D/F Priority both on and off, with stabilized decisions that stop pointless D/F cycling
- Added Adaptive Blink mode: automatically picks optimal jump distance and flanking angle around the target for Ice Wall, Chaos Meteor, Deafening Blast, and Tornado while checking obstacles, elevation, danger zones, and nearby threats; previous Blink modes and explicit slot Blink keep their behavior
- Added Attack into Blade Mail toggle (off by default) to protect attacks, combos, Auto Sun Strike, and Forged Spirits from active Blade Mail reflection; refined Hex -> EMP Shard -> Meteor Hammer / Starforge windows and control chaining
- Hardened fixed combo slots and aiming: fixed Slot Only item mode (no unintended auto-Blink or stray item bypasses), protected Cold Snap -> Ice Wall -> Sun Strike / Cataclysm openers and Tornado priority; improved Ice Wall alignment on moving targets, close-range Chaos Meteor aim, Blast sync with Meteor roll and EMP Shard pull, plus post-knockback Sun Strike and Hammer reach checks
- Improved HUD, input, and storage reliability: inventory item badges now require a clean click-and-release on the same badge so dragging items never misfires toggles, removed noisy cast-status flicker in Dynamic, refined EN/RU tooltip wrapping, refreshed all 32 bind names on language switches, and moved persistence cleanly to db with one-time legacy import
