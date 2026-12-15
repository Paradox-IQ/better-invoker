# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.3.3** (`1386246` bytes, SHA-256 `C6DA07C864E4`)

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

## What's New in v3.3.3 / Что нового в v3.3.3

### Русский
- Переработана боевая постановка Ice Wall (без Аганима) против догоняющих и убегающих врагов: герой больше не бежит навстречу врагу, который сам бежит на Инвокера (сразу разворачивается и ставит стенку перед лицом на пути погони), не попадает в бесконечные танцы туда-сюда при погоне за убегающей целью через крипов, вставляет тычки во время сближения и добивает с руки просевшего убегающего врага вместо лишнего разворота на стенку
- Исправлена кривая постановка Ice Wall в автофарме двойного кемпа на верхнем мидовом споте сил тьмы (и повышена точность разворота на всех кемпах): убран принудительный порядок молоток раньше стенки на этом споте (из-за которого крипы окружали и сдвигали героя в скалу до каста стенки), а перед кастом Ice Wall теперь гарантированно завершается поворот и гасится инерция шага с защитой от разворота на автоатаку

### English
- Reworked non-Scepter combat Ice Wall alignment against chasing and fleeing enemies: stops walking straight into an enemy chasing Invoker (immediately turns to drop Ice Wall across their chase path), eliminates infinite approach-turn ping-pong when chasing through creeps, weaves ready auto-attacks while closing distance, and finishes low-HP fleeing targets with right-clicks instead of dancing for an angle
- Fixed crooked Auto-Farm Ice Wall on the Dire upper mid rock double-camp (and hardened wall turn accuracy on all camps): removed the forced Hammer-first override on that camp (where creeps crowded and pushed Invoker into the cliff before Ice Wall), and ensured full turn settle plus movement stop before casting Ice Wall so cliff slide or auto-attack cannot twist the cast angle
