# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.19** (`1220363` bytes, SHA-256 `8F98C6ED7BB3`)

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

## What's New in v3.2.19 / Что нового в v3.2.19

### Русский
- Панель биндов теперь точно различает режимы Hold и Toggle: удержание (Комбо, Агр, Блокер, Ластхит в Hold, слоты, скиллы и др.) подсвечивается только пока клавиша зажата и не залипает как ВКЛ, переключатели (Билдер, Авто-фарм в Toggle, панели Доджера и Киллстилера, Ластхит v2 в Toggle) показывают реальный статус ВКЛ, а выключенные модули Umbrella скрываются
- Улучшена точность Auto-SS при резком разгоне по прямой (Slardar Sprint, Haste, Phase Boots, Drum active, Silver Edge), а окно подброса Eul's/Wind Waker (eul_flight) теперь ставится строго в радиусе каста с коротким таймаутом 0.35с, чтобы не залипать при подходе издалека или срабатывании Linken's

### English
- Keybinds HUD now accurately distinguishes Hold vs Toggle binds: hold keys (Combo, Aggro, Blocker, Last Hit in Hold mode, slots, spell binds, etc.) highlight strictly while held instead of sticking as ON via CMenuBind:IsToggled(), true toggles (Builder, Auto-Farm in Toggle mode, Dodger/KS panels, Last Hit v2 in Toggle mode) reflect real toggle state, and disabled Umbrella modules are hidden
- Improved Auto-SS lead acceptance during straight-line speed bursts (Slardar Sprint, Haste, Phase Boots, active Drums, Silver Edge), and restricted optimistic Eul/Wind Waker flight tracking (eul_flight) to true cast range with a tight 0.35s expiry so long walks or Linken's procs cannot stall follow-up casts
