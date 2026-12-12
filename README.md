# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.31** (`1307012` bytes, SHA-256 `45A7E526709B`)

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

## What's New in v3.2.31 / Что нового в v3.2.31

### Русский
- Исправлена кривая постановка и промахи Ice Wall в стиле передвижения К курсору (а также кружение на месте): ужесточена проверка центрирования стены (pf 155-245 и pr <= 240 вместо 92-275 и 500) и убран преждевременный каст в сторону курсора до реального разворота героя; добавлена поддержка ровной горизонтальной/перпендикулярной стенки на ближней дистанции (до 245 юнитов)
- Исправлено слишком раннее падение Meteor Hammer / Starforge в еще летящего в Tornado врага: в H.record_tornado_flight учтены время поворота, cast point, задержка сети, живая дистанция до цели и скорость убегания; предкаст mh_pre в полете Tornado теперь срабатывает только при коротком подъеме (Quas 1-6) с защитным запасом -0.08с, а на Quas 7-8 берется точный серверный таймер подъема
- Исправлено зависание героя на месте при касте спеллов на границе дальности (когда точка предикта чуть дальше cast_range, а stop_ref брался от большего eff_reach): теперь герой гарантированно дошагивает в реальный cast_range и сразу кастует
- Добавлена защита от мгновенного сбития собственного Ghost Walk в комбо (после Авто-инвиза в конце комбо или ручного Ghost Walk скрипт 1.35с и до отпускания клавиши не бьет и не кастует, при этом повторное нажатие комбо из инвиза по-прежнему позволяет инициировать); Blood Grenade больше не перебивает оупенер и полет Tornado

### English
- Fixed crooked/missed Ice Wall with Move to Cursor and in-place spinning: tightened centered fast-cast check (pf 155-245, pr <= 240 instead of 92-275 and 500) and prevented casting in the cursor walk direction before actually turning to the wall angle; restored clean perpendicular/horizontal Ice Wall at close range (up to 245u)
- Fixed Meteor Hammer / Starforge impacting too early before Tornado lands: H.record_tornado_flight now accounts for turn time, cast point, network latency, live target distance, and flee velocity; Tornado-flight mh_pre now triggers only for short lifts (Quas 1-6) with a -0.08s safety bias while Quas 7-8 uses exact server cyclone_end
- Fixed hero stalling in place at max cast range when predicted aim_pos exceeded cast_range while stop_ref used larger eff_reach: hero now always walks cleanly into cast_range and fires immediately
- Fixed combo immediately breaking freshly cast Ghost Walk (guards combo_ghost_fired and recent 1.35s ghost_cast_at while keeping fresh Combo presses out of invis working); Blood Grenade no longer interrupts Tornado opener or flight
