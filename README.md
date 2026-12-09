# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.7** (`1131696` bytes, SHA-256 `21BE9D326A8C`)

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

## What's New in v3.2.7 / Что нового в v3.2.7

### Русский
- Анти-оверкилл Auto Sun Strike: скрипт теперь видит догоняющих союзников с готовым Блинком или прыжком (например, Anti-Mage) и повышенной скоростью бега, а также не тратит глобальный СС по целям на очень низком ХП под активной погоней тиммейтов
- Точность Auto Sun Strike по бегущим и стоячим целям: улучшено упреждение при ровном беге (0.98x времени СС), добавлен якорный контроль отклонения траектории и проверка поворота корпуса от кругового уклонения
- Умные фильтры Auto-SS и настройки по умолчанию: ужесточено окно циклона и требования к контролю против целей с Блинком/БКБ; СС по движению блокируется при готовом эскейпе или БКБ; увеличены пороги ожидания для стабильного бега (2.0с), стояния (1.5с) и пауз на ластхит крипов

### English
- Smarter Auto Sun Strike Anti-Overkill: now detects chasing allies with ready Blink/gap-closers (e.g. Anti-Mage) or speed advantage and holds global Sun Strike on very low-HP targets actively being chased down
- Auto Sun Strike Trajectory & Lead Accuracy: improved straight-runner lead scaling (0.98x delay), added anchored cumulative direction drift detection and hero turn/facing checks to reject subtle curved juking
- Stricter Auto-SS Escape & Default Filters: tightened Cyclone drop timing and disable thresholds against Blink/BKB targets; moving Auto-SS now respects ready escapes/BKB; increased default walk (2.0s), idle (1.5s), and attack-pause thresholds
