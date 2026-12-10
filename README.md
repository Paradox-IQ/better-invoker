# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.12** (`1154946` bytes, SHA-256 `8156F8564B8B`)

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

## What's New in v3.2.12 / Что нового в v3.2.12

### Русский
- Умный тайминг Orchid и Bloodthorn с Tornado: безмолвие до ветров теперь дается только в героев с готовым скиллом-эскейпом, диспелом или неуязвимостью (Storm Spirit, AM, QoP, Puck, Ember, Slark, Jugg, LS и т.п.); в остальных героев (включая Bex & Bogg, даже с Блинком/Еулом/БКБ) сначала летят ветра, а Orchid/Bloodthorn накладывается уже на приземление без потери длительности в воздухе
- Защита от случайного инвока Ghost Walk в Динамик комбо: добавлено чередование сфер в 2+1 рецептах (W-Q-W вместо W-W-Q), безопасный интервал между одинаковыми сферами и обязательная проверка активных сфер перед нажатием Invoke с авто-повтором при потере сферы, а также запрет срабатывания Ghost Walk в конце комбо пока Динамик ждет откат Invoke или тик Метеора/Бласта

### English
- Smart Orchid & Bloodthorn timing with Tornado: pre-Tornado silence is now only cast against heroes with a ready active ability escape, dispel, or spell immunity (Storm Spirit, AM, QoP, Puck, Ember, Slark, Jugg, LS, etc.); against other heroes (including Bex & Bogg, even with Blink/Eul/BKB items), Tornado opens first and Orchid/Bloodthorn lands right after drop so full silence and Soul Burn amp are not wasted mid-air
- Prevented accidental Ghost Walk invokes in Dynamic Combo: interleaved 2+1 orb recipes (e.g. W-Q-W instead of W-W-Q), enforced 1-tick spacing for identical consecutive orbs, added mandatory active-orb verification with retry before pressing Invoke, and blocked mid-Dynamic combo-end Ghost Walk while Invoke CD or active Meteor/Blast is still running
