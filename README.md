# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.4.0** (`1413006` bytes, SHA-256 `823EB378EE99`)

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

## What's New in v3.4.0 / Что нового в v3.4.0

### Русский
- Умная работа с Mirror Shield и Linken's Sphere: Mirror Shield теперь аккуратно сбивается безопасными кнопками (без отражения Hex, Orchid, Eul или Nullifier обратно в Инвокера) вместо полной блокировки комбо, а Cast Guard отменяет направленный каст при внезапном появлении Линки или Mirror Shield во время разворота
- Учет бонуса к дальности каста (Aether Lens, нейтральные предметы и таланты): комбо и Blink Dagger теперь используют реальную увеличенную дальность заклинаний и предметов, не тратя лишнее время на сближение
- Точные тайминги и защита от наложений: исправлена длительность Eul и Wind Waker против врагов с сопротивлением эффектам, а BKB и Minotaur Horn больше не прожимаются поверх уже активного иммунитета к эффектам
- Надежность реакций и плавность сфер: пошаговое включение трех Wex после Ghost Walk без пропуска нажатий, единая проверка всех видов контроля на Инвокере и повторная проверка цели после Invoke для авто-сбития, диспела и анти-инициации
- Усиленный Auto Sun Strike и оптимизация FPS: добавлен стил Рошана в тумане войны, более точный анти-оверкилл с учетом летящих снарядов и периодического урона союзников, улучшенное отслеживание врагов в тумане и снижение нагрузки при автофарме и отрисовке

### English
- Smarter Mirror Shield and Linken's Sphere handling: Mirror Shield is now broken with safe spells and items (never reflecting Hex, Orchid, Eul, or Nullifier back onto Invoker) instead of locking out targeted combos, and Cast Guard cancels targeted casts if Linken or Mirror Shield appears mid-turn
- Cast Range Bonus support (Aether Lens, neutral items, and talents): combos and Blink Dagger now use true effective cast range instead of walking unnecessarily close
- Accurate timings and overlap protection: fixed Eul and Wind Waker cyclone duration against high Status Resistance targets, and prevented BKB and Minotaur Horn from overlapping active debuff immunity
- More reliable reactions and smoother orb switching: stepped triple-Wex activation after Ghost Walk without dropped presses, unified self-incapacitation checks across saves and automation, and post-Invoke target re-validation for auto-interrupt, dispel, and anti-initiation
- Upgraded Auto Sun Strike and FPS optimization: added Roshan steal through fog of war, more accurate anti-overkill using incoming ally projectiles and DoT prediction, improved fog position tracking, and reduced frame allocations in Auto-Farm and rendering
