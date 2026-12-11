# Better Invoker (Invoker Pro — Umbrella Dota 2)

🇷🇺 Глубоко переработанный Invoker для Umbrella: умный Динамик, 12-слотовый конструктор комбо, точные тайминги Tornado/Meteor/Blast/Ice Wall, прокачанный Auto Sun Strike + Cataclysm, умный Alacrity, автофарм двойных кемпов стенкой и встроенное автообновление.

🇬🇧 Ground-up rework of Invoker for Umbrella: Smart Dynamic combo, 12-slot Combo Builder, accurate Tornado/Meteor/Blast/Ice Wall timings, advanced Auto Sun Strike + Cataclysm, Smart Auto-Alacrity, double-camp Ice Wall jungle farm, and a built-in auto-updater.

Latest Version: **v3.2.27** (`1282629` bytes, SHA-256 `144F861F48A9`)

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

## What's New in v3.2.27 / Что нового в v3.2.27

### Русский
- Исправлена блокировка боевой Ice Wall без Аганима в Динамике (H.can_dyn_spell): убран жесткий потолок дальности 455 юнитов, расширен допуск до 600 юнитов (560 при неинвокнутой стенке, до 820 под Ветрами/Еулом) и обновлен ctx.wall_max_d, чтобы Стенка снова кастовалась в обычном радиусе атаки даже при других готовых спеллах
- Убрана поломка Стенки под Ветра и Еул (удален зацикливающийся забег wall_air_plan вплотную на 200 юнитов): Инвокер больше не мечется под врагом в ожидании приземления и сразу выставляет диагональную Ice Wall по касательной перед падением цели
- Исправлен приоритет боевой Стенки в Динамике и защита от зависания слот-комбо: уже скрафченная Ice Wall не игнорируется до 580-640 юнитов в воздухе и контроле, в свободном Exort-комбо приоритет держится до 480 юнитов, а длинная погоня за убегающим врагом в слот-комбо с Продолжать Динамиком вовремя сбрасывается через 1.65с

### English
- Fixed non-Scepter Ice Wall being blocked in Dynamic (H.can_dyn_spell): removed the crippling 455u range ceiling when ranged spells are ready, raised reach to 600u (560u uninvoked, up to 820u during Tornado/Eul lift), and updated ctx.wall_max_d to match full attack range
- Fixed Tornado / Eul Ice Wall stall by removing the unstable wall_air_plan sidestep: Invoker no longer runs 200u underneath the target waiting for landing and instead casts the fast tangential Ice Wall immediately before landing
- Improved Dynamic Ice Wall priority and slot-to-Dynamic timeout: keeps invoked Ice Wall enabled up to 580u on controlled targets and 640u under Tornado/Eul, keeps close Exort Ice Wall priority up to 480u, and times out chasing an escaping target on a custom slot after 1.65s when Continue With Dynamic is enabled
