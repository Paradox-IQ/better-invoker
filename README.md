# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.5** (`962646` bytes, SHA-256 `7FDAF3F91DB5`)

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

## What's New in v3.1.5 / Что нового в v3.1.5

### Русский
- Динамик (уровень 13+, Tornado + Meteor): скрипт больше не заинвокивает EMP на длинном КД Invoke (> 2.2с) во время полета/подъема Tornado, не проваливается в наземный фоллбек и не тратит Invoke на EMP перед Deafening Blast после Chaos Meteor
- Очередь Invoke и трекеры комбо: защита от дублирующего инвока и перехвата авто-SS во время комбо/ручного инвока, проверка слота D при отказе по КД (C04), обработка отказа очереди (on_fail), точная оценка числа орбов в авто-прерывании (C03), подтверждение канала Meteor Hammer/Starforge и реальной позиции Tornado
- Блинк, состояние и интерфейс: проверка проходимости/дистанции блинка и защита от прыжка в толпу на низком HP; в режиме 'Умный в комбо' Tornado и слотовые касты в радиусе не вызывают лишний Blink; чистый сброс состояний при смерти/выключении (C15), ревизии хранилища слотов и проверка записи (D02/D05), защита драга и перехвата стрелок (D06/D07)
- Авто Sun Strike, Катаклизм и автообновление: для авто-SS корректный возврат камеры при отмене каста; для Катаклизма повторная проверка живых целей перед Refresher и учет КД Invoke перед ожиданием волны (Катаклизм камеру не двигает); запрет отката обновлений на ветку main

### English
- Dynamic (Level 13+ Tornado + Meteor): stopped invoking uninvoked EMP on long Invoke cooldown (> 2.2s) during Tornado flight/lift, blocked fallthrough into ground combos, and saved Invoke for Deafening Blast after Chaos Meteor
- Invoke queue & cast tracking: coalesces duplicate invokes, prevents auto-SS from hijacking active combo/manual invokes, checks strict D-slot requirement on cooldown (C04), adds on_fail handling, aligns Auto-Interrupt invoke estimate with actual orb presses (C03), and verifies Hammer channel + sent Tornado pos
- Blink, state cleanup & UI: validates Blink destination traversability/range and guards low-HP dives; 'Smart in Combo' Blink mode skips unnecessary Blink for in-range Tornado/slot spells; cleans queued/cast states on death/disable (C15), orders slot storage by revision with write checks (D02/D05), and guards builder drag/key capture (D06/D07)
- Auto Sun Strike, Cataclysm & auto-updater: cleans up and restores Auto-SS camera on aborted casts; re-verifies live targets before Refresher Cataclysm and gates future wave wait by Invoke readiness (Cataclysm never moves camera); removes main branch fallback from updates
