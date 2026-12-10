# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.22** (`1257671` bytes, SHA-256 `549A01AB8BB7`)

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

## What's New in v3.2.22 / Что нового в v3.2.22

### Русский
- Усилена анти-руин защита Ветрами (Tornado / Eul / Wind Waker) и Бластом под союзных инициаторов и ульты: теперь учитываются не только уже висящие ульты вроде Black Hole, Хроносферы и РП, но и сам момент влета, блинка, прыжка и кастпоинта (Шейкер с Аганимом в полете или с готовым Echo Slam у пачки, SF Requiem, Sand King Epicenter / Burrowstrike, Марс с Ареной, Тайд Ravage, Магнус, Акс, Дарк Сир, МК, Дисраптор, Elder Titan и др.)
- Ветра больше не перебивают 2+ уже застаненных врагов по траектории (не сбивают командный чейн-стан), а проверка союзных инициаторов теперь работает также для авто-Еула, Анти-инициации, Авто-диспела, Авто-прерывания и Авто-комбо слотов даже при выключенном тумблере Умное Tornado
- Deafening Blast в Динамике не отталкивает врагов (кроме добивания и сбития опасного каста), пока союзный Энигма, Войд, Магнус, Акс, SF, Шейкер или Дарк Сир замахивается в них ультой или контролем, а сон Elder Titan больше не сбивается впустую
- Добавлено распознавание опасных зон вражеских Mars Arena of Blood и Disruptor Static Storm (Инвокер больше не блинкается и не заходит туда сам во время кайта/погони)

### English
- Upgraded Tornado / Eul's / Wind Waker and Deafening Blast ally-initiation anti-ruin protection: blocks lifting enemies not only during active Black Hole / Chrono / RP / Duel, but also when allied Earthshaker jumps with Aghs or blinks into a pack with Echo Slam ready, SF winds up Requiem, Sand King channels/leaps with Epicenter, Mars casts Arena, Tidehunter casts Ravage, plus Magnus, Axe, Dark Seer, MK, Disruptor, Elder Titan and others
- Tornado corridor check now also aborts if the line would lift 2+ already-stunned enemies, and ally lock protection is enforced across Tornado, Eul's/Wind Waker, Slot Builder, Auto-Dispel, Auto-Interrupt, Defensive Tornado, Anti-Init, and Cast Guard even if Smart Tornado is toggled off
- Dynamic Deafening Blast now holds knockback (except lethal KS or channel interrupt) while nearby allies are winding up tight AoE disables/ults (Requiem, RP, Berserker's Call, Black Hole, Chrono, Enchant Totem, Vacuum, Echo Stomp) or sleeping targets under Elder Titan Stomp
- Added enemy Mars Arena of Blood and Disruptor Static Storm thinkers to danger-zone avoidance so Invoker will not walk or Blink into them
