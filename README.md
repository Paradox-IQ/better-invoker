# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.1** (`932610` bytes, SHA-256 `D3685D10221F`)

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

## What's New in v3.1.1 / Что нового в v3.1.1

### Русский
- Динамик и пинг (60мс+): исправлена синхронизация свапа слотов D/F, защита готовых спеллов в D, уважение ручных кастов во время комбо и стабильный набор сфер без случайного прожатия Ghost Walk посреди боя
- Tornado + EMP + Sun Strike: убран конфликт автокаста наземного SS вместо подъёма в Tornado, и скрипт теперь корректно успевает вставлять EMP перед Sun Strike при достаточном времени полёта/подъёма
- Защита от прыжка в упор (PA / Riki / Marci): учитывается наличие цели для блинка при проверке эскейпа; при нападении вплотную в приоритете Tornado/Blast вместо Ice Wall, а анти-инициация в первую очередь жмёт уже готовые спеллы
- Meteor Hammer в комбо: убран пропуск в Динамике, предмет кастуется строго по приоритету в Tornado, контроль и Cold Snap (включая ранние уровни Quas)
- Плавность комбо и визуал: убрано двойное упреждение Sun Strike по пингу, мгновенный Cold Snap после Tornado без лишней паузы, отложена авто-Shiva до приземления, добавлен значок '2x' и двойной луч для Cataclysm в стиле Immortal, а также расширена кнопка умных предметов в конструкторе

### English
- Dynamic Invoke & 60ms+ Ping Sync: fixed slot-swap loops, protected already-ready spells in slot D, yields to manual casts during combo, and invokes exact orb recipes to eliminate accidental mid-fight Ghost Walk invokes
- Tornado + EMP + Sun Strike Flow: prevented raw ground Sun Strike from overriding a Tornado opener and reliably weaves EMP before Sun Strike when lift timing allows
- Isolated Melee Blink Defense (PA / Riki / Marci): checks for valid blink targets before treating unit-target blinks as escapes, prioritizes Tornado/Blast over close-range Ice Wall, and fires ready invoked spells first in Anti-Initiation
- Meteor Hammer Priority: removed the accidental skip filter in Dynamic so Meteor Hammer follows item priority and channels cleanly into Tornado, hard control, or Cold Snap
- Combo Polish & Visuals: removed ping double-lead on Sun Strike, instant Cold Snap on Tornado landing, deferred auto-Shiva past Tornado lift, added dual-beam '2x' Immortal badge for Cataclysm, and widened Smart Items button in Builder
