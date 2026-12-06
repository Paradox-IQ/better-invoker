# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.1.10** (`1000384` bytes, SHA-256 `8A6E83E0A362`)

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

## What's New in v3.1.10 / Что нового в v3.1.10

### Русский
- Защита от дубликатов скрипта при загрузке: если в папке scripts лежат несколько копий invoker_pro*.lua (например после ручной загрузки с GitHub или синхронизации нового лаунчера Umbrella), запускается только одна самая свежая версия без дублирования меню и потери FPS
- Автоматическая очистка копий и умный апдейтер: скрипт безопасно сводит дубликаты в единый invoker_pro.lua после проверки целостности файла (другие скрипты не затрагиваются), а автообновление корректно обновляет переименованные копии и чистит старые дубликаты перед перезагрузкой
- Статус автообновления и сохранение состояния: в режиме Выкл больше не показывается ложная подпись (последняя) без проверки GitHub, а флаги окна Что нового и пропуска версии переведены на надежное хранилище db

### English
- Duplicate script load guard: when multiple invoker_pro*.lua copies exist in scripts/ (e.g. from manual browser downloads or Umbrella launcher sync), only the single newest version runs with zero menu duplication or FPS loss
- Safe duplicate consolidation & smarter auto-updater: automatically consolidates verified Better Invoker copies into invoker_pro.lua after byte-for-byte validation (never touching unrelated scripts), and auto-update now handles renamed/numbered files and cleans old copies before reload
- Accurate updater status & persistence: stops displaying a misleading (latest) label when Auto Update is Off or unchecked, and migrates updater state (post-update card and skipped version) to Umbrella's persistent db store
