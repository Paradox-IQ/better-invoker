# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.20** (`1038489` bytes, SHA-256 `EC71B57EB848`)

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

## What's New in v3.1.20 / Что нового в v3.1.20

### Русский
- Исправлен сброс Фиксированной цели в файте при касте Tornado или Blink: полет Tornado теперь регистрируется сразу в момент каста, а радиус удержания зафиксированной цели больше не схлопывается при уходе ветров/блинка на КД и не перескакивает на стоячего рядом врага
- Исправлено подвисание комбо после смерти цели: при переключении на следующего врага с зажатой кнопкой комбо волна слота и старые флаги (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) сразу сбрасываются, и комбо мгновенно стартует по новой цели без отпускания клавиши
- Исправлен предварительный каст по клавише: добавлен фоллбек для слотов (1-5) при КД спеллов, удержание клавиши прекаста теперь очищает постороннюю очередь инвока и протухшую цель и не стопается об паузу чужих кастов

### English
- Fixed Locked target dropping onto a nearby enemy right after casting Tornado or Blink: Tornado flight is now recorded immediately on cast and locked-target retention range no longer collapses when Tornado/Blink goes on cooldown
- Fixed combo stalling after killing a target while holding the combo key: switching to the next target now resets slot wave state and stale flags (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) immediately so the combo starts cleanly on the new enemy
- Fixed Prepare Spells (By Key) occasionally not firing: added cooldown fallback for custom slots (1-5), holding the prepare key now clears unrelated invoke queues and stale targets, and manual prepare is no longer blocked by external cast yield or humanizer throttling
