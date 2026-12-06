# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.12** (`1007746` bytes, SHA-256 `8AB9BE44320A`)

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

## What's New in v3.1.12 / Что нового в v3.1.12

### Русский
- Исправлен пропуск Авто Sun Strike после перевода камеры и самоинвока: убрана ошибочная отмена каста по целям в циклоне, астрале, Disruption, Аегисе, TP в тумане войны и под BKB (чистый урон пробивает невосприимчивость к эффектам), убран сброс выстрела при занятом серверном тике авто-ордеров и улучшено ожидание синхронизации серверной камеры перед кастом
- Исправлена ошибка записи при автообновлении (в том числе на Windows с кириллицей в имени пользователя и при блокировке .tmp/.backup/переименования): добавлен автоматический переход на относительный путь scripts/ и резервная прямая запись файла с побайтовой проверкой и откатом

### English
- Fixed Auto Sun Strike cancelling after camera movement or self-invoke: removed false target invalidation on cyclones, Astral/Disruption, Aegis, fog TPs, and Debuff/Magic Immunity (Sun Strike Pure damage pierces BKB), stopped same-tick auto-order throttling from aborting a pending camera shot, and improved server camera bounds waiting before firing
- Fixed Auto-Update write error (including Cyrillic Windows usernames and restricted .tmp/.backup/rename environments): added automatic relative scripts/ path fallback, best-effort backups, and direct write fallback with byte-for-byte verification and rollback
