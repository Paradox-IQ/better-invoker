# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.25** (`1283246` bytes, SHA-256 `C0F898466B2B`)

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

## What's New in v3.2.25 / Что нового в v3.2.25

### Русский
- Исправлен выбор центра падения Meteor Hammer / Starforge на двойных спотах: при двух живых кемпах Хаммер больше не уводится в один из кемпов, а бьет строго по середине Ice Wall с упреждением сближения обоих кемпов (для одного оставшегося кемпа сохранено точное наведение по всей дистанции без бросков в пустоту)
- Убран лишний отход с точки ВСТАТЬ после каста Ice Wall перед Хаммером: при активном Meteor Hammer / Starforge герой больше не сбегает в стенку или в сторону до ченнелинга и кастует предмет строго из безопасной позиции спота
- Исправлено центрирование и стеночный агр двойных спотов (включая низ Radiant Safelane): стенка ложится точнее между двумя кемпами без захода в верхний кемп, когда он достается краем Ice Wall
- Убрано ложное забегание и резкий разворот в тумане: пустой кемп больше не засчитывается издалека сквозь деревья с еще закрытым центром, а застрявший подход к обзорной точке быстрее сменяется прямым выходом на кемп

### English
- Fixed Meteor Hammer / Starforge targeting on double camps: when both camps are alive, Hammer stays anchored in the middle of Ice Wall to hit both converging camps instead of drifting onto a single camp (single-camp full-range aiming preserved)
- Stopped stepping off the STAND point after casting Ice Wall when Hammer is ready: skips ranged pull sidestep before Meteor Hammer / Starforge so Invoker channels safely from the stand circle
- Improved double-camp Ice Wall centering and wall-aggro coverage (including Radiant Safelane): shifts the wall evenly across both camps so the second camp is aggroed cleanly without running into its trees
- Fixed running in and out on fogged camps: stops marking a camp empty from behind trees while its center is still fogged, and clears stalled vantage approaches faster
