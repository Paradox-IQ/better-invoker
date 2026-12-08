# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.2** (`1076324` bytes, SHA-256 `7ADFC4EFEFD3`)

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

## What's New in v3.2.2 / Что нового в v3.2.2

### Русский
- Исправлен пропуск Авто Sun Strike после перевода камеры: сначала выполняется самоинвок Sun Strike и повторная проверка цели, и только потом двигается камера (нет холостых рывков), случайное движение камеры игроком больше не сбрасывает отложенный выстрел, увеличен таймаут ожидания серверной камеры Humanizer (с автодоводкой при смещении) и добавлен безопасный фоллбек force_minimap при выключенном ограничении SS только в пределах камеры
- Добавлена Кровавая граната (Blood Grenade) в комбо: работает в Динамике (с предиктом перехвата, защитой от броска в воздух под ветрами и без спама нескольких зарядов поверх активного дебаффа), в палитре Combo Builder (ровно 30 иконок в 3 полных ряда), в списке предметов меню, экспорте/импорте конфигов и бейджах Вкл/Выкл в инвентаре

### English
- Fixed Auto Sun Strike moving camera without casting: self-invoke and target re-check now finish before moving the camera (preventing empty camera snaps), accidental player camera nudges before launch no longer cancel the pending shot, Humanizer server camera wait timeout was extended with recenter recovery, and off-bounds casts safely use force_minimap when SS-only-inside-camera is off
- Added Blood Grenade to combos: supported in Dynamic combo (intercept prediction, anti-airborne Tornado guard, and debuff/flight guard so stacked charges are not spammed), Combo Builder palette (completing an exact 3x10 grid), menu offensive items, config import/export, and inventory On/Off badges
