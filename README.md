# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.11** (`1149954` bytes, SHA-256 `8B27322DC4EF`)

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

## What's New in v3.2.11 / Что нового в v3.2.11

### Русский
- Поддержка нового героя Bex & Bogg (Auto-SS и Cataclysm): Cosmic Horrors (Q, оцепенение 2.0-2.5с на 3-4 уровне) добавлен в фильтр союзных умений для автоматического Sun Strike и Cataclysm по 1+ и 2+ целям; 4-секундный ченнел Shriek of Shuggoth (E) вне ульта добавлен в авто-прерывание (Tornado/Cold Snap), Auto-SS и Cataclysm
- Защита от ложных кастов на Engorge, Eldritch Grasp и Madness: жертвы в движущемся Engorge больше не принимаются за стационарный Астрал, авто-СС и Катаклизм ждут окончания выплева и притяжки с W, а Безумие (Madness) не считается стоячим таунтом
- Адаптация против ульта The Howling Mass: ченнел Shriek на ходу внутри ульта игнорируется авто-прерыванием и СС, а Динамик без Аганима не бежит в радиус Engorge ставить бесполезную против 100% резиста к замедлению обычную Стенку

### English
- Full Bex & Bogg support (Auto-SS & Cataclysm): Cosmic Horrors (Q, 2.0-2.5s root at lvl 3-4) added to the ally skill filter for automatic Sun Strike and multi-target Cataclysm; enemy Shriek of Shuggoth (E, 4.0s channel outside ult) added to Auto-Interrupt (Tornado/Cold Snap), Auto-SS, and Cataclysm
- False-cast protection on Engorge, Eldritch Grasp & Madness: moving Engorge victims are no longer misclassified as stationary Astral banish, Auto-SS and Cataclysm pause during Engorge carry, ejection knockback, and W pull, and Madness (+35% MS) is no longer treated as a stationary taunt
- The Howling Mass combat awareness: rolling Shriek inside ult is ignored by channel interrupt/SS, and non-Scepter Dynamic Combo skips walking into Engorge range for melee Ice Wall against 100% slow resistance
