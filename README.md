# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.21** (`1239048` bytes, SHA-256 `449178E6C273`)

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

## What's New in v3.2.21 / Что нового в v3.2.21

### Русский
- Убрано вклинивание EMP между Tornado и Meteor Hammer на ближней и средней дистанции: Хаммер теперь резервируется еще во время полета Ветров, EMP не съедает 0.25-0.35с перед началом каста, а в Динамике Хаммер идет через единую логику приоритетов без обхода буферов
- Умные связки Meteor Hammer без срабатывания на голый Cold Snap: Хаммер больше не ченнелится только под Cold Snap при наличии нормального сетапа, зато уверенно кидается в Cold Snap + Ice Wall (с упреждением ползущей цели) и под отталкивание Deafening Blast (с точным предсказанием точки остановки и мгновенным кастом краем)
- Исправлена нулевая секунда после Hex (hex_flight): на самом первом тике сразу после Хекса больше не проскакивают Cold Snap или Forge Spirit перед связкой Shard EMP -> Ice Wall
- Dynamic Sun Strike больше не отменяется после Chaos Meteor + Deafening Blast или в Ice Wall только из-за наличия Eul / Force Staff / BKB у врага: СС стабильно дожимает урон в отбрасывании Бластом, под Стенкой с Метеором и в ближней драке (пропуск остается только для немолчащих и незарученных блинков)

### English
- Fixed EMP squeezing between Tornado and Meteor Hammer at close/mid range: Dynamic now detects ready Hammer during Tornado flight so EMP respects the 0.65-0.90s time buffer instead of stealing 0.25-0.35s before Hammer, and routes Dynamic Hammer through one unified path
- Smarter Meteor Hammer combos without bare Cold Snap triggers: stopped channeling Hammer on Cold Snap alone when better setup is available, while enabling Hammer under Cold Snap + Ice Wall (with movement lead) and Deafening Blast knockback (predicting exact knockback landing spot with immediate edge-cast)
- Added frame-0 Hex tracking (hex_flight): prevents Cold Snap or Forge Spirit from leaking on the single tick between Hex cast and modifier sync before Shard EMP -> Ice Wall
- Dynamic Sun Strike after Chaos Meteor + Deafening Blast + Ice Wall is no longer blocked just because the enemy owns Eul's / Force Staff / BKB: follows through during Blast knockback, Ice Wall + Meteor, and melee engagement (skipping only unsilenced, unrooted mobility abilities)
