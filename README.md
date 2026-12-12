# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.32** (`1307030` bytes, SHA-256 `38A112FE24DA`)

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

## What's New in v3.2.32 / Что нового в v3.2.32

### Русский
- Исправлен пропуск Ice Wall в слот-комбо на ранних уровнях (например Cold Snap + Ice Wall + Sun Strike до 6 уровня): увеличен лимит подхода к цели в слот-комбо с 1.65с до 2.65с для низкой скорости бега и добавлена защита can_skip_long_inv от пропуска Ice Wall перед Sun Strike, Cataclysm и Chaos Meteor при кд Invoke <= 2.2с
- Исправлена мертвая зона разворота Ice Wall на дистанции 540-605 юнитов (H.align_ice_wall теперь сразу возвращается к сближению при отходе цели дальше 535 юнитов вместо подвисания на 0.5-0.85с) и убрана микрозадержка 0.22с при касте Стенки в упор на дистанции 94-109 юнитов

### English
- Fixed Ice Wall being skipped in early-game custom slot combos (e.g. Cold Snap + Ice Wall + Sun Strike before level 6): raised custom-slot approach timeout from 1.65s to 2.65s for low move speed and prevented can_skip_long_inv from skipping Ice Wall straight into Sun Strike, Cataclysm, or Chaos Meteor when Invoke cooldown is <= 2.2s
- Fixed Ice Wall turn deadzone at 540-605u (H.align_ice_wall now immediately resumes approaching whenever the target steps beyond 535u instead of stalling 0.5-0.85s) and removed the 0.22s delay when casting point-blank Ice Wall at 94-109u
