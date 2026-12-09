# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.6** (`1126768` bytes, SHA-256 `6669127F62AE`)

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

## What's New in v3.2.6 / Что нового в v3.2.6

### Русский
- Умный прекаст и защита слотов D/F на 10-14 уровнях: прекаст больше не заменяет готовые скиллы на спеллы в КД, в Динамике соблюдается правильный FIFO-порядок (первый спелл в F, второй в D), а при долгом Invoke (10-14 лвл) комбо сначала тратит готовый спелл в F и не уводит оба слота в КД
- Плавность и Meteor Hammer: удалены дерганые подмены и лишние инвоки из v3.2.5 (в окне ожидания докидываются только уже скрафченные спеллы и не мешают Хаммеру); улучшены края и тайминги каста Meteor Hammer / Starforge в полете Tornado и с дальней границы радиуса
- Точность Ice Wall, отказ от захода в толпу и синхронность Sun Strike: заужены допуски попадания обычной Стенки (без промахов 1х1 на линии), Динамик без Аганима не бежит в гущу файта за Стенкой раньше дальних спеллов, а кольцо на земле и алерты Sun Strike синхронизированы с реальным фактом и готовностью каста

### English
- Smart Precast FIFO & Level 10-14 Slot Protection: preparation no longer overwrites ready D/F spells with on-CD abilities, Dynamic uses optimal FIFO ordering (first cast in F, second in D), and slow-Invoke combos cast ready F spells before invoking
- Snappier Dynamic Flow & Meteor Hammer: removed clunky mid-wait uninvoked swaps from v3.2.5 (wait windows only weave already-invoked D/F spells and never stall Hammer); improved Meteor Hammer / Starforge edge reach and mid-Tornado-flight channeling
- Lane-Accurate Ice Wall & Synced Sun Strike HUD: tightened Ice Wall hit thresholds for reliable 1v1 laning, non-Scepter Dynamic prefers ranged spells over diving into teamfights for Ice Wall, and Sun Strike world timers & lethal badges now strictly match confirmed casts and Auto-SS readiness
