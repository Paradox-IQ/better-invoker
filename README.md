# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.0** (`897627` bytes, SHA-256 `F74282D35B0C`)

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

## What's New in v3.1.0 / Что нового в v3.1.0

### Русский
- Умная защита 2-го слота (F) и 2-шаговый подъём в Динамике: скрипт больше не перезаписывает готовый Метеор, SS, Cataclysm или EMP при вызове сетапа - либо сразу даёт готовый спелл, либо перекладывает его в D с нулевым КД Invoke и поднимает цель в Tornado
- Визуальный ассистент Sun Strike и летал-уведомления (шестерёнка у визуалов SS): бейдж летала / остатка HP над врагом, круг предикта на земле (Сплошной / Свечение / Пунктир) и кликабельные уведомления о летале с лимитом по минуте матча - работают даже с выключенным Авто-SS для легитной игры
- Защита от лишнего перепризыва Forged Spirit в Динамике: учитывает реальный максимум духов от Q/E (1/2/3) и не тратит Invoke, если все духи уже живы рядом с боем (в пределах 1000)
- Тонкий порядок предметов в Условиях: настройка 'Юзать до Tornado' и опция 'Рут поверх Hex' для накидывания Atos/Gleipnir в хекс
- Раздельная подстройка тайминга для Авто Sun Strike и Авто Cataclysm (-0.35s .. +0.15s) и переключатель классических / Immortal иконок в панелях

### English
- Dynamic Slot-2 (F) Protection & 2-Step Tornado Lift Plan: stops overwriting a ready Meteor, SS, Cataclysm, or EMP when invoking setup - either casts the ready slot first or free-swaps it to D (0s Invoke CD) before lifting into Tornado
- Sun Strike Visual Assistant & Lethal Alerts (gear on SS Visuals): enemy HP-bar lethal/remaining-HP badge, ground prediction ring (Solid / Glow / Dotted), and clickable lethal alerts with local chat option and match-minute cutoff - works even with Auto-SS off for Legit play
- Smart Forged Spirit respawn guard in Dynamic: checks live Q/E spirit cap (1/2/3) and skips wasting Invoke when max spirits are already alive within 1000u of the fight
- Granular Item Ordering in Item Conditions: added 'Use Before Tornado' item list and 'Use Root in Hex' toggle
- Separate Timing Offset sliders for Auto Sun Strike and Auto Cataclysm (-0.35s .. +0.15s), plus a Classic / Immortal spell icon style switch for HUD panels
