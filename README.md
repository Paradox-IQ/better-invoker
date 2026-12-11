# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.28** (`1294796` bytes, SHA-256 `3A7A366B8173`)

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

## What's New in v3.2.28 / Что нового в v3.2.28

### Русский
- Глубокая оптимизация FPS в тимфайтах и при игре с ботами: перебор комбо и активного автофарма привязан к серверному тику (30 Гц вместо 144-240 Гц на каждом кадре с мгновенным откликом при нажатии), добавлен кэш списка героев и активных сфер/слотов D/F на тик, убрано сканирование всех NPC в get_danger_zones при отсутствии Void/Enigma/Mars/Disruptor/Rubick, оптимизирован clamp_traversable (1 запрос деревьев на отрезок вместо 24) и убраны тяжелые A*-обходы из уведомлений летального СС, пропуск лишнего скана иллюзий в update_enemies и лишних Blur/PushClip/Menu.Style вызовов в HUD
- Исправлен Meteor Hammer / Starforge после Tornado и контроля (включая ранний Quas 3-5): восстановлены рабочие допуски air_slack под радиус 400 юнитов (0.95с без эскейпа, 0.62с при мобильности/диспеле, 0.35с при BKB), добавлена поддержка предкаста Хаммера в полете Tornado для слот-комбо и расширено окно mh_pre до 0.55с (на Q5 Хаммер теперь идеально попадает в приземление, а не стоит АФК), возвращены рабочие допуски на наземные станы/руты и +70 юнитов дальности края
- Исправлен приоритет боевой Ice Wall без Аганима в Динамике на средней дистанции (390-580 юнитов): Инвокер больше не бежит 300 юнитов пешком ставить Стенку вместо мгновенного каста Chaos Meteor и Deafening Blast, сохраняя высокий приоритет Стенки вблизи (<= 390) и в окнах после дальних спеллов
- Исправлены перелеты и случайные выстрелы Авто Sun Strike по бегущим целям: убрана принудительная подстановка полного tr.ms поверх реальной скорости движения, усилен фильтр ровного курса и отмена выстрела если цель начала поворачиваться или зигзажить за время Invoke/камеры, сужен боковой обход препятствий и расширен список временных ускорений

### English
- Major FPS optimization in teamfights and bot matches: synced active combo and auto-farm ticking to 30 Hz server ticks (with 0ms keypress trigger instead of running 5-8x per tick at 144-240 FPS), added per-tick hero/orb/D-F slot caches, skipped full NPC scans in get_danger_zones when Void/Enigma/Mars/Disruptor/Rubick are absent, reduced clamp_traversable tree queries from 24 to 1 per segment and removed A* detours from lethal SS toasts, skipped heavy illusion scans in update_enemies, and reduced HUD Menu.Style/Blur/PushClip overhead
- Fixed Meteor Hammer / Starforge after Tornado and disables (especially Quas 3-5): restored practical air_slack thresholds for the 400u impact radius (0.95s normal, 0.62s mobility/dispel, 0.35s BKB), enabled Tornado-flight pre-channeling in slot combos with a 0.55s mh_pre window so Q5 Tornado chains cleanly instead of standing idle, and restored ground stun/root tolerances plus +70u edge reach
- Fixed mid-range Dynamic Ice Wall priority without Scepter (390-580u): Invoker now fires ranged spells (Chaos Meteor, Deafening Blast) immediately instead of walking 300u forward for Ice Wall first, while keeping close-range (<= 390u) and follow-up Ice Wall responsive
- Fixed Auto Sun Strike overshooting and wild leads on moving targets: stopped forcing full tr.ms over lower measured velocity, tightened steady-course filtering and pre-fire turn/zigzag cancellation during Invoke/camera delay, narrowed obstacle detour angles, and expanded expiring speed-buff tracking
