# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.19** (`1032606` bytes, SHA-256 `576309ECEDAE`)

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

## What's New in v3.1.19 / Что нового в v3.1.19

### Русский
- Исправлены бейджи Вкл/Выкл в инвентаре: индикаторы и их клики теперь показываются только когда выбран сам Invoker, и больше не висят поверх инвентаря врагов, союзников, курьера или саммонов
- Исправлено открытие билдера и переключение слотов на мертвом герое (и на паузе): бинд панели билдера и хоткеи смены слотов теперь работают и во время смерти/паузы
- Исправлен каст Авто-Алакрити и авто-функций из инвиза: скрипт учитывает сам инвиз, окно ухода в Ghost Walk / Shadow Blade / Silver Edge / Glimmer / Shadow Amulet и отменяет отложенный авто-инвок (Алакрити, авто-прекаст, авто-сбив и диспел), чтобы не сбивать невидимость

### English
- Fixed HUD inventory On/Off badges lingering on other units: badges and their click hitboxes now render only while your own Invoker is selected, never over enemy, ally, courier, or summon inventories
- Fixed Combo Builder hotkey and slot-switch hotkeys while dead or paused: UI hotkeys now run before alive/pause checks so you can open the Builder and switch slots while dead or paused
- Fixed Auto-Alacrity and auto-utilities casting out of invisibility: added full invis/fade detection (Ghost Walk, Shadow Blade, Silver Edge, Glimmer Cape, Shadow Amulet, Rune) and abort-on-invis for queued auto-invokes (Auto-Alacrity, Auto-Precast, Auto-Interrupt, Auto-Dispel) so invisibility is never broken
