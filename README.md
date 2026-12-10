# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.23** (`1270997` bytes, SHA-256 `515F5FB6E3B0`)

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

## What's New in v3.2.23 / Что нового в v3.2.23

### Русский
- Точная постановка Ice Wall при автофарме без шага вперед: убран лишний шаг вперед во время разворота (герой крутится строго на месте без сползания со спота), добавлен живой подбор угла Стенки в секторе +-30 градусов по реальным позициям крипов обоих кемпов и ужесточен допуск поворота до 6 градусов с анти-спамом приказов
- Сильно ускорен цикл автофарма кемпов: сразу после вылета тычки по первому кемпу скрипт отменяет бэксвинг моментальной командой на второй кемп или точку фарма, выбирает ближайший к герою оптимальный порядок агра (в том числе если кемп уже в рендже атаки), не тормозит на лишних паузах в тумане, начинает разворот параллельно с Инвоком Стенки, заранее переключает сферы на Exort при подходе к точке и быстрее кидает Meteor Hammer / Starforge по фактическому углу Стенки
- Боевая Стенка (Ice Wall) вдоль пути убегания под Ветра и Еул (wall_air_plan): пока враг подброшен (от 0.35с) и время подхода позволяет, Инвокер заблаговременно смещается сбоку на 200 юнитов и ставит обычную Ice Wall вдоль его траектории бегства вместо поперечной стенки (ближний бой и точечный фикс в упоре сохранены полностью)

### English
- Accurate Ice Wall auto-farm placement without forward stepping: turns strictly in place without drifting off the spot, dynamically sweeps +-30 degrees around the preset angle against live creep positions of both camps (H.farm_wall_best_dir), and tightens turn precision to ~6 deg with anti-spam turn cooldown
- Much faster Ice Wall auto-farm cycle: cancels attack backswing immediately after projectile launch into the next camp attack or stand move, picks shortest-path camp aggro order using Invoker's position, removes redundant fog hold stalls when camp corners are still hidden, turns in parallel while invoking Ice Wall, switches to Exort early during final approach, and speeds up Meteor Hammer / Starforge synced to actual wall angle
- Combat Ice Wall runway alignment during Tornado / Eul's lift (wall_air_plan): when an enemy is airborne (>= 0.35s) and safely reachable without entering enemy danger zones, Invoker sidesteps 200u off the target's escape axis and faces it so non-Scepter Ice Wall lies along the escape path instead of horizontally across it (all point-blank melee fixes preserved)
