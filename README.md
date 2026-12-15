# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.3.2** (`1381079` bytes, SHA-256 `FDBF8C75A15C`)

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

## What's New in v3.3.2 / Что нового в v3.3.2

### Русский
- Расширено избегание опасных зон и добавлен активный выход из них в стиле передвижения К цели: помимо Chronosphere, Black Hole и Mars Arena скрипт теперь учитывает Static Storm и Kinetic Field Дизраптора, Smoke Screen Рики, Pit of Malice и Firestorm Андерлорда, Blood Rite Бладсикера, Mystic Flare Скаймага, Nethertoxin Вайпера, Acid Spray Алхимика, Midnight Pulse Энигмы, Time Zone Войда и The Calling Муэрты; герой сам выбегает из опасной зоны (если не заперт в уже закрытой арене или Kinetic Field) и успевает выйти из Kinetic Field до его срабатывания
- Исправлено застревание в деревьях и остановки во время комбо: при подходе к цели скрипт больше не обрезает маршрут на передней грани дерева и не замирает на месте, а дает нативному поиску пути Dota 2 плавно обходить деревья; слайдер Сохранять дистанцию теперь корректно соблюдается при преследовании и орб-волке
- Исправлены касты комбо в Juggernaut Blade Fury, Lifestealer Rage и BKB: защита от иммунитета к эффектам теперь работает и в пользовательских слотах, и на спеллах по области (Tornado, Meteor, Blast, EMP, Ice Wall, Meteor Hammer и др.), рассчитывает точное время прилета каждого спелла (включая Meteor) и распознает любые источники иммунитета к эффектам (Sun Strike, Cataclysm, Abyssal и Nullifier по-прежнему работают сквозь BKB)
- Устранен фриз на 2-3 секунды при загрузке реального матча (вызывавший автоматическую перезагрузку Umbrella по F7 на части ПК): построение точек двойного фарма стенкой переведено на покадровый асинхронный расчет с кэшированием деревьев и земли
- Исправлена скрытая ошибка проверки эскейпов для Meteor Hammer после Tornado (восстановлена защита от траты молотка в готовый Force Staff, Eul, BKB или эскейп-скилл при коротком подъеме)

### English
- Expanded dangerous AoE avoidance and added active step-out escape in Follow Target movement style: beyond Chronosphere, Black Hole, and Mars Arena, the script now handles Disruptor Static Storm and Kinetic Field, Riki Smoke Screen, Underlord Pit of Malice and Firestorm, Bloodseeker Blood Rite, Skywrath Mystic Flare, Viper Nethertoxin, Alchemist Acid Spray, Enigma Midnight Pulse, Void Time Zone, and Muerta The Calling; Invoker actively walks out of escapable zones (and out of forming Kinetic Field before it closes) without running into closed trap walls
- Fixed getting stuck on trees and standing still during combo chase: movement no longer clamps move orders to the front edge of trees or freezes with HoldPosition, allowing Dota 2 native pathfinding to route cleanly around trees; Keep Distance slider is now accurately honored during chase and hit-and-run
- Fixed combo casting spells into Juggernaut Blade Fury, Lifestealer Rage, and BKB: debuff-immunity checks now apply to custom combo slots and ground/AoE spells (Tornado, Meteor, Blast, EMP, Ice Wall, Meteor Hammer, etc.), use exact impact times (fixing Meteor travel delay), and detect all debuff-immunity sources (while Sun Strike, Cataclysm, Abyssal, and Nullifier continue piercing BKB)
- Eliminated the 2-3 second freeze on real match load (which could trigger Umbrella F7 auto-reload on slower CPUs): Ice Wall double-camp spot calculation is now frame-sliced with per-pair tree and terrain caching
- Fixed a bug in Meteor Hammer dodge timing checks after Tornado (restoring protection against wasting Hammer into ready Force Staff, Eul, BKB, or escape abilities on short lifts)
