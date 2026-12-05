# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.4** (`951795` bytes, SHA-256 `11805C76283A`)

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

## What's New in v3.1.4 / Что нового в v3.1.4

### Русский
- Сбитие Линки: убраны предметы, которые не сбивают Linken's Sphere в Dota 2 (Urn of Shadows, Spirit Vessel, Essence Distiller, Psychic Headband, Crippling Crossbow, Brick)
- Стабильность между матчами и точность трекеров: добавлен сброс manual_cast_yield_until при новом матче, исправлено засчитывание попаданий Sun Strike в OnEntityHurt (проверка способности и окна удара), сохранение цели в pending_cast, возврат статуса cast_ss_or_cata, обновление фильтров SS после импорта и быстрый каст Ice Wall с Аганимом
- Автообновление: улучшена безопасная запись файла с проверкой бэкапа и содержимого, защита от наложения сетевых запросов и строгое сравнение версий
- Динамик (Tornado + Sun Strike): заинвоканное Tornado после Cold Snap больше не пропускается при включённом касте созданных спеллов; исправлено упреждение Sun Strike под Deafening Blast с Shard EMP и Scepter Ice Wall
- Позиционка, сферы и переходы: Инвокер больше не подбегает вплотную в центр Tornado (в том числе при выключенном Hit & Run) и не заходит на 200u при постановке Ice Wall; в Авто-переключение сфер добавлен ползунок 'Задержка после ордера пользователя' с надёжным распознаванием ручных Q/W/E/Invoke и предметов; улучшен переход со слотов комбо в Динамик при длинном КД Invoke
- Автофарм двойных кемпов Ice Wall: герой больше не заходит в упор (160u) к нижним и закрытым деревьями кемпам при аггре; Meteor Hammer/Starforge дожидается схода обоих сагренных кемпов и точнее подбирает точку удара; убрана зацикленная перебежка turn_wall при подталкивании крипами, добавлено подтверждение старта канала Hammer (M09), учёт step_wall_wait_mh (M11) и перенос пересчёта точек из OnDraw в OnUpdate (M10)

### English
- Break Linken's Sphere: removed items that do not trigger Linken's Sphere in Dota 2 (Urn of Shadows, Spirit Vessel, Essence Distiller, Psychic Headband, Crippling Crossbow, Brick)
- Match reset & tracker fixes: reset manual_cast_yield_until between matches, fixed Sun Strike hit detection in OnEntityHurt (ability check + impact window), preserved cast target in pending_cast, accurate cast_ss_or_cata return value, SS filter refresh after import, and Scepter quick Ice Wall targeting
- Auto-updater: safer file write with verified backup and content checks, request generation guard against overlapping callbacks, and strict tuple version comparison
- Dynamic (Tornado + Sun Strike): crafted Tornado after Cold Snap is no longer skipped when casting ready/crafted spells; fixed Sun Strike prediction under Deafening Blast with Shard EMP and Quas Scepter Ice Wall
- Positioning, Orbs & Transitions: Invoker no longer walks into Tornado center (including with Hit & Run off) or steps to 200u during Ice Wall alignment; added 'Delay After User Order' slider inside Auto Orbs with reliable manual Q/W/E/Invoke/item detection; smoother fixed-slot to Dynamic handoff when Invoke is on long cooldown
- Double-Camp Ice Wall Auto-Farm: stopped walking point-blank (160u) into foggy or tree-occluded camps when aggroing; Meteor Hammer/Starforge waits for both pulled camps to converge with improved two-camp aim; fixed turn_wall creep-push bounce loop, added Hammer channel start confirmation (M09), honored step_wall_wait_mh (M11), and moved spot rebuild out of OnDraw into OnUpdate (M10)
