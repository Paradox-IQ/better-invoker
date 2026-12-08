# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.0** (`1071274` bytes, SHA-256 `7D89837BC222`)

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

## What's New in v3.2.0 / Что нового в v3.2.0

### Русский
- Полный визуальный редизайн скрипта под тему Umbrella (Menu.Style + безопасный Render.Blur без артефактов + шрифты MuseoSansEx и иконки FontAwesomeEx) с 4 режимами оформления на выбор: Минимал (строгий плоский без блюра и свечения), Стекло (адаптация под тему меню), Неон (мягкое свечение и градиентные рамки) и Сферы / RGB (переливы энергии Quas/Wex/Exort)
- Новые плавные панели Spell Bar, Combo Bar и Combo Builder: выезжающая ручка перетаскивания, авто-раскрывающаяся строка слотов при наведении, живые индикаторы активных сфер Q/W/E в шапке, компактный вид Динамики без пустых ячеек, пружинная анимация перетаскивания в 2 ряда и корзина удаления при вытаскивании из очереди
- Таймеры перезарядки прямо на иконках превью в Combo Bar (для спеллов и предметов с прогресс-рамкой) + новые мировые круговые таймеры приземления Tornado/циклона, Sun Strike, Chaos Meteor и EMP + единый стиль темы для тоста слота, портретов Auto-SS, бейджей Вкл/Выкл, индикатора D/F и окна Что нового
- Исправлен предварительный каст (Prepare Spells) во время телепортации: Q/W/E и Invoke не сбивают TP, поэтому скрипт теперь корректно готовит стартовые спеллы во время каста TP (как по клавише, так и в авто-режиме)

### English
- Complete visual engine overhaul adapting natively to Umbrella's active theme (Menu.Style + artifact-safe Render.Blur + MuseoSansEx & FontAwesomeEx) with 4 selectable Visual Styles: Minimal (clean flat, zero blur/glow), Glass (theme-adaptive frosted glass), Neon (accent glow & shimmering gradient borders), and Orb Energy / RGB (animated Quas/Wex/Exort energy borders)
- Redesigned Spell Bar, Combo Bar, and Combo Builder with smooth hover drag handle, auto-revealing slot switcher tray, live Q/W/E orb indicators in Combo Bar header, compact Dynamic view with no empty cells, dynamic Builder height at all scales, spring-animated 2-row drag-and-drop queue, and a drag-to-palette Drop to Remove trash zone
- Added live spell & item cooldown timers with radial border sweeps directly on Combo Bar preview icons, compact world radial countdown rings for Tornado/Cyclone landing, Sun Strike, Chaos Meteor, and EMP, and unified theme styling across Switch Toast, Auto-SS portrait pills, inventory On/Off badges, overhead D/F indicator, and the What's New card
- Fixed Spell Preparation during teleportation: Q/W/E orbs and Invoke do not cancel TP channeling, so both By-Key and Auto spell preparation now run cleanly while teleporting
