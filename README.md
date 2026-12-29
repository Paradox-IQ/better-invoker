# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.9** (`1579772` bytes, SHA-256 `0CC2D199BCD3`)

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

## What's New in v3.5.9 / Что нового в v3.5.9

### Русский
- Убраны преждевременные повторные нажатия Invoke при обычном пинге: теперь проверка ответа сервера использует полный двусторонний пинг и не перебивает успешный вызов заклинания
- Улучшен авто-предкаст: готовые Forge Spirit и Alacrity в слоте D больше не останавливают подготовку навсегда, а Ghost Walk удерживает защиту на время инвиза или низкого здоровья; утилиты убраны из раннего списка боевых заклинаний предкаста
- Исправлена мгновенная смена типа сфер в авто-сферах и атаке под Exort: добавлена минимальная пауза между сменой сфер с учетом выбранного плавного темпа
- Улучшено распознавание ручных кастов и работа ручного предкаста: клики движения и камеры больше не превращают срабатывания сторонних скриптов в ручные паузы, а стики и другие предметы не сбрасывают запущенный предкаст по кнопке
- Исправлено переключение слотов прямыми клавишами: незапущенная очередь Invoke от прошлого слота теперь аккуратно очищается так же, как при прокрутке колесиком

### English
- Fixed premature Invoke retries on normal ping: confirmation wait now uses full round-trip latency so a valid Invoke is no longer pressed twice before the server replies
- Improved auto-precast: ready Forge Spirit and Alacrity in slot D no longer freeze preparation indefinitely, Ghost Walk protection stays bounded to stealth or low HP, and utility buffs no longer count as early combat openers
- Fixed instant orb-type flips in Auto Orbs and Exort on Attack: added minimum spacing across orb changes respecting the selected Smooth Humanizer mode
- Improved manual cast detection and manual precast stability: move and camera clicks no longer classify external script casts as manual pauses, and items like Magic Stick or Bottle no longer cancel an active Prepare Spells key request
- Fixed direct slot hotkeys leaving an unstarted Invoke queued from the previous slot, matching scroll-wheel switching
