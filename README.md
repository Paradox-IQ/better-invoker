# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.16** (`1181650` bytes, SHA-256 `B0BA3000DDF5`)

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

## What's New in v3.2.16 / Что нового в v3.2.16

### Русский
- EMP и Sun Strike больше не улетают в молоко и под ноги Инвокеру: ограничен максимальный вынос точки EMP от цели (до 360 при ровном беге и 0 по стоящей/контролируемой цели вместо 1000+ за 2.95с), добавлен учет бумеранга Phoenix Icarus Dive и фильтр ровной траектории для Sun Strike, чтобы скиллы не улетали на крипов и в пустоту
- Исправлена работа Ice Wall в Динамик комбо: увеличена рабочая дистанция Стенки (до 460-580 вместо 350-450), Стенка в контроле ставится до Deafening Blast, убрана блокировка уже заинвоченной Стенки и ускорен разворот в align_ice_wall
- Убрана огромная задержка при переключении и переходе в Динамик комбо: защита слота F больше не тратит Invoke впустую на перекладку при долгом КД Invoke (> 1.2с), слот 1-12 быстрее передает эстафету Динамику при КД Invoke, а переключение в бою не стирает таймеры активных скиллов и не фризит кадр записью конфига
- Защита Ethereal Blade и союзного Decrepify от Ветров: Tornado (в комбо и авто-диспеле) больше не сдиспеливает наш или союзный Ethereal Blade / Decrepify с врага и не поднимает цель в неуязвимость под усиление магического урона

### English
- Fixed EMP & Sun Strike flying off-target or onto Invoker/creeps: capped EMP lead offset (max 360u when running, 0u when standing/controlled instead of uncapped 2.95s / 1000u projection), added Phoenix Icarus Dive boomerang handling, and enforced steady-course + 520u cap on combo Sun Strike
- Fixed Ice Wall being ignored or delayed in Dynamic Combo: raised non-Scepter wall reach (460-580u instead of 350-450u), prioritized Ice Wall before Deafening Blast under control, unblocked invoked Ice Wall, and sped up align_ice_wall turn acceptance
- Removed huge delay when switching/transitioning into Dynamic Combo: slot2_swap no longer burns Invoke on an F->D swap when Invoke CD > 1.2s, Slot 1-12 hands off sooner during Invoke CD, and mid-combo slot switches keep active spell timers without blocking the frame on config save
- Protected allied Ethereal Blade & Decrepify from Tornado: combo and auto-dispel Tornado no longer dispels your or an ally's Ethereal Blade / Decrepify off the target
