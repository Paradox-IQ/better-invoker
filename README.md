# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.20** (`1224280` bytes, SHA-256 `25FFC722A173`)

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

## What's New in v3.2.20 / Что нового в v3.2.20

### Русский
- Исправлена постановка обычной Ice Wall в упоре: убран лишний отход назад на дистанции 80-145 юнитов (который разворачивал Инвокера спиной к цели и вызывал задержки и промахи), допуск ближней зоны приведен к реальной геометрии Стенки (pf >= 92), а каст больше не срабатывает посреди разворота
- Уточнена связка Hex + Shard EMP + Ice Wall в Динамике: после Хекса скрипт сразу ставит Shard EMP и сразу следом Ice Wall (не сливая заранее Cold Snap, Meteor и Blast до Стенки и не опуская Стенку вниз после КД EMP)
- Убран зазор на Meteor Hammer после Tornado: EMP больше не влезает перед Хаммером при нехватке запаса времени (требуется запас 0.65-0.90с вместо 0.25с), добавлен ранний старт Хаммера в конце полета Tornado при коротком подбросе и поджат тайминг падения под цели с Eul / BKB

### English
- Fixed point-blank non-Scepter Ice Wall: stopped unnecessary backwards stepout at 80-145u (which turned Invoker away from melee targets and caused delays/misses), aligned near-edge geometry with true Ice Wall reach (pf >= 92), and tightened mid-turn cast gating
- Refined Dynamic Hex + Shard EMP -> Ice Wall sequencing: after Hex, Dynamic immediately casts Shard EMP followed directly by Ice Wall instead of dumping Cold Snap/Meteor/Blast first or dropping Ice Wall priority once EMP goes on cooldown
- Tightened Tornado -> Meteor Hammer timing: stopped EMP from squeezing before Hammer without sufficient time buffer (0.65-0.90s instead of 0.25s), enabled late-flight Hammer pre-channeling for shorter lifts, and tightened landing offset against Eul/BKB owners
