# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.3.1** (`1357844` bytes, SHA-256 `8DFE2EE6EBA8`)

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

## What's New in v3.3.1 / Что нового в v3.3.1

### Русский
- Исправлены ложные выстрелы Авто Sun Strike в мид и в пустые точки в начале игры: скрипт теперь жестко отсекает союзные ТП (включая свой ТП и ТП на союзные вышки), отменяет выстрел при фейке или отмене ТП во время инвока и камеры, сузил радиус сопоставления туманного старта ТП и игнорирует нулевую координату центра карты
- Защищен слот D от неожиданной подмены перед ручным кастом: автоматический предварительный каст больше не перезаписывает готовых к применению Форжей, Alacrity или Ghost Walk в слоте D, пока вы сами их не нажмете или не запустите комбо
- Исправлено случайное снятие невидимости: авто-прекаст больше не сбивает Ghost Walk и любой инвиз, а авто-сферы не сбивают руну невидимости, Glimmer, Shadow Blade и Moonlight Shadow (переключение сфер внутри Ghost Walk сохранено)
- Поправлены проверки Авто-СС и Катаклизма: выстрел по бегущей цели отменяется, если враг остановился во время инвока или перевода камеры, анти-оверкилл больше не путает союзных мили-крипов на линии с ударами по герою, а настройка фильтра скиллов для Катаклизма теперь корректно учитывает потоковые способности

### English
- Fixed false Auto Sun Strike shots into mid and empty ground early game: strictly rejects allied TPs (including self TP and TPs to allied towers), aborts shots if a TP is cancelled during invoke or camera move, tightened fog TP-start matching radius, and rejects uninitialized zero-origin map center coordinates
- Protected slot D from surprise swaps before manual casts: automatic precast no longer overwrites ready Forge Spirit, Alacrity, or Ghost Walk sitting in slot D until you cast them or start a combo
- Fixed accidental invisibility breaks: automatic precast no longer breaks Ghost Walk or any invisibility, and Auto-Orbs no longer breaks Invisibility Rune, Glimmer Cape, Shadow Blade, or Moonlight Shadow (orb switching inside Ghost Walk remains intact)
- Fixed Auto-SS and Cataclysm edge checks: moving shots abort cleanly if the target stops running during invoke or camera movement, anti-overkill no longer counts out-of-range allied melee creeps hitting lane creeps, and Cataclysm skill-filter toggle now applies to enemy channeled spells too
