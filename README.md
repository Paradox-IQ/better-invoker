# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.6** (`963450` bytes, SHA-256 `745DDC3108A9`)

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

## What's New in v3.1.6 / Что нового в v3.1.6

### Русский
- Авто-сферы (Ghost Walk / инвиз): убрана устаревшая настройка 'Не сбивать Ghost Walk' (еще с патча 7.37b смена сфер и Invoke не снимают невидимость), теперь авто-сферы спокойно переключают Wex/Quas/Exort прямо в Ghost Walk
- Тайминги Sun Strike и TP (M06, M07): задержка взрыва берется напрямую из способности через ss_impact_delay вместо разрозненных констант, а при срабатывании телепорта глушится только совпадающий по герою или ближайшему окну маркер
- Предметы, импорт и автообновление (C16, D03, A06, A07): исправлен учет подменного парного предмета (resolved_id) в радиусе и трекере комбо, строгий разбор пресетов IVP1/IVP2 и валидация булевых значений, перенос upd_tick только в OnUpdateEx и защита матча от принудительной перезагрузки скриптов
- Очистка состояния: удалены неиспользуемые поля таймеров state (last_forge_spread_at, last_orb_switch_at, last_farm_wall_at)

### English
- Auto Orbs (Ghost Walk / Invisibility): removed the obsolete 'Keep Ghost Walk Safe' toggle (since patch 7.37b changing orbs and invoking no longer breaks invisibility), allowing Auto Orbs to switch Wex/Quas/Exort freely during Ghost Walk
- Sun Strike & TP timing (M06, M07): unified Sun Strike impact delay lookup via ss_impact_delay across Auto-SS/Cataclysm/TP branches and tightened paired TP suppression to match hero or tight creation window
- Paired items, presets & updater (C16, D03, A06, A07): preserves resolved paired item IDs in combo range/tracking, enforces full-string IVP1/IVP2 matching and boolean validation on import, runs upd_tick strictly in OnUpdateEx, and avoids interrupting live matches on update reload
- State cleanup: removed write-only dead state fields (last_forge_spread_at, last_orb_switch_at, last_farm_wall_at)
