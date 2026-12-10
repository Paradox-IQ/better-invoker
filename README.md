# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.17** (`1214969` bytes, SHA-256 `E3E483FF8E1E`)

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

## What's New in v3.2.17 / Что нового в v3.2.17

### Русский
- Авто Sun Strike по быстрым героям и владельцам Eul / BKB: снят жесткий потолок упреждения 520, который ломал выстрелы в героев со скоростью 380-550+, исправлено запаздывание скорости и догорающие баффы вроде Phase Boots / Sprint / Haste, а владельцы Eul's / Wind Waker / BKB больше не блокируются от Авто SS (не стреляет на бегу только по героям с готовым блинком)
- Тайминг Eul's / Wind Waker и Tornado + Sun Strike / Meteor: при касте Eul's сразу фиксируется окно подброса (комбо больше не сбрасывает СС и Метеор на 0-й секунде до появления баффа циклона), а под летящее Tornado убран преждевременный выстрел СС перед промахом
- Ice Wall, Хекс + Шардовый EMP и Метеор Хаммер в Динамике: убрано отключение Стенки по милишникам и поднята ее приоритетность по мили/танкам, починена горизонтальная постановка Стенки после Tornado/Blast, в Динамике Хекс теперь открывает комбо и бьет связкой Shard EMP + СС/Метеор + Стенка + Cold Snap + Blast, а Метеор Хаммер больше не кастуется в один Cold Snap и не опаздывает на 1.25с
- Быстрые бинды спеллов не тратят Invoke впустую, если спелл уже лежит в слоте F, а в Панелях добавлена настраиваемая визуальная панель биндов (Invoker Pro + Umbrella) с живой подсветкой активных нажатий

### English
- Auto Sun Strike vs fast heroes & Eul/BKB owners: removed the 520u lead cap that caused misses at 380-550+ MS, fixed EMA velocity lag and expiring speed buffs (Phase Boots, Sprint, Haste), and stopped blocking Auto-SS on Eul's / Wind Waker / BKB owners (only instant blink-ability heroes are skipped while moving)
- Eul's / Wind Waker & Tornado + SS / Meteor timing: added optimistic Eul flight tracking so follow-up SS / Meteor / Hammer never fire prematurely on frame 0 before cyclone applies, and blocked premature SS pre-fire after Tornado passes or whiffs
- Dynamic Combo Ice Wall, Hex + Shard EMP & Meteor Hammer: removed melee self-block and raised Ice Wall priority vs melee/tanky targets, fixed horizontal wall orientation under Tornado/Blast, Dynamic Hex opens immediately into Shard EMP + burst instead of deferring to Tornado, and Meteor Hammer no longer channels on Cold Snap alone or lands 1.25s late
- Quick-cast spell binds no longer waste Invoke CD when the spell is already in slot F, plus a new toggleable HUD Keybinds Panel (Panels tab) showing both Invoker Pro and Umbrella binds with live active highlights
