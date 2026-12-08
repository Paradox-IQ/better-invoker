# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.18** (`1028556` bytes, SHA-256 `1D62892886F9`)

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

## What's New in v3.1.18 / Что нового в v3.1.18

### Русский
- Защита комбо от каскадных промахов после промаха или пропуска Tornado: в Динамическом комбо и слотах с таймингом ветров скрипт больше не сливает вслепую Chaos Meteor, Sun Strike, Cataclysm и EMP в бегущую или ушедшую в туман цель без контроля сразу после промаха/пропуска ветров, а сначала добирает контроль (Cold Snap, Ice Wall, предметы) или переключается с ушедшей в туман цели на видимого врага
- Точнее предикт Tornado и защита от срыва траектории: скорость врага сразу обнуляется при остановке/атаке/касте вместо фантомной инерции, ограничен максимальный вынос перехвата (включая Charge of Darkness и резкие развороты), а смещение Multi-Target AoE для Tornado уменьшено с 48% до 30% радиуса, чтобы не стаскивать ветра с основной цели
- Каст Meteor Hammer и Starforge по краю радиуса взрыва (400 + бонус AoE): если цель в ветрах или контроле стоит дальше дальности каста (600), но достает краем круга до ~910 юнитов, предмет ставится мгновенно на максимальной дистанции каста без лишней пробежки в упор

### English
- Anti-whiff guard after Tornado miss or Smart-Tornado skip: Dynamic combo and timed custom slots no longer blindly dump Chaos Meteor, Sun Strike, Cataclysm, or EMP onto an uncontrolled moving/fogged target right after Tornado misses or gets skipped; instead they re-establish control (Cold Snap, Ice Wall, items) or unlock off a missed fogged target onto visible enemies
- Cleaner Tornado prediction & AoE aim: enemy velocity zeroes immediately on stop/attack/channel instead of carrying stale inertia, intercept lead distance is capped (including against high-speed charges and sudden stops), and Tornado Multi-Target AoE shift is tightened from 48% to 30% so it never pulls Tornado off the primary target
- Meteor Hammer & Starforge edge-casting: uses the 400 impact radius (+ AoE bonuses) to cast immediately at max cast range toward a lifted/controlled target up to ~910 range instead of walking into 600 range first
