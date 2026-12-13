# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.38** (`1342437` bytes, SHA-256 `DF6911EF8208`)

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

## What's New in v3.2.38 / Что нового в v3.2.38

### Русский
- Добавлена настройка очереди клика на панели перезарядок (Очередь клика при КД Invoke): если нажать на иконку спелла во время перезарядки Invoke или сразу после клика по первому спеллу, второй спелл встанет в очередь с подсветкой на панели и автоматически сварится сразу по готовности Invoke (повторный клик отменяет)
- Добавлена память кемпов до следующей минуты для автофарма стенкой: скрипт запоминает зачищенные и увиденные пустыми кемпы до спавна на :00 (и сбрасывает метку, если там снова появляются крипы), поэтому герой больше не бегает проверять пустые кемпы в тумане и не ставит стенку в пустоту
- Обновлена визуализация двойных кемпов: зачищенные кемпы приглушаются на земле, а для полностью пустой пары показывается обратный отсчет до следующего спавна крипов

### English
- Added Spell Bar click queue toggle (Queue Click on Invoke CD): clicking a spell icon while Invoke is on cooldown or right after another spell click queues it with an icon highlight and automatically invokes it the moment Invoke is ready (click again to cancel)
- Added per-minute camp memory for Ice Wall Auto-Farm: remembers cleared and seen-empty neutral camps until the next :00 spawn minute (resetting immediately if creeps appear), preventing the hero from walking into empty camps in fog or casting Ice Wall on empty ground
- Updated Double-Camp Visualizer: cleared camps are dimmed on the ground and fully cleared pairs display a countdown until the next minute creep respawn
