# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.26** (`1284957` bytes, SHA-256 `D28CDE76012D`)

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

## What's New in v3.2.26 / Что нового в v3.2.26

### Русский
- Исправлен случайный разворот Ice Wall под 15-45 градусов при автофарме: полностью убрано докручивание угла мимо синей рамки и промежуточный HoldPosition прямо перед кастом (который позволял автоатаке довернуть героя в ближнего крипа), а проверка угла теперь обязательна при любой попытке каста (dot >= 0.9985)
- Исправлен сдвиг Meteor Hammer / Starforge в один кемп при двух живых кемпах или тумане на втором кемпе: опора перенесена строго на середину Ice Wall (+165 от точки), допустимая подправка сжата до 75 юнитов без потери крипов с любой стороны, а при еще закрытом туманом втором кемпе Хаммер больше не уходит на первый видимый кемп
- Доработан стеночный агр двойных кемпов (включая низ Radiant Safelane и Dire Safelane): расширены реальные допуски накрытия Стенкой (<= 590/104 и <= 595/104 по живым крипам) для пропуска лишнего захода во второй кемп внутри синей разметки
- Убраны лишние обходы вокруг клиффа при подходе к затуманенному кемпу (farm_best_aggro_point): теперь сравниваются все кольца дистанций (320-555) и выбирается ближайшая прямая точка обзора вместо оббегания с обратной стороны горки

### English
- Fixed random 15-45 deg crooked Ice Wall placement in auto-farm: locks direction strictly to the preset blue frame without +-8 deg drift, removes the idle HoldPosition tick right before casting (preventing auto-attack from snapping hero facing toward a melee creep), and enforces angle check on every cast retry (dot >= 0.9985)
- Fixed Meteor Hammer / Starforge drifting onto a single camp when both camps exist or one is in fog: shifts default anchor onto Ice Wall centerline (+165u), clamps dual-camp adjustments to 75u without dropping either camp, and keeps aim dead-center whenever the second camp is fogged and not confirmed empty
- Fixed wall-aggro skip on Radiant and Dire Safelane double camps: tuned wall hit bounds (<= 590/104 and live creep <= 595/104) to skip unnecessary walking into camps already inside the blue Ice Wall frame
- Fixed cliff detours in farm_best_aggro_point: evaluates all range rings (320-555u) globally instead of early-returning an outer ring point on the far side of highground
