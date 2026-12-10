# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.13** (`1169524` bytes, SHA-256 `5161F489051D`)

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

## What's New in v3.2.13 / Что нового в v3.2.13

### Русский
- Точный Meteor и Deafening Blast после Tornado: уменьшен лишний отступ центра Метеора назад по целям в воздухе (55-85 вместо 195, чтобы враги падали в центр, а не на край радиуса), уточнено упреждение каста Метеора с учетом докатки и сокращена задержка Deafening Blast после приземления (до 0.14с вместо 0.70с), чтобы цели не успевали выбегать
- Точность Sun Strike в комбо (Cold Snap, Ice Wall, Atos/Gleipnir, Слот 2 и 9): учтен полет снаряда Atos/Gleipnir (1500 ед/с) для SS и Метеора, исправлен пропуск ветки Ice Wall во время мини-стана Cold Snap и добавлена задержка на свежую Стенку, снижено избыточное упреждение под Cold Snap и по неровно бегущим целям в комбо
- Тычки в комбо при кайтинге, удержание дистанции после Tornado и анти-оверкилл Auto-SS: Инвокер больше не пропускает готовые автоатаки ради отхода назад внутри радиуса атаки и начинает замах под свой attack point; исправлено прижатие точки подхода к врагу через препятствия; Auto-SS больше не бьет по критически лоу-ХП целям (на 1 тычку) рядом с союзником
- Исправлены боковой кликабельный тост летала SS и стил Рошана: добавлена собственная кликабельная карточка уведомления справа (ЛКМ переводит камеру на цель, ПКМ скрывает), а стил Рошана/Торментора теперь делит урон СС на количество целей в пите, учитывает реген Рошана и использует устойчивое окно ДПС без ложных срабатываний от одного крита

### English
- Tighter Meteor & Deafening Blast after Tornado: reduced backward Meteor center pull on lifted targets (55-85u instead of 195u so enemies drop dead-center instead of on the outer edge), refined Meteor landing lead, and tightened post-Tornado Deafening Blast wait cap (0.14s instead of 0.70s) so enemies cannot walk out
- Combo Sun Strike accuracy (Cold Snap, Ice Wall, Atos/Gleipnir, Slots 2 & 9): predicted Atos/Gleipnir projectile impact (1500 speed) for SS and Meteor, fixed Ice Wall aim being bypassed by Cold Snap mini-stuns plus fresh Ice Wall grace window, and reduced over-leading under Cold Snap and non-steady combat movement
- Combo auto-attacks while kiting, post-Tornado Keep Distance, and Auto-SS anti-overkill: Invoker now weaves ready attacks before kiting inside attack range and starts attack windup on schedule; fixed ring-approach clamping onto enemy coordinates across terrain; Auto-SS holds fire when an adjacent ally can finish the target in 1 hit
- Fixed clickable side lethal SS toast & Roshan steal timing: added native themed clickable side toast card (LMB snaps camera to target, RMB dismisses) and upgraded Roshan/Tormentor steal to divide SS damage by pit split count, subtract boss regen, and require a sustained 1s+ DPS window
