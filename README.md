# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.4.3** (`1441725` bytes, SHA-256 `4F8E04FC6C17`)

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
4. Если включён встроенный **`General -> Kill Stealer`** в Umbrella, отключите в нём скиллы Инвокера (минимум `Sun Strike`) и «подсчёт стила с руки» — иначе он отменяет тычки в комбо и мешает Авто-SS.
5. Дальше перекачивать ничего не нужно: встроенное автообновление само предложит скачать свежую версию прямо в меню.

## Quick Install (EN)
1. Click [`invoker_pro.lua`](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua) to download the latest release directly.
2. Place the file inside your Umbrella `scripts` folder.
3. Reload scripts, open **`Heroes -> Hero List -> Invoker Pro`**, and disable the default Invoker script.
4. If Umbrella's built-in **`General -> Kill Stealer`** is enabled, disable Invoker spells (at least `Sun Strike`) and right-click killsteal calculation inside it — otherwise KS can cancel combo attacks and conflict with Auto Sun Strike.
5. No manual re-downloads needed afterward — the built-in auto-updater notifies and updates inside Dota 2.

---

## What's New in v3.4.3 / Что нового в v3.4.3

### Русский
- Живое растягивание окон HUD: панели перезарядок, комбо, биндов и конструктор теперь можно уменьшать и увеличивать прямо в игре за правый нижний угол (с отменой по ПКМ или Escape), добавлен лимит высоты панели биндов с переходом в +N и полная изоляция кликов между окнами
- Плавный темп (Humanizer) и Auto Orbs: добавлен режим естественных пауз (Выкл, Мягкий, Естественный) для сфер, Invoke, некритичных кастов и фоновых реакций без задержки сейвов и таймингов Tornado/Eul, добавлен гистерезис Quas по здоровью, сброс бега и серии Exort при отмене атаки
- Исправления Auto Sun Strike и Cataclysm: заработал расчет приземления для Boots of Travel 2, исправлен режим Близко к леталу в Cataclysm, отложенный Refresher теперь проверяет порог маны и самоинвок, Eul больше не считается Tornado, а отсутствие события урона не включает ложную паузу промахов
- Боевые исправления динамики и ввода: учет щита маны Медузы при проверке добивания с руки, исключение магического барьера для чистого урона Sun Strike, защита очереди комбо при случайном нажатии Precast, очистка прогнозов и таймеров при отмене Cast Guard и смене матча, сохранение ручного контроля над Форжами в бою
- Надежность пресетов и автообновления: автонумерация пустых имен больше не перезаписывает соседний профиль, импорт без применения слотов сохраняет слоты внутри пресета, ужесточена проверка сохранения файлов и исключена путаница путей канонической копии

### English
- Live drag-to-resize HUD windows: the cooldown bar, combo bar, keybinds panel, and builder can now be resized directly in game by dragging the bottom-right corner (cancel with RMB or Escape), added a keybinds panel height cap with +N overflow, and blocked click-through between overlapping panels
- Smooth Humanizer and Auto Orbs: added a natural pacing mode (Off, Soft, Natural) for orbs, Invoke, non-critical casts, and background reactions without delaying saves or Tornado/Eul drops, added Quas HP hysteresis, and reset walk/Exort burst timers on attack cancel
- Auto Sun Strike and Cataclysm fixes: fixed Boots of Travel 2 landing window calculation, fixed Cataclysm Near-Lethal threshold enforcement, delayed Refresher now checks mana reserve percentage and self-invoke rules, Eul is no longer counted as Tornado, and missing hurt callbacks no longer trigger false miss pauses
- Dynamic combat and input fixes: accounted for Medusa Mana Shield in right-click lethal checks, excluded magic barriers from pure Sun Strike checks, protected combo queues from accidental Precast presses, cleared cancelled Cast Guard predictions and match-end timers, and kept manual control over Forged Spirits during combat
- Preset and updater hardening: empty-name auto-numbering picks the lowest free slot without overwriting neighbors, importing without applying slots still preserves slots in the saved preset, tightened flush/close file write checks, and hardened canonical duplicate path filtering
