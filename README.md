# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.3** (`1550866` bytes, SHA-256 `6BB0401FC5C7`)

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

## What's New in v3.5.3 / Что нового в v3.5.3

### Русский
- Исправлена заморозка комбо в тимфайтах из-за чужого Blade Mail: если враг рядом с целью включил Blade Mail, Динамика и слоты теперь пропускают опасный AoE-каст и продолжают комбо безопасными способностями и предметами вместо паузы на все время возврата
- Исправлено поведение Динамики под сайленсом: скрипт больше не зацикливается на попытках каста заклинаний и сразу продолжает использовать доступные предметы (Hex, Shiva, Orchid, Starforge и др.)
- Исправлен завышенный приоритет Alacrity в Динамике: планировщик больше не тратит время на инвок и каст Alacrity раньше основных боевых заклинаний, оставляя баф на финал комбо и окна ожидания

### English
- Fixed teamfight combo stalls caused by a nearby enemy activating Blade Mail: Dynamic mode and slots now skip the unsafe AoE cast and continue with safe spells and items instead of pausing the entire combo
- Fixed Dynamic mode stalling while silenced: the planner now stops selecting uncastable spells while silenced and immediately uses available offensive items (Hex, Shiva, Orchid, Starforge, etc.)
- Fixed Alacrity taking priority over core combat spells in Dynamic mode: the planner no longer invokes or casts Alacrity ahead of main damage and control spells, saving it for late-combo filler and wait windows
