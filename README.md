# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.5.13** (`1625392` bytes, SHA-256 `8926E30456EC`)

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

## What's New in v3.5.13 / Что нового в v3.5.13

### Русский
- Исправлен выбор Deafening Blast вместо Chaos Meteor против врагов ближнего боя: стоящий рядом, оглушенный, превращенный или замедленный стеной противник больше не считается атакующим, а реальные атаки в упор и защита при низком здоровье сохранены
- Улучшены комбо с Ethereal Blade и Dagon: скрипт теперь учитывает урон от основного атрибута цели, ждет прилета снаряда перед нажатием Dagon и сбрасывает ожидание при отмене каста
- Исправлен Blink в фиксированных слотах и прыжки через препятствия: проверка точки приземления ищет безопасный запасной вариант со сдвигом или под углом, слот не зависает при недоступном прыжке, а перезарядка фиксируется до отправки приказа
- Исправлены предкаст, Refresher и добивание: устранено зависание при включенном первом заклинании в D и лишний предкаст на пустом слоте, уточнены проверки маны и разрешения Cataclysm для Refresher, а Sun Strike в воздухе больше не пропускается при выключенных автоатаках, обезоруживании, Blade Mail или сейвах врага
- Уточнены тайминги и совместимость: исправлена работа библиотек без глобального окружения, расчет задержки сети, фильтр лечения и времени прогноза союзного урона, учет разделенного Sun Strike, Exort на автоластхите в режиме только комбо, Ghost Walk и дистанция в антиинициаторе, выбор цели Spirit Bear, дальность Force Staff, Caduceus и Hurricane Pike по врагу и длительности каналов

### English
- Fixed Deafening Blast replacing Chaos Meteor against melee enemies: nearby, stunned, hexed, or wall-slowed enemies no longer count as attacking Invoker while genuine melee attacks and low-HP peel remain active
- Improved Ethereal Blade and Dagon combos: damage calculation now includes the target primary attribute bonus, Dagon waits for incoming Ethereal projectile arrival, and cancelled casts clear the pending wait
- Fixed Blink stalls in fixed slots and cliff landings: landing checks now evaluate step-back and angled safe spots without blocking cliffs, unavailable jumps skip cleanly, and cooldown is recorded before casting
- Fixed Precast, Refresher, and air Sun Strike checks: resolved the first-spell-in-D deadlock and empty-slot precast, tightened Refresher mana and Cataclysm checks, and prevented skipping lethal air Sun Strike when combo auto-attacks are off, disarmed, blocked by Blade Mail, or the enemy has escapes
- Improved timings and compatibility: fixed direct runtime library lookups, accurate one-way and round-trip latency math, incoming ally damage clock and heal filtering, split Sun Strike hit tracking, Exort auto-orbs during LastHit in combo-only mode, anti-initiator Ghost Walk and range checks, Spirit Bear targeting, enemy cast ranges for Force Staff, Caduceus, and Hurricane Pike, and channel durations
