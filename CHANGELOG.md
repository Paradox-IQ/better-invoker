# Better Invoker — Changelog / История обновлений

Русский | English — [README](README.md) · [Гайд (RU)](FEATURES.md) · [Feature Guide (EN)](FEATURES_EN.md) · [Direct Download](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua)

## v3.6.1

### Русский
- После резкой остановки врага Tornado перестаёт целиться по прежнему направлению бега. Скрипт дольше отслеживает полёт, если цель отдаляется
- Авто Sun Strike сравнивает доступные цели, учитывает входящих в круг крипов и повторно проверяет урон и контроль после Invoke и перевода камеры
- Если один неподвижный крип мешает добить стоящую цель, Авто Sun Strike может немного сместить прицел. Подсказка над героем показывает деление урона
- После Refresher учитываются обе зоны EMP. Перед приоритетным Blast скрипт оценивает, сколько раз Meteor заденет цель после отталкивания
- Форж дожидается вылета снаряда по ручной команде. Выбор точки фарма Ice Wall больше не зависит от отрисовки подсказок
- Добавлены метки активных нейтральных предметов. Подсказка на метке показывает автоприменение, сбитие Линки и явные шаги в слотах

### English
- Tornado stops leading a target that has come to a halt. Flight tracking follows a retreating target for longer when needed
- Auto Sun Strike compares eligible targets, accounts for creeps entering the area and checks damage and control again after Invoke and camera movement
- Auto Sun Strike can adjust its aim to avoid splitting lethal damage with one stationary creep. The health bar hint shows damage sharing
- Both EMP zones are tracked after Refresher. Before prioritizing Blast, the script estimates how knockback would affect Meteor hits
- A manually ordered Forged Spirit can launch its attack before rejoining the combo. Ice Wall farming chooses its spot independently of HUD updates
- Active neutral items now have inventory badges. Hover over a badge to see automatic use, Linken's breaking and explicit combo steps

## v3.6.0

### Русский
- Улучшен прицел Tornado по быстро бегущим целям: касательное упреждение учитывает реальный разворот героя и радиус смерча (включая скорости выше 580 MS), без ухудшения на ближних целях и резких остановках
- Исправлены ранние срабатывания заклинаний в воздух: устранена ошибка знака таймера Chaos Meteor (-27..-53 мс в неуязвимость на каждом Tornado/Eul), ранний EMP на длинных подъемах, переоценка разворота Meteor Hammer, Cold Snap в полет Eul, неподвижный прогноз по движущемуся Wind Waker и ложный ранний сброс полета Tornado
- Добавлен учет таймера подъема цели под курсором в режиме Комбо по курсору, а также исправлен учет быстрого бинда Tornado
- Исправлены боевые баги: недостижимые предметы в режиме Без движения, двойной EMP после Refresher, физический барьер при добивании с руки в воздухе, авто-Refresher без продолжения, разворот EBlade, стенка за спину, отмена старого Invoke при смене слота, Shift-очередь, подтверждение Ghost Walk, сбитие канала Hammer и устаревшая точка Авто-SS
- Усилена защита от потери правленных локальных копий скрипта и конфликтов хранилища слотов; улучшены выбор цели авто-сбива, защита активных SS/Meteor/EMP от своего Blast, расчет тиков Meteor и деления SS, отмена ложных промахов Авто-SS, отключение нейтралок без задержки и очистка кэша атак союзников
- Исправлен захват жестов в редакторе слотов (с кнопкой Отмена на 1 шаг), перекрытие кнопок SS над портретами при масштабе 150%, отображение источника таймера Eul/Waker/Tornado и отметка выключенной группы в инвентаре

### English
- Improved Tornado aim against fast runners: tangent lead accounts for hero turn time and Tornado radius (including speeds above 580 MS) without harming close targets or sudden stops
- Fixed premature spell hits into airborne targets: resolved the Chaos Meteor timer sign bug (-27..-53 ms early on every Tornado/Eul lift), early EMP on long lifts, Meteor Hammer turn overestimation, Cold Snap into Eul flight, zero lead on moving Wind Waker, and false premature Tornado miss resets
- Synced lift timing for unambiguous targets in Cursor Combo and tracked quick-bind Tornado flights
- Fixed combat bugs: out-of-range items in No Movement mode, double EMP after Refresher, physical barriers in air attack-finish checks, unplayable auto-Refresher casts, EBlade turn timing, backwards Ice Wall fallback, stale Invoke on slot switch, Shift-queued orders, Ghost Walk confirmation, stunned Hammer channels, and stale Auto-SS positions
- Hardened local edited copy protection and slot store conflict guards; improved best-reachable auto-interrupt, active SS/Meteor/EMP protection from own Blast, Meteor lethal tick timing, SS split forecasting, false Auto-SS miss prevention, instant neutral uncheck, and ally attack cache cleanup
- Fixed Combo Builder gesture ownership (with 1-step Undo), 150% topbar SS pill overlap, Eul/Waker/Tornado world timer sources, and disabled-group inventory badge labels

## v3.5.15

### Русский
- Исправлена болтанка героя влево-вправо при выравнивании Ice Wall во время Tornado и в Динамике: после разворота в подготовке герой сразу фиксирует позицию вместо бесконечного хождения боком, а отход в упор отводит на безопасный запас дистанции без повторных дерганий
- Добавлена стабильность выбора стороны и дистанции стены: сохраняется выбранное направление поворота при сближении и удержании цели в воздухе, убраны резкие перебросы угла на пограничных дистанциях

### English
- Fixed left-right hero jitter while aligning Ice Wall during Tornado and in Dynamic combos: during pre-alignment the hero holds position as soon as the turn lines up instead of walking past the target, and close-range step-out moves far enough to avoid repeated back-and-forth loops
- Stabilized Ice Wall turn side and air-wait distance checks: preferred turn side is preserved across approach and step-out, and hysteresis prevents sudden angle flips at distance thresholds

## v3.5.14

### Русский
- Добавлена настройка Только по вижену в разделе Auto Sun Strike: при включении авто Sun Strike не стреляет в туман войны, пропуская скрытый старт и прилет телепорта (включая вражеский фонтан) и стил Рошана без обзора, при этом видимые телепорты и видимый Рошан продолжают работать
- Обновлен пресет Legit: настройка Только по вижену включена в нем по умолчанию и сохраняется при экспорте и импорте конфигов

### English
- Added Visible Only switch in Auto Sun Strike: when enabled, Auto Sun Strike never casts into Fog of War, skipping unseen teleport starts and landings (including enemy fountain) and unseen Roshan steals while keeping visible teleports and visible Roshan active
- Updated the Legit preset: Visible Only is enabled by default in Legit and included in config export and import

## v3.5.13

### Русский
- Исправлен выбор Deafening Blast вместо Chaos Meteor против врагов ближнего боя: стоящий рядом, оглушенный, превращенный или замедленный стеной противник больше не считается атакующим, а реальные атаки в упор и защита при низком здоровье сохранены
- Улучшены комбо с Ethereal Blade и Dagon: скрипт теперь учитывает урон от основного атрибута цели, ждет прилета снаряда перед нажатием Dagon и сбрасывает ожидание при отмене каста
- Исправлен Blink в фиксированных слотах и прыжки через препятствия: проверка точки приземления ищет безопасный запасной вариант со сдвигом или под углом, слот не зависает при недоступном прыжке, а перезарядка фиксируется до отправки приказа
- Исправлены предкаст, Refresher и добивание: устранено зависание при включенном первом заклинании в D и лишний предкаст на пустом слоте, уточнены проверки маны и разрешения Cataclysm для Refresher, а Sun Strike в воздухе больше не пропускается при выключенных автоатаках, обезоруживании, Blade Mail или сейвах врага
- Уточнены тайминги и совместимость: исправлена работа библиотек без глобального окружения, расчет задержки сети, фильтр лечения и времени прогноза союзного урона, учет разделенного Sun Strike, Exort на автоластхите в режиме только комбо, Ghost Walk и дистанция в антиинициаторе, выбор цели Spirit Bear, дальность Force Staff, Caduceus и Hurricane Pike по врагу и длительности каналов

### English
- Fixed Deafening Blast replacing Chaos Meteor against melee enemies: nearby, stunned, hexed, or wall-slowed enemies no longer count as attacking Invoker while genuine melee attacks and low-HP peel remain active
- Improved Ethereal Blade and Dagon combos: damage calculation now includes the target primary attribute bonus, Dagon waits for incoming Ethereal projectile arrival, and cancelled casts clear the pending wait
- Fixed Blink stalls in fixed slots and cliff landings: landing checks now evaluate step-back and angled safe spots without blocking cliffs, unavailable jumps skip cleanly, and cooldown is recorded before casting
- Fixed Precast, Refresher, and air Sun Strike checks: resolved the first-spell-in-D deadlock and empty-slot precast, tightened Refresher mana and Cataclysm checks, and prevented skipping lethal air Sun Strike when combo auto-attacks are off, disarmed, blocked by Blade Mail, or the enemy has escapes
- Improved timings and compatibility: fixed direct runtime library lookups, accurate one-way and round-trip latency math, incoming ally damage clock and heal filtering, split Sun Strike hit tracking, Exort auto-orbs during LastHit in combo-only mode, anti-initiator Ghost Walk and range checks, Spirit Bear targeting, enemy cast ranges for Force Staff, Caduceus, and Hurricane Pike, and channel durations

## v3.5.12

### Русский
- Исправлена кривая постановка Ice Wall за спину во время разворота или кайтинга: скрипт теперь заранее разворачивается под стенку при подготовке заклинания, не отходит назад от цели в момент вызова и не нажимает каст, пока герой еще крутится по прошлой команде движения
- Исправлен досрочный пропуск Ice Wall после долгого ожидания падения Tornado, а предварительный разворот под стенку больше не мешает пересчету Динамики

### English
- Fixed Ice Wall casting backwards during turns or kiting: the hero now pre-aligns toward the wall angle while invoking, avoids stepping backward out of range during preparation, and waits for turn ownership and spin settlement before casting
- Fixed premature Ice Wall skips after long Tornado pre-alignment waits and ensured pre-alignment no longer blocks Dynamic planning

## v3.5.11

### Русский
- Исправлено постоянное пересоздание темы интерфейса в каждом кадре при закрытом меню и убран двойной проход подготовки точек автофарма в одном тике
- Исправлен перехват призванных духов во время комбо: после смерти прошлого крипа утилита духов больше не уводит их с вражеского героя обратно на крипов, сохраняя пробуждение союзников от Nightmare
- Исправлена ошибка, из-за которой при выключенных автоатаках в комбо скрипт мог подавлять Sun Strike и Chaos Meteor по врагу с низким здоровьем, а также учтен запрет атаки в Blade Mail
- Исправлены ложные засчитанные промахи и пауза Авто Sun Strike после отмены каста, а попадания теперь точнее отличают Sun Strike от обычных тычек; авто-Refresher после Катаклизма теперь ждет свободного окна героя
- Объединено переключение слотов (колесико, горячие клавиши и клики по панелям): ручной вызов заклинания больше не сбивается прокруткой, а зависший предкаст старого слота очищается везде одинаково
- Улучшены HUD и конфиги: Alt+ЛКМ снова свободно пингует предметы при выключенном переключении по Alt и поддерживает правый Alt; в режиме панели Только КД ожидающее вызова заклинание остается видимым; исправлен импорт битого кода, проверка записи файла экспорта, защита длинных русских названий профилей и удаление старых дубликатов скрипта
- Расширена отладочная запись последнего комбо при включенном Debug log (нулевая нагрузка в обычной игре)

### English
- Fixed UI theme rebuilding every frame while the menu is closed and prevented double auto-farm spot builder steps in a single update tick
- Fixed Forged Spirit utility retargeting back to creeps during combos after a previous creep dies, while keeping ally Nightmare wake-up active
- Fixed combos suppressing Sun Strike and Chaos Meteor on low-HP enemies when combo auto-attacks are turned off, and prevented attack-finish checks from ignoring Blade Mail blocks
- Fixed false Auto Sun Strike miss counts and pauses after cancelled casts, tightened hit detection to separate Sun Strike from normal attacks, and made auto-Refresher after Cataclysm wait until the hero is free
- Unified slot switching across scroll wheel, hotkeys, and panel clicks so manual invocations are no longer cancelled by scrolling and stale precast queues always clear consistently
- Improved HUD and configs: Alt+LMB pings pass through when Alt badge toggling is off with Right Alt support, Spell Bar Cooldown Only keeps pending queued invocations visible, and fixed broken code import fallback, export write error reporting, long Cyrillic profile name collisions, and strict updater duplicate cleanup
- Added last-combo diagnostic summary logging when Debug log is enabled with zero overhead when off

## v3.5.10

### Русский
- Исправлены лишние автоатаки по крипам во время комбо (особенно на ранних уровнях на миде): после каста спеллов и между тычками скрипт теперь проверяет реальную цель атаки и сразу переводит фокус обратно на вражеского героя
- Исправлено поведение призванных духов в начале комбо: прошлые нажатия остановки или движения перед комбо больше не блокируют духов на несколько секунд, а приказ атаковать цель отдается сразу во время каста и подготовки заклинаний
- Защита от сторонних скриптов: приказы движения и остановки от чужих скриптов больше не замораживают управление духами

### English
- Fixed stray creep auto-attacks during combos (especially early mid lane): after spell casts and between attacks, Invoker now tracks his actual attack target and retargets the enemy hero immediately
- Fixed Forged Spirits standing idle at the start of early combos: pre-combo stop or nearby move commands no longer lock spirits for several seconds, and attack orders now fire immediately during spell invoke and cast windows
- Prevented external scripts from locking Forged Spirit manual-control state on non-user move or stop orders

## v3.5.9

### Русский
- Убраны преждевременные повторные нажатия Invoke при обычном пинге: теперь проверка ответа сервера использует полный двусторонний пинг и не перебивает успешный вызов заклинания
- Улучшен авто-предкаст: готовые Forge Spirit и Alacrity в слоте D больше не останавливают подготовку навсегда, а Ghost Walk удерживает защиту на время инвиза или низкого здоровья; утилиты убраны из раннего списка боевых заклинаний предкаста
- Исправлена мгновенная смена типа сфер в авто-сферах и атаке под Exort: добавлена минимальная пауза между сменой сфер с учетом выбранного плавного темпа
- Улучшено распознавание ручных кастов и работа ручного предкаста: клики движения и камеры больше не превращают срабатывания сторонних скриптов в ручные паузы, а стики и другие предметы не сбрасывают запущенный предкаст по кнопке
- Исправлено переключение слотов прямыми клавишами: незапущенная очередь Invoke от прошлого слота теперь аккуратно очищается так же, как при прокрутке колесиком

### English
- Fixed premature Invoke retries on normal ping: confirmation wait now uses full round-trip latency so a valid Invoke is no longer pressed twice before the server replies
- Improved auto-precast: ready Forge Spirit and Alacrity in slot D no longer freeze preparation indefinitely, Ghost Walk protection stays bounded to stealth or low HP, and utility buffs no longer count as early combat openers
- Fixed instant orb-type flips in Auto Orbs and Exort on Attack: added minimum spacing across orb changes respecting the selected Smooth Humanizer mode
- Improved manual cast detection and manual precast stability: move and camera clicks no longer classify external script casts as manual pauses, and items like Magic Stick or Bottle no longer cancel an active Prepare Spells key request
- Fixed direct slot hotkeys leaving an unstarted Invoke queued from the previous slot, matching scroll-wheel switching

## v3.5.8

### Русский
- Переработан расчет точки приземления Sun Strike по движущимся целям: скрипт сразу использует реальную скорость и направление бега без заниженного упреждения в первые доли секунды и без скачка круга предикта вперед
- Убрано ложное попадание авто Sun Strike по бегущему врагу в деревья и непроходимые участки: если расчетный путь упирается в препятствие и сильно обрезается, авто Sun Strike пропускает такой бросок
- Усилена повторная проверка ровного курса во время вызова Sun Strike и перевода камеры: если цель успела повернуть или сбить прямую линию бега, выстрел безопасно отменяется вместо промаха

### English
- Reworked Sun Strike prediction for moving targets: aim now uses live move speed and heading immediately without artificially short lead during the first second or sudden landing circle jumps
- Prevented Auto Sun Strike from firing into truncated tree or cliff paths: moving shots are skipped when terrain clamping cuts off the predicted path
- Strengthened moving-target re-validation during Sun Strike Invoke and camera pans so shots cancel cleanly if the target turns or breaks a straight run

## v3.5.7

### Русский
- Ускорен бросок Кровавой гранаты в файтах: граната больше не ждет Tornado и получает повышенный приоритет для раннего замедления цели, сохраняя приоритет Eul, контроля, Meteor Hammer и защиты от Blade Mail
- Исправлен старт комбо при новом нажатии из невидимости: свежее нажатие клавиши комбо сразу снимает защитную паузу от Ghost Walk или Shadow Blade в самом комбо, а при удержании комбо свежий инвиз по-прежнему не сбивается
- Защищен ранний порядок Ice Wall перед Sun Strike, Cataclysm и Chaos Meteor: скрипт не пропускает Ice Wall в слоте при долгой перезарядке Invoke, если следующие спеллы реально готовы, и не кидает готовый Sun Strike в обход стенки вблизи без контроля

### English
- Improved Blood Grenade responsiveness in fights: it no longer waits on Tornado and gets boosted early-slow priority inside the planner while still respecting Eul, hard CC, Meteor Hammer, and Blade Mail
- Fixed starting a combo from invisibility: a fresh Combo press immediately ignores the recent Ghost Walk / Shadow Blade hold guard inside combo execution, while pressing invis mid-hold still protects stealth
- Protected early Ice Wall before Sun Strike / Cataclysm / Chaos Meteor order: custom slots keep Ice Wall on longer Invoke cooldowns when those follow-ups are actually ready, and close-range Sun Strike no longer cuts ahead of Ice Wall without control

## v3.5.6

### Русский
- Исправлен приоритет Chaos Meteor и Deafening Blast в Динамике: после Cold Snap с Ice Wall, Forge Spirit или Hex скрипт больше не кидает Blast раньше Meteor, честно учитывает полное горение и тики Meteor, а также учитывает только что скастованную Ice Wall
- Восстановлена защита от преждевременного Deafening Blast в планировщике: Blast теперь не отталкивает врага со стенки и раньше Meteor, но по-прежнему применяется для добивания, защиты от атаки вплотную и сбития телепортов или каналов
- Улучшен Плавный темп для нажатия сфер: при включенном режиме Мягкий или Естественный сферы больше не прожимаются мгновенно даже при выбранной скорости Быстрая (Бурст), а тайминги Tornado и Eul автоматически учитывают выбранный темп

### English
- Fixed Chaos Meteor vs Deafening Blast priority in Dynamic combos: after Cold Snap with Ice Wall, Forge Spirit, or Hex, the planner no longer casts Blast ahead of Meteor, accounts for full Meteor burn and realistic contacts, and recognizes a freshly cast Ice Wall
- Restored premature Deafening Blast protection in the planner: Blast no longer knocks enemies off Ice Wall ahead of Meteor, while still triggering for kills, close-range peel, and TP or channel interrupts
- Improved Smooth Humanizer orb pacing: when Soft or Natural is enabled, orb presses are spaced out naturally instead of firing instantly even with Fast (Burst) combo speed selected, and Tornado/Eul timings stay synced

## v3.5.5

### Русский
- Исправлена постановка обычной Ice Wall поперек убегающего врага и промахи перед целью: скрипт теперь разворачивается боком вдоль пути отхода цели даже на ближней и средней дистанции и не отпускает стенку в пустоту при неполном развороте
- Исправлен выбор угла прыжка в Адаптивном Blink под Ice Wall: теперь прыжок оценивает расположение стенки вдоль движения противника, а не поперек
- Устранен сброс угла разворота Ice Wall во время паузы между кастами: при включенном сглаживании или обычной скорости комбо герой удерживает разворот под стенку вместо лишних тычек и поворотов в цель

### English
- Fixed normal Ice Wall being cast perpendicular in front of fleeing enemies or falling short: Invoker now turns sideways along the target's escape path even at close and mid range and avoids releasing the wall prematurely before turning
- Fixed Adaptive Blink angle scoring for Ice Wall: jump positions now reward aligning the wall along the enemy's movement direction instead of across it
- Fixed Ice Wall facing reset during cast gaps: in non-Burst or Humanizer profiles, Invoker now holds the wall alignment during the delay between casts instead of turning back toward the target

## v3.5.4

### Русский
- Исправлен краш отрисовки HUD и индикаторов Sun Strike в матчах против иллюзионистов (Phantom Lancer, Naga Siren, Terrorblade, Manta): кэш героев теперь проверяет актуальность сущностей при исчезновении иллюзий между кадрами
- Повышена надежность Invoke при потере нажатия или высокой нагрузке на очередь приказов: если нажатие Invoke не дошло до сервера при готовых сферах и нулевой перезарядке, скрипт автоматически делает одну безопасную повторную попытку вместо сброса по таймауту

### English
- Fixed an OnDraw crash affecting HUD and Sun Strike indicators in matches with illusion heroes (Phantom Lancer, Naga Siren, Terrorblade, Manta): cached hero handles are now validated before use when illusions despawn between frames
- Improved Invoke reliability when an order is dropped under heavy queue load: if Invoke remains off cooldown with matching orbs after the initial press, the script performs one safe retry through the normal order queue instead of timing out

## v3.5.3

### Русский
- Переработана Динамика и совместный планировщик: расчет цепочек заклинаний, предметов и второй прокрутки через Refresher на горизонте до 4.5 с с адаптивной глубиной, учетом маны, перезарядок, времени Invoke, текущих D/F, контроля и кнопок защиты врага; работает при обоих положениях приоритета D/F и снижает лишнее перебирание слотов при смещении дистанции
- Добавлен четвертый режим Blink (Адаптивный): сам подбирает дистанцию и оптимальный угол прыжка вокруг цели под Ice Wall, Chaos Meteor, Deafening Blast и Tornado с проверкой препятствий, перепадов высоты, опасных зон и лишних врагов рядом; прежние режимы и ручной Blink в слоте сохранены
- Добавлена настройка Атаковать в Blade Mail (выключена по умолчанию): скрипт защищает атаки, комбо, Авто-SS и форжей от возврата урона при активном Blade Mail; доработаны связки Hex -> EMP с Shard -> Meteor Hammer / Starforge и окна продления контроля
- Усилена защита фиксированных слотов и прицеливание: исправлен режим Только слот (без обходов через авто-Blink и посторонние предметы), защищены старт Cold Snap -> Ice Wall -> Sun Strike / Cataclysm и приоритет Tornado; улучшены постановка Ice Wall по движущейся цели, ближний Chaos Meteor, синхронизация Blast с прокатом Meteor и притяжением EMP, а также прогноз Sun Strike и дальности Hammer после отталкивания
- Улучшены HUD, ввод и надежность хранения: метки предметов в инвентаре переключаются только полноценным кликом по одной метке (перетаскивание предметов больше не сбивает настройки), в Динамике убрано мелькание частых статусов каста, обновлены переносы подсказок EN/RU, все 32 бинда обновляют подписи при смене языка, а сохранение переведено на чистый db с одноразовым переносом старого профиля

### English
- Overhauled Dynamic combo planner: joint 4.5s adaptive-depth search across all 10 spells, offensive items, and Refresher second rotations accounting for mana, cooldowns, Invoke time, current D/F, control windows, and enemy defenses; active with Ready D/F Priority both on and off, with stabilized decisions that stop pointless D/F cycling
- Added Adaptive Blink mode: automatically picks optimal jump distance and flanking angle around the target for Ice Wall, Chaos Meteor, Deafening Blast, and Tornado while checking obstacles, elevation, danger zones, and nearby threats; previous Blink modes and explicit slot Blink keep their behavior
- Added Attack into Blade Mail toggle (off by default) to protect attacks, combos, Auto Sun Strike, and Forged Spirits from active Blade Mail reflection; refined Hex -> EMP Shard -> Meteor Hammer / Starforge windows and control chaining
- Hardened fixed combo slots and aiming: fixed Slot Only item mode (no unintended auto-Blink or stray item bypasses), protected Cold Snap -> Ice Wall -> Sun Strike / Cataclysm openers and Tornado priority; improved Ice Wall alignment on moving targets, close-range Chaos Meteor aim, Blast sync with Meteor roll and EMP Shard pull, plus post-knockback Sun Strike and Hammer reach checks
- Improved HUD, input, and storage reliability: inventory item badges now require a clean click-and-release on the same badge so dragging items never misfires toggles, removed noisy cast-status flicker in Dynamic, refined EN/RU tooltip wrapping, refreshed all 32 bind names on language switches, and moved persistence cleanly to db with one-time legacy import

## v3.4.6

### Русский
- Уточнены подсказки в меню и инструкции по совместимости со встроенным Килл-стиллером Umbrella: убраны упоминания несуществующих пунктов и указаны реальные настройки отключения

### English
- Clarified menu tooltips and compatibility notes for Umbrella's built-in Kill Stealer: removed references to nonexistent toggles and pointed to the actual disable switches

## v3.4.5

### Русский
- Исправлено возможное залипание кликов мыши по слотам и кнопкам HUD: сброс залипшего состояния перехвата клика при новом нажатии ЛКМ и корректная обработка нулевого времени кадра, чтобы вкладки конструктора комбо и выдвижная панель слотов не переставали реагировать
- Исправлено перекрытие кликов на панели комбо: панель биндов больше не блокирует нажатия по слотам при наложении, а уголок растягивания не перехватывает клик по последнему слоту в режиме Динамики или без превью
- Синхронизировано переключение слотов при открытом конструкторе комбо: выбор слота на панели комбо, биндами или колесом мыши сразу переключает активную вкладку конструктора, а закрытие конструктора горячей клавишей корректно отменяет перетаскивание

### English
- Fixed mouse clicks potentially stopping on combo slots and HUD buttons: cleared stale click-swallow state on fresh LMB press and guarded zero frame-time steps so Combo Builder tabs and the expandable Combo Bar tray never freeze
- Fixed Combo Bar click blocking: Keybinds Panel no longer swallows clicks on overlapping Combo Bar slots, and the bottom-right resize grip yields to the last slot button when Dynamic mode or queue preview is hidden
- Synced slot switching with open Combo Builder: changing slots via Combo Bar, hotkeys, or mouse wheel immediately updates the open Builder tab, and closing Builder by hotkey cleanly cancels active dragging

## v3.4.4

### Русский
- Сетка в 2 ряда для панели комбо: добавлена настройка ориентации слотов (В 1 ряд или Сетка 2 ряда) с высокой кнопкой D слева и двумя ровными рядами слотов справа (например 2x6 при 12 слотах), чтобы панель стала заметно уже и компактнее на экране

### English
- 2-Row Grid layout for Combo Bar: added a Slot Layout setting (1 Row or Grid 2 Rows) featuring a tall D button on the left and two even rows of numbered slots on the right (2x6 for 12 slots) for a much more compact on-screen bar

## v3.4.3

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

## v3.4.2

### Русский
- Исправлен экспорт и импорт конфигов: флаг приземлений Sun Strike больше не конфликтует со слотами комбо и не сбрасывает сохраненные связки, а фильтры Auto Sun Strike корректно сохраняются и загружаются из базы
- Повышена надежность автообновления и защиты копий: обновление не заменяет файл при сбое резервной копии, не удаляет локально измененные копии той же версии, а случайное отпускание кнопки мыши вне кнопки в карточке больше не запускает действие
- Исправлены ошибки Cataclysm и Refresher: враги в Astral и Disruption больше не считаются уязвимыми раньше времени выхода, цель и число врагов перепроверяются после Invoke, отложенный Refresher соблюдает все ограничения и ману, а в курсор-динамике Refresher и Refresher Shard не тратятся в пустую землю
- Исправлены боевые баги и тайминги: инвертированный знак смещения тайминга падения из Tornado и Eul, отказ от добивающих спеллов под обезоруживанием, пауза при уходе в невидимость, ложный Ghost Walk при открытии чата или магазина, лишние прыжки Blink в режиме инициации, обнаружение вражеского канала Meteor Hammer и учет магического барьера в анти-оверкилле
- Исправлены ошибки интерфейса и стабильности: клики сквозь окно конструктора комбо, ложный индикатор KILL при перезарядке Invoke, таймер активного Sun Strike, подсветка переключателей в панели биндов, сортировка Форжей и утечки глобальных переменных

### English
- Fixed config export and import: the Sun Strike landing flag no longer collides with combo slots or wipes saved combos, and Auto Sun Strike skill filters load and save properly from storage
- Hardened auto-updater and duplicate safety: updates abort instead of overwriting if backup creation fails, same-version copies with local changes are never deleted as duplicates, and releasing mouse click from outside an update card button never triggers it
- Fixed Cataclysm and Refresher logic: enemies banished in Astral or Disruption are no longer counted as vulnerable before exiting banishment, targets and quorum are re-validated after Invoke, delayed Refresher respects all locks and mana checks, and cursor dynamic combos never waste Refresher Orb or Shard on empty ground
- Fixed combat bugs and timings: corrected inverted Tornado/Eul drop offset slider sign, stopped disarmed Invoker from skipping lethal spells for right-clicks, fixed invisibility pause initialization, prevented Ghost Walk when opening chat or shop, fixed close-range Blink in initiation mode, added enemy Meteor Hammer channel detection, and fixed magic barrier accounting in anti-overkill
- Fixed HUD and stability issues: blocked click-through inside the Combo Builder window, fixed false KILL indicator while Invoke is on cooldown, fixed active Sun Strike timer display, fixed toggle highlight in Keybinds Panel, fixed Forged Spirits sort ordering, and removed accidental global leaks

## v3.4.1

### Русский
- Исправлена работа предметов, игнорирующих Linken's Sphere (Spirit Vessel, Urn of Shadows, Essence Distiller, Crippling Crossbow, Brick и Psychic Headband): комбо больше не пропускает их и не тратит сбитие Линки перед их применением
- Уточнен список предметов, защищенных от слива в Linken's Sphere (оставлены только реально блокируемые Линкой: Hex, Orchid, Bloodthorn, Nullifier, Ethereal, Dagon, Eul, Wind Waker, Abyssal, Skypiercer, Atos, Halberd, Harpoon, Diffusal и Disperser)

### English
- Fixed items that bypass Linken's Sphere (Spirit Vessel, Urn of Shadows, Essence Distiller, Crippling Crossbow, Brick, and Psychic Headband): combos no longer skip them or spend a Linken breaker before casting them
- Refined the Linken-protected item list to include only items actually blocked by Linken's Sphere (Hex, Orchid, Bloodthorn, Nullifier, Ethereal, Dagon, Eul, Wind Waker, Abyssal, Skypiercer, Atos, Halberd, Harpoon, Diffusal, and Disperser)

## v3.4.0

### Русский
- Умная работа с Linken's Sphere и отражением заклинаний: Cast Guard теперь отменяет направленный каст при внезапном появлении Линки во время разворота, расширена защита от слива предметов в Линку и добавлен учет Counterspell на союзнике от Anti-Mage
- Учет бонуса к дальности каста (Aether Lens, нейтральные предметы и таланты): комбо и Blink Dagger теперь используют реальную увеличенную дальность заклинаний и предметов, не тратя лишнее время на сближение
- Точные тайминги и защита от наложений: исправлена длительность Eul и Wind Waker против врагов с сопротивлением эффектам, а BKB и Minotaur Horn больше не прожимаются поверх уже активного иммунитета к эффектам
- Надежность реакций и плавность сфер: пошаговое включение трех Wex после Ghost Walk без пропуска нажатий, единая проверка всех видов контроля на Инвокере и повторная проверка цели после Invoke для авто-сбития, диспела и анти-инициации
- Усиленный Auto Sun Strike и оптимизация FPS: добавлен стил Рошана в тумане войны, более точный анти-оверкилл с учетом летящих снарядов и периодического урона союзников, улучшенное отслеживание врагов в тумане и снижение нагрузки при автофарме и отрисовке

### English
- Smarter Linken's Sphere and spell reflection handling: Cast Guard now cancels targeted casts if Linken's Sphere appears mid-turn, expanded Linken protection across targeted items, and added Anti-Mage Counterspell Ally tracking
- Cast Range Bonus support (Aether Lens, neutral items, and talents): combos and Blink Dagger now use true effective cast range instead of walking unnecessarily close
- Accurate timings and overlap protection: fixed Eul and Wind Waker cyclone duration against high Status Resistance targets, and prevented BKB and Minotaur Horn from overlapping active debuff immunity
- More reliable reactions and smoother orb switching: stepped triple-Wex activation after Ghost Walk without dropped presses, unified self-incapacitation checks across saves and automation, and post-Invoke target re-validation for auto-interrupt, dispel, and anti-initiation
- Upgraded Auto Sun Strike and FPS optimization: added Roshan steal through fog of war, more accurate anti-overkill using incoming ally projectiles and DoT prediction, improved fog position tracking, and reduced frame allocations in Auto-Farm and rendering

## v3.3.6

### Русский
- Исправлена критическая ошибка загрузки скрипта (file access denied), из-за которой на части ПК с нерусской локалью Windows или кириллицей в имени пользователя и названиях файлов скрипт не загружался и не появлялся в меню
- Сканер дубликатов и автообновление теперь используют безопасные относительные пути и заранее отфильтровывают небезопасные для песочницы Umbrella пути с кириллицей

### English
- Fixed a critical script load crash (file access denied) that prevented the script and menu from loading on PCs with non-Russian Windows locales or Cyrillic characters in Windows usernames or script filenames
- Duplicate scanner and auto-updater now prefer safe relative paths and filter out non-ASCII paths rejected by Umbrella Lua security before calling file I/O

## v3.3.5

### Русский
- Честная перезагрузка после обновления: в режиме Спрашивать и при ручном нажатии Обновить скрипты больше не перезагружаются сами после скачивания, а ждут клика по кнопке Перезагрузить
- Кнопка Позже и закрытие карточки (включая крестик и ESC) теперь гарантированно отменяют любую отложенную перезагрузку
- Умный режим Авто: автоперезагрузка срабатывает только в режиме Авто и только в главном меню, и при этом ждет окончания загрузки других наших скриптов линейки Better (например, Better Tinker), чтобы не оборвать параллельное обновление

### English
- Honest post-update reload: in Ask mode and after manually clicking Update, scripts no longer auto-reload on their own and instead wait for you to click Reload
- Later and closing the update card (including X and ESC) now reliably cancel any scheduled reload
- Smart Auto mode: auto-reload now runs only in Auto mode while in the main menu, and waits for other Better scripts (such as Better Tinker) to finish downloading before reloading

## v3.3.4

### Русский
- Восстановлена автоматическая подготовка заклинаний (Prepare Spells) и работа Авто-сфер в Ghost Walk и любой другой невидимости (руна невидимости, Glimmer, Shadow Blade, Moonlight Shadow): в Доте переключение сфер и Invoke не сбивают инвиз, поэтому скрипт теперь снова заранее готовит стартовые спеллы комбо во время передвижения в невидимости (непрожатый готовый Ghost Walk в слоте D по-прежнему защищен от перезаписи)

### English
- Restored automatic Prepare Spells and Auto-Orbs while invisible in Ghost Walk and other invisibility sources (Invisibility Rune, Glimmer Cape, Shadow Blade, Moonlight Shadow): orbs and Invoke do not break invisibility in Dota 2, so the script again pre-invokes opening combo spells while roaming invisible (ready uncast Ghost Walk in slot D remains protected from being overwritten)

## v3.3.3

### Русский
- Переработана боевая постановка Ice Wall (без Аганима) против догоняющих и убегающих врагов: герой больше не бежит навстречу врагу, который сам бежит на Инвокера (сразу разворачивается и ставит стенку перед лицом на пути погони), не попадает в бесконечные танцы туда-сюда при погоне за убегающей целью через крипов, вставляет тычки во время сближения и добивает с руки просевшего убегающего врага вместо лишнего разворота на стенку
- Исправлена кривая постановка Ice Wall в автофарме двойного кемпа на верхнем мидовом споте сил тьмы (и повышена точность разворота на всех кемпах): убран принудительный порядок молоток раньше стенки на этом споте (из-за которого крипы окружали и сдвигали героя в скалу до каста стенки), а перед кастом Ice Wall теперь гарантированно завершается поворот и гасится инерция шага с защитой от разворота на автоатаку

### English
- Reworked non-Scepter combat Ice Wall alignment against chasing and fleeing enemies: stops walking straight into an enemy chasing Invoker (immediately turns to drop Ice Wall across their chase path), eliminates infinite approach-turn ping-pong when chasing through creeps, weaves ready auto-attacks while closing distance, and finishes low-HP fleeing targets with right-clicks instead of dancing for an angle
- Fixed crooked Auto-Farm Ice Wall on the Dire upper mid rock double-camp (and hardened wall turn accuracy on all camps): removed the forced Hammer-first override on that camp (where creeps crowded and pushed Invoker into the cliff before Ice Wall), and ensured full turn settle plus movement stop before casting Ice Wall so cliff slide or auto-attack cannot twist the cast angle

## v3.3.2

### Русский
- Расширено избегание опасных зон и добавлен активный выход из них в стиле передвижения К цели: помимо Chronosphere, Black Hole и Mars Arena скрипт теперь учитывает Static Storm и Kinetic Field Дизраптора, Smoke Screen Рики, Pit of Malice и Firestorm Андерлорда, Blood Rite Бладсикера, Mystic Flare Скаймага, Nethertoxin Вайпера, Acid Spray Алхимика, Midnight Pulse Энигмы, Time Zone Войда и The Calling Муэрты; герой сам выбегает из опасной зоны (если не заперт в уже закрытой арене или Kinetic Field) и успевает выйти из Kinetic Field до его срабатывания
- Исправлено застревание в деревьях и остановки во время комбо: при подходе к цели скрипт больше не обрезает маршрут на передней грани дерева и не замирает на месте, а дает нативному поиску пути Dota 2 плавно обходить деревья; слайдер Сохранять дистанцию теперь корректно соблюдается при преследовании и орб-волке
- Исправлены касты комбо в Juggernaut Blade Fury, Lifestealer Rage и BKB: защита от иммунитета к эффектам теперь работает и в пользовательских слотах, и на спеллах по области (Tornado, Meteor, Blast, EMP, Ice Wall, Meteor Hammer и др.), рассчитывает точное время прилета каждого спелла (включая Meteor) и распознает любые источники иммунитета к эффектам (Sun Strike, Cataclysm, Abyssal и Nullifier по-прежнему работают сквозь BKB)
- Устранен фриз на 2-3 секунды при загрузке реального матча (вызывавший автоматическую перезагрузку Umbrella по F7 на части ПК): построение точек двойного фарма стенкой переведено на покадровый асинхронный расчет с кэшированием деревьев и земли
- Исправлена скрытая ошибка проверки эскейпов для Meteor Hammer после Tornado (восстановлена защита от траты молотка в готовый Force Staff, Eul, BKB или эскейп-скилл при коротком подъеме)

### English
- Expanded dangerous AoE avoidance and added active step-out escape in Follow Target movement style: beyond Chronosphere, Black Hole, and Mars Arena, the script now handles Disruptor Static Storm and Kinetic Field, Riki Smoke Screen, Underlord Pit of Malice and Firestorm, Bloodseeker Blood Rite, Skywrath Mystic Flare, Viper Nethertoxin, Alchemist Acid Spray, Enigma Midnight Pulse, Void Time Zone, and Muerta The Calling; Invoker actively walks out of escapable zones (and out of forming Kinetic Field before it closes) without running into closed trap walls
- Fixed getting stuck on trees and standing still during combo chase: movement no longer clamps move orders to the front edge of trees or freezes with HoldPosition, allowing Dota 2 native pathfinding to route cleanly around trees; Keep Distance slider is now accurately honored during chase and hit-and-run
- Fixed combo casting spells into Juggernaut Blade Fury, Lifestealer Rage, and BKB: debuff-immunity checks now apply to custom combo slots and ground/AoE spells (Tornado, Meteor, Blast, EMP, Ice Wall, Meteor Hammer, etc.), use exact impact times (fixing Meteor travel delay), and detect all debuff-immunity sources (while Sun Strike, Cataclysm, Abyssal, and Nullifier continue piercing BKB)
- Eliminated the 2-3 second freeze on real match load (which could trigger Umbrella F7 auto-reload on slower CPUs): Ice Wall double-camp spot calculation is now frame-sliced with per-pair tree and terrain caching
- Fixed a bug in Meteor Hammer dodge timing checks after Tornado (restoring protection against wasting Hammer into ready Force Staff, Eul, BKB, or escape abilities on short lifts)

## v3.3.1

### Русский
- Исправлены ложные выстрелы Авто Sun Strike в мид и в пустые точки в начале игры: скрипт теперь жестко отсекает союзные ТП (включая свой ТП и ТП на союзные вышки), отменяет выстрел при фейке или отмене ТП во время инвока и камеры, сузил радиус сопоставления туманного старта ТП и игнорирует нулевую координату центра карты
- Защищен слот D от неожиданной подмены перед ручным кастом: автоматический предварительный каст больше не перезаписывает готовых к применению Форжей, Alacrity или Ghost Walk в слоте D, пока вы сами их не нажмете или не запустите комбо
- Исправлено случайное снятие невидимости: авто-прекаст больше не сбивает Ghost Walk и любой инвиз, а авто-сферы не сбивают руну невидимости, Glimmer, Shadow Blade и Moonlight Shadow (переключение сфер внутри Ghost Walk сохранено)
- Поправлены проверки Авто-СС и Катаклизма: выстрел по бегущей цели отменяется, если враг остановился во время инвока или перевода камеры, анти-оверкилл больше не путает союзных мили-крипов на линии с ударами по герою, а настройка фильтра скиллов для Катаклизма теперь корректно учитывает потоковые способности

### English
- Fixed false Auto Sun Strike shots into mid and empty ground early game: strictly rejects allied TPs (including self TP and TPs to allied towers), aborts shots if a TP is cancelled during invoke or camera move, tightened fog TP-start matching radius, and rejects uninitialized zero-origin map center coordinates
- Protected slot D from surprise swaps before manual casts: automatic precast no longer overwrites ready Forge Spirit, Alacrity, or Ghost Walk sitting in slot D until you cast them or start a combo
- Fixed accidental invisibility breaks: automatic precast no longer breaks Ghost Walk or any invisibility, and Auto-Orbs no longer breaks Invisibility Rune, Glimmer Cape, Shadow Blade, or Moonlight Shadow (orb switching inside Ghost Walk remains intact)
- Fixed Auto-SS and Cataclysm edge checks: moving shots abort cleanly if the target stops running during invoke or camera movement, anti-overkill no longer counts out-of-range allied melee creeps hitting lane creeps, and Cataclysm skill-filter toggle now applies to enemy channeled spells too

## v3.3.0

### Русский
- Исправлен расчет деления урона Sun Strike по иллюзиям, крипам и призванным юнитам (PL, Naga, CK, TB, Manta и др.): скрипт теперь учитывает иллюзии, бегущие вместе с героем к точке предикта, корректно считает саму цель во время Tornado, Eul, Astral и ТП, учитывает одновременное приземление иллюзий из общего Tornado и использует точный радиус попадания с учетом хитбокса юнитов

### English
- Fixed Sun Strike damage split calculation against illusions, creeps, and summons (PL, Naga, CK, TB, Manta, etc.): now predicts moving illusions running in formation with the hero toward the aim point, always counts the main target during Tornado/Eul/Astral/TP, accounts for illusions lifted in the same Tornado, and uses exact AoE + hull radius collision checks

## v3.2.39

### Русский
- Исправлено наложение карточек автообновления между разными скриптами линейки Better (например, Better Invoker и Better Tinker): общий стек карточек переведен на общее хранилище db, поэтому карточки корректно выстраиваются столбиком без перекрытия и по одной закрываются клавишей ESC

### English
- Fixed overlapping auto-updater cards across Better scripts (such as Better Invoker and Better Tinker): migrated the shared card stack to the cross-script db store so multiple update cards stack cleanly without overlapping and close one by one with ESC

## v3.2.38

### Русский
- Добавлена настройка очереди клика на панели перезарядок (Очередь клика при КД Invoke): если нажать на иконку спелла во время перезарядки Invoke или сразу после клика по первому спеллу, второй спелл встанет в очередь с подсветкой на панели и автоматически сварится сразу по готовности Invoke (повторный клик отменяет)
- Добавлена память кемпов до следующей минуты для автофарма стенкой: скрипт запоминает зачищенные и увиденные пустыми кемпы до спавна на :00 (и сбрасывает метку, если там снова появляются крипы), поэтому герой больше не бегает проверять пустые кемпы в тумане и не ставит стенку в пустоту
- Обновлена визуализация двойных кемпов: зачищенные кемпы приглушаются на земле, а для полностью пустой пары показывается обратный отсчет до следующего спавна крипов

### English
- Added Spell Bar click queue toggle (Queue Click on Invoke CD): clicking a spell icon while Invoke is on cooldown or right after another spell click queues it with an icon highlight and automatically invokes it the moment Invoke is ready (click again to cancel)
- Added per-minute camp memory for Ice Wall Auto-Farm: remembers cleared and seen-empty neutral camps until the next :00 spawn minute (resetting immediately if creeps appear), preventing the hero from walking into empty camps in fog or casting Ice Wall on empty ground
- Updated Double-Camp Visualizer: cleared camps are dimmed on the ground and fully cleared pairs display a countdown until the next minute creep respawn

## v3.2.37

### Русский
- Исправлена работа Sun Strike и Cataclysm против BKB и иммунитета к эффектам: чистый урон полностью пробивает BKB, поэтому Катаклизм, СС в комбо и Авто Sun Strike больше не пропускают цели из-за активного или готового BKB, Minotaur Horn, Rage, Blade Fury или Repel
- Логика для Meteor Hammer сохранена корректной: магический урон и оглушение по-прежнему учитывают готовый BKB и иммунитет к эффектам после Tornado, чтобы не тратить молоток впустую без гарантированного тайминга
- Убрана лишняя блокировка Авто Sun Strike по бегущим героям с блинками и дэшами: скрипт теперь стреляет по любой ровно бегущей цели вне зависимости от наличия способностей перемещения

### English
- Fixed Sun Strike and Cataclysm against BKB and Debuff Immunity: pure damage pierces BKB, so Cataclysm, combo Sun Strike, and Auto Sun Strike no longer skip targets because of active or ready BKB, Minotaur Horn, Rage, Blade Fury, or Repel
- Kept Meteor Hammer dodge logic intact: magical damage and stun still respect ready BKB and Debuff Immunity after Tornado so Hammer is not wasted without a zero-gap landing timing
- Removed the unnecessary Auto Sun Strike block on moving targets with blink or dash abilities: moving shots now trigger on any steadily running enemy

## v3.2.36

### Русский
- Улучшена логика Meteor Hammer и Sun Strike после Tornado: против врагов с готовым эскейпом или защитным предметом (Doppelganger, Force Staff, Eul, BKB, Manta, Blink и др.) скрипт больше не тратит их впустую, пока уровень Quas не позволяет приземлить удар точно в тайминг без окна на побег
- Исправлено подвисание Инвокера на месте после каста дальнего Tornado: теперь герой сразу сближается с целью во время полета и подъема ветров, чтобы вовремя дать продолжение комбо
- Переработан Deafening Blast в Динамическом комбо: скрипт больше не отталкивает убегающую цель с достаточным запасом ХП без Meteor и без летала, а при влете врагов и получении урона вблизи отдает Бласту высокий защитный приоритет, чтобы оттолкнуть и обезоружить нападающего
- Исправлен быстрый каст Deafening Blast и Tornado по бинду: теперь волна всегда летит точно в текущую сторону курсора без промахов из-за движения героя во время Invoke и без лишней подбежки при далеком клике
- Улучшено срабатывание Авто Sun Strike: скрипт теперь видит нейтральные эскейп-предметы врагов, корректно бьет по бегущим целям без блинка/дэша, надежнее ловит короткие станы по целям без эскейпа и не тратит СС в окно приземления из ветров против эскейп-героев

### English
- Improved Meteor Hammer and Sun Strike logic after Tornado: against enemies with a ready escape ability or defensive item (Doppelganger, Force Staff, Eul, BKB, Manta, Blink, etc.), they are no longer wasted until Quas level allows a zero-gap landing hit
- Fixed Invoker standing still after casting long-range Tornado: hero now smoothly closes distance during Tornado flight and lift to follow up cleanly
- Reworked Deafening Blast in Dynamic combo: stops knocking fleeing non-lethal targets farther away without Meteor or peel need, and gives Blast high defensive priority when enemies jump and attack Invoker at close range
- Fixed Quick-Cast Deafening Blast and Tornado spell binds: waves now always fire immediately in the live cursor direction without shooting sideways or backwards from hero movement during Invoke
- Improved Auto Sun Strike reliability: detects enemy neutral dodge items, no longer blocks moving shots on heroes without real blink/dash skills, catches safe short stuns on immobile targets, and avoids landing-gap shots after cyclones against escape heroes

## v3.2.35

### Русский
- Убрана акцентная полоска сверху у карточки автообновления, теперь оформление карточки единое с остальными скриптами линейки Better

### English
- Removed the top accent line on the auto-updater card for a cleaner, unified look across Better scripts

## v3.2.34

### Русский
- Добавлена поддержка общего стека карточек автообновления для линейки Better скриптов: при одновременном появлении нескольких карточек обновлений (например, Better Invoker и Better Tinker) они аккуратно выстраиваются столбиком без наложения, а клавиша ESC закрывает их по одной

### English
- Added shared auto-updater card stack support across Better scripts: when multiple update cards open at once (such as Better Invoker and Better Tinker), they now stack cleanly without overlapping and ESC closes them one by one

## v3.2.33

### Русский
- Добавлена ненавязчивая подсказка в меню (появляется только при включенном встроенном Kill Stealer) и обновлены подсказки настроек о том, что в General -> Kill Stealer нужно отключить скиллы Инвокера и подсчет стила с руки
- Улучшена совместимость с внешними модулями Umbrella: чужие касты способностей Инвокера больше не запускают длинную ручную паузу Авто-SS и не сбивают кэш сфер и слотов

### English
- Added a subtle menu hint (shown only while built-in Kill Stealer is enabled) and updated setting tooltips recommending to disable Invoker spells and right-click killsteal inside General -> Kill Stealer
- Improved compatibility with external Umbrella modules: external Invoker spell casts no longer trigger a long manual Auto-SS pause and properly keep orb and slot caches in sync

## v3.2.32

### Русский
- Исправлен пропуск Ice Wall в слот-комбо на ранних уровнях (например Cold Snap + Ice Wall + Sun Strike до 6 уровня): увеличен лимит подхода к цели в слот-комбо с 1.65с до 2.65с для низкой скорости бега и добавлена защита can_skip_long_inv от пропуска Ice Wall перед Sun Strike, Cataclysm и Chaos Meteor при кд Invoke <= 2.2с
- Исправлена мертвая зона разворота Ice Wall на дистанции 540-605 юнитов (H.align_ice_wall теперь сразу возвращается к сближению при отходе цели дальше 535 юнитов вместо подвисания на 0.5-0.85с) и убрана микрозадержка 0.22с при касте Стенки в упор на дистанции 94-109 юнитов

### English
- Fixed Ice Wall being skipped in early-game custom slot combos (e.g. Cold Snap + Ice Wall + Sun Strike before level 6): raised custom-slot approach timeout from 1.65s to 2.65s for low move speed and prevented can_skip_long_inv from skipping Ice Wall straight into Sun Strike, Cataclysm, or Chaos Meteor when Invoke cooldown is <= 2.2s
- Fixed Ice Wall turn deadzone at 540-605u (H.align_ice_wall now immediately resumes approaching whenever the target steps beyond 535u instead of stalling 0.5-0.85s) and removed the 0.22s delay when casting point-blank Ice Wall at 94-109u

## v3.2.31

### Русский
- Исправлена кривая постановка и промахи Ice Wall в стиле передвижения К курсору (а также кружение на месте): ужесточена проверка центрирования стены (pf 155-245 и pr <= 240 вместо 92-275 и 500) и убран преждевременный каст в сторону курсора до реального разворота героя; добавлена поддержка ровной горизонтальной/перпендикулярной стенки на ближней дистанции (до 245 юнитов)
- Исправлено слишком раннее падение Meteor Hammer / Starforge в еще летящего в Tornado врага: в H.record_tornado_flight учтены время поворота, cast point, задержка сети, живая дистанция до цели и скорость убегания; предкаст mh_pre в полете Tornado теперь срабатывает только при коротком подъеме (Quas 1-6) с защитным запасом -0.08с, а на Quas 7-8 берется точный серверный таймер подъема
- Исправлено зависание героя на месте при касте спеллов на границе дальности (когда точка предикта чуть дальше cast_range, а stop_ref брался от большего eff_reach): теперь герой гарантированно дошагивает в реальный cast_range и сразу кастует
- Добавлена защита от мгновенного сбития собственного Ghost Walk в комбо (после Авто-инвиза в конце комбо или ручного Ghost Walk скрипт 1.35с и до отпускания клавиши не бьет и не кастует, при этом повторное нажатие комбо из инвиза по-прежнему позволяет инициировать); Blood Grenade больше не перебивает оупенер и полет Tornado

### English
- Fixed crooked/missed Ice Wall with Move to Cursor and in-place spinning: tightened centered fast-cast check (pf 155-245, pr <= 240 instead of 92-275 and 500) and prevented casting in the cursor walk direction before actually turning to the wall angle; restored clean perpendicular/horizontal Ice Wall at close range (up to 245u)
- Fixed Meteor Hammer / Starforge impacting too early before Tornado lands: H.record_tornado_flight now accounts for turn time, cast point, network latency, live target distance, and flee velocity; Tornado-flight mh_pre now triggers only for short lifts (Quas 1-6) with a -0.08s safety bias while Quas 7-8 uses exact server cyclone_end
- Fixed hero stalling in place at max cast range when predicted aim_pos exceeded cast_range while stop_ref used larger eff_reach: hero now always walks cleanly into cast_range and fires immediately
- Fixed combo immediately breaking freshly cast Ghost Walk (guards combo_ghost_fired and recent 1.35s ghost_cast_at while keeping fresh Combo presses out of invis working); Blood Grenade no longer interrupts Tornado opener or flight

## v3.2.30

### Русский
- Добавлен перенос активного спелла из слота F в слот D по клику на Панели спеллов (Клик для создания) и по биндам Предварительного каста (в режиме подготовки без быстрого каста): если спелл уже находится в слоте F, клик или бинд меняет его местами со слотом D без траты кд Invoke (если уже в D, ничего лишнего не жмется)
- Ручной клик по Панели спеллов и бинды подготовки спелла теперь временно ставят на паузу Авто-предкаст (чтобы он сразу не перебивал выбранный вручную спелл) и сбрасывают активный автофарм; расширена зона клика в расширенном формате Панели спеллов (включая подпись D/F/рецепт)

### English
- Added free F-to-D slot swap when clicking an active slot-F spell on the Spell Bar (Click to Invoke) or pressing Quick Prepare Spell binds (Prepare mode without Quick Cast): re-invokes slot-F spell into slot D without triggering Invoke cooldown (no-op if already in slot D)
- Manual Spell Bar clicks and Quick Prepare Spell binds now pause Auto-Precast briefly so chosen spells are not immediately overwritten, cancel active Ice Wall auto-farm, and expand the Spell Bar click hitbox to include the D/F/recipe sub-label

## v3.2.29

### Русский
- Добавлена интеграция Авто-сфер с Umbrella [v2] Last Hit Helper (настройка Exort при Last Hit Helper, включена по умолчанию): пока активна клавиша ластхита, скрипт сразу ставит и держит три Exort (~50мс), чтобы Last Hit Helper заранее считал полный урон и сферы не мигали туда-сюда
- Приоритет Exort при удержании клавиши Last Hit Helper работает независимо от типа работы сфер и паузы после ручных нажатий (в режиме Toggle пауза после ручного нажатия Q/W/E сохраняется, чтобы не мешать ручному Invoke), при неизученном Exort сферы не трогаются, после отпускания сразу возвращается обычная логика Авто-сфер

### English
- Added Auto Orbs integration with Umbrella [v2] Last Hit Helper (Exort on Last Hit Helper switch, enabled by default): while the Last Hit Helper key is active, the script bursts and holds triple Exort (~50ms) so Last Hit Helper calculates full Exort damage upfront without flickering orbs
- In Hold mode Exort priority bypasses Orb Work Mode and manual pause (in Toggle mode manual Q/W/E presses still pause briefly so manual Invoke is never interrupted); if Exort is not learned orbs are left untouched, and releasing the key immediately restores normal Auto Orbs logic

## v3.2.28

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

## v3.2.27

### Русский
- Исправлена блокировка боевой Ice Wall без Аганима в Динамике (H.can_dyn_spell): убран жесткий потолок дальности 455 юнитов, расширен допуск до 600 юнитов (560 при неинвокнутой стенке, до 820 под Ветрами/Еулом) и обновлен ctx.wall_max_d, чтобы Стенка снова кастовалась в обычном радиусе атаки даже при других готовых спеллах
- Убрана поломка Стенки под Ветра и Еул (удален зацикливающийся забег wall_air_plan вплотную на 200 юнитов): Инвокер больше не мечется под врагом в ожидании приземления и сразу выставляет диагональную Ice Wall по касательной перед падением цели
- Исправлен приоритет боевой Стенки в Динамике и защита от зависания слот-комбо: уже скрафченная Ice Wall не игнорируется до 580-640 юнитов в воздухе и контроле, в свободном Exort-комбо приоритет держится до 480 юнитов, а длинная погоня за убегающим врагом в слот-комбо с Продолжать Динамиком вовремя сбрасывается через 1.65с

### English
- Fixed non-Scepter Ice Wall being blocked in Dynamic (H.can_dyn_spell): removed the crippling 455u range ceiling when ranged spells are ready, raised reach to 600u (560u uninvoked, up to 820u during Tornado/Eul lift), and updated ctx.wall_max_d to match full attack range
- Fixed Tornado / Eul Ice Wall stall by removing the unstable wall_air_plan sidestep: Invoker no longer runs 200u underneath the target waiting for landing and instead casts the fast tangential Ice Wall immediately before landing
- Improved Dynamic Ice Wall priority and slot-to-Dynamic timeout: keeps invoked Ice Wall enabled up to 580u on controlled targets and 640u under Tornado/Eul, keeps close Exort Ice Wall priority up to 480u, and times out chasing an escaping target on a custom slot after 1.65s when Continue With Dynamic is enabled

## v3.2.26

### Русский
- Исправлен случайный разворот Ice Wall под 15-45 градусов при автофарме: полностью убрано докручивание угла мимо синей рамки и промежуточный HoldPosition прямо перед кастом (который позволял автоатаке довернуть героя в ближнего крипа), а проверка угла теперь обязательна при любой попытке каста (dot >= 0.9985)
- Исправлен сдвиг Meteor Hammer / Starforge в один кемп при двух живых кемпах или тумане на втором кемпе: опора перенесена строго на середину Ice Wall (+165 от точки), допустимая подправка сжата до 75 юнитов без потери крипов с любой стороны, а при еще закрытом туманом втором кемпе Хаммер больше не уходит на первый видимый кемп
- Доработан стеночный агр двойных кемпов (включая низ Radiant Safelane и Dire Safelane): расширены реальные допуски накрытия Стенкой (<= 590/104 и <= 595/104 по живым крипам) для пропуска лишнего захода во второй кемп внутри синей разметки
- Убраны лишние обходы вокруг клиффа при подходе к затуманенному кемпу (farm_best_aggro_point): теперь сравниваются все кольца дистанций (320-555) и выбирается ближайшая прямая точка обзора вместо оббегания с обратной стороны горки

### English
- Fixed random 15-45 deg crooked Ice Wall placement in auto-farm: locks direction strictly to the preset blue frame without +-8 deg drift, removes the idle HoldPosition tick right before casting (preventing auto-attack from snapping hero facing toward a melee creep), and enforces angle check on every cast retry (dot >= 0.9985)
- Fixed Meteor Hammer / Starforge drifting onto a single camp when both camps exist or one is in fog: shifts default anchor onto Ice Wall centerline (+165u), clamps dual-camp adjustments to 75u without dropping either camp, and keeps aim dead-center whenever the second camp is fogged and not confirmed empty
- Fixed wall-aggro skip on Radiant and Dire Safelane double camps: tuned wall hit bounds (<= 590/104 and live creep <= 595/104) to skip unnecessary walking into camps already inside the blue Ice Wall frame
- Fixed cliff detours in farm_best_aggro_point: evaluates all range rings (320-555u) globally instead of early-returning an outer ring point on the far side of highground

## v3.2.25

### Русский
- Исправлен выбор центра падения Meteor Hammer / Starforge на двойных спотах: при двух живых кемпах Хаммер больше не уводится в один из кемпов, а бьет строго по середине Ice Wall с упреждением сближения обоих кемпов (для одного оставшегося кемпа сохранено точное наведение по всей дистанции без бросков в пустоту)
- Убран лишний отход с точки ВСТАТЬ после каста Ice Wall перед Хаммером: при активном Meteor Hammer / Starforge герой больше не сбегает в стенку или в сторону до ченнелинга и кастует предмет строго из безопасной позиции спота
- Исправлено центрирование и стеночный агр двойных спотов (включая низ Radiant Safelane): стенка ложится точнее между двумя кемпами без захода в верхний кемп, когда он достается краем Ice Wall
- Убрано ложное забегание и резкий разворот в тумане: пустой кемп больше не засчитывается издалека сквозь деревья с еще закрытым центром, а застрявший подход к обзорной точке быстрее сменяется прямым выходом на кемп

### English
- Fixed Meteor Hammer / Starforge targeting on double camps: when both camps are alive, Hammer stays anchored in the middle of Ice Wall to hit both converging camps instead of drifting onto a single camp (single-camp full-range aiming preserved)
- Stopped stepping off the STAND point after casting Ice Wall when Hammer is ready: skips ranged pull sidestep before Meteor Hammer / Starforge so Invoker channels safely from the stand circle
- Improved double-camp Ice Wall centering and wall-aggro coverage (including Radiant Safelane): shifts the wall evenly across both camps so the second camp is aggroed cleanly without running into its trees
- Fixed running in and out on fogged camps: stops marking a camp empty from behind trees while its center is still fogged, and clears stalled vantage approaches faster

## v3.2.24

### Русский
- Исправлен пропуск агра второго кемпа при автофарме Ice Wall: сброс базовой метки вылета тычки (aggro_launch_base) и проверка цели снаряда больше не засчитывают тычку по первому кемпу как атаку второго кемпа на следующем тике
- Исправлена кривая Стенка и уход с кружка ВСТАТЬ: герой немедленно фиксируется HoldPosition (bypass = true) при завершении поворота или дрифте дальше 30 юнитов во время Инвока, ужесточен возврат к точке, а подбор угла Стенки придерживается разметки в узком секторе +-8 градусов без ложного штрафа ближних крипов
- Исправлен промах Meteor Hammer / Starforge в пустую воду при одном живом кемпе: убран ранний сброс в базовую точку и ограничение смещения 220 юнитами, добавлен поиск лучшего кластера по реальному радиусу падения и пропуск каста без целей
- Ускорено прохождение кемпов в тумане и при боди-агре: снижен порог остановки в тумане, ускорено подтверждение пустого кемпа и добавлено мгновенное распознавание уже сагренных крипов без ожидания лишней тычки

### English
- Fixed skipped aggro on the second camp in Ice Wall auto-farm: snapshotting aggro_launch_base and checking the launched projectile target prevents camp 1's attack projectile from completing camp 2 on the next tick
- Fixed crooked Ice Wall angles and hero drifting past the STAND circle: sends HoldPosition (bypass = true) immediately on turn completion or >30u drift during Invoke, tightens stand re-centering, and keeps angle sweep within +-8 deg around the preset frame without penalizing close melee creeps
- Fixed Meteor Hammer / Starforge landing on empty river ground when only one camp is visible: removed early anchor fallback and the 220u tether, picking the best predicted creep cluster across full cast range and skipping cast if 0 creeps are hit
- Eliminated fog and body-aggro stalls: lowered fog walk stop distance, shortened empty-camp confirmation timers, and immediately marks chasing body-aggroed creeps as pulled without winding up a redundant right-click

## v3.2.23

### Русский
- Точная постановка Ice Wall при автофарме без шага вперед: убран лишний шаг вперед во время разворота (герой крутится строго на месте без сползания со спота), добавлен живой подбор угла Стенки в секторе +-30 градусов по реальным позициям крипов обоих кемпов и ужесточен допуск поворота до 6 градусов с анти-спамом приказов
- Сильно ускорен цикл автофарма кемпов: сразу после вылета тычки по первому кемпу скрипт отменяет бэксвинг моментальной командой на второй кемп или точку фарма, выбирает ближайший к герою оптимальный порядок агра (в том числе если кемп уже в рендже атаки), не тормозит на лишних паузах в тумане, начинает разворот параллельно с Инвоком Стенки, заранее переключает сферы на Exort при подходе к точке и быстрее кидает Meteor Hammer / Starforge по фактическому углу Стенки
- Боевая Стенка (Ice Wall) вдоль пути убегания под Ветра и Еул (wall_air_plan): пока враг подброшен (от 0.35с) и время подхода позволяет, Инвокер заблаговременно смещается сбоку на 200 юнитов и ставит обычную Ice Wall вдоль его траектории бегства вместо поперечной стенки (ближний бой и точечный фикс в упоре сохранены полностью)

### English
- Accurate Ice Wall auto-farm placement without forward stepping: turns strictly in place without drifting off the spot, dynamically sweeps +-30 degrees around the preset angle against live creep positions of both camps (H.farm_wall_best_dir), and tightens turn precision to ~6 deg with anti-spam turn cooldown
- Much faster Ice Wall auto-farm cycle: cancels attack backswing immediately after projectile launch into the next camp attack or stand move, picks shortest-path camp aggro order using Invoker's position, removes redundant fog hold stalls when camp corners are still hidden, turns in parallel while invoking Ice Wall, switches to Exort early during final approach, and speeds up Meteor Hammer / Starforge synced to actual wall angle
- Combat Ice Wall runway alignment during Tornado / Eul's lift (wall_air_plan): when an enemy is airborne (>= 0.35s) and safely reachable without entering enemy danger zones, Invoker sidesteps 200u off the target's escape axis and faces it so non-Scepter Ice Wall lies along the escape path instead of horizontally across it (all point-blank melee fixes preserved)

## v3.2.22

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

## v3.2.21

### Русский
- Убрано вклинивание EMP между Tornado и Meteor Hammer на ближней и средней дистанции: Хаммер теперь резервируется еще во время полета Ветров, EMP не съедает 0.25-0.35с перед началом каста, а в Динамике Хаммер идет через единую логику приоритетов без обхода буферов
- Умные связки Meteor Hammer без срабатывания на голый Cold Snap: Хаммер больше не ченнелится только под Cold Snap при наличии нормального сетапа, зато уверенно кидается в Cold Snap + Ice Wall (с упреждением ползущей цели) и под отталкивание Deafening Blast (с точным предсказанием точки остановки и мгновенным кастом краем)
- Исправлена нулевая секунда после Hex (hex_flight): на самом первом тике сразу после Хекса больше не проскакивают Cold Snap или Forge Spirit перед связкой Shard EMP -> Ice Wall
- Dynamic Sun Strike больше не отменяется после Chaos Meteor + Deafening Blast или в Ice Wall только из-за наличия Eul / Force Staff / BKB у врага: СС стабильно дожимает урон в отбрасывании Бластом, под Стенкой с Метеором и в ближней драке (пропуск остается только для немолчащих и незарученных блинков)

### English
- Fixed EMP squeezing between Tornado and Meteor Hammer at close/mid range: Dynamic now detects ready Hammer during Tornado flight so EMP respects the 0.65-0.90s time buffer instead of stealing 0.25-0.35s before Hammer, and routes Dynamic Hammer through one unified path
- Smarter Meteor Hammer combos without bare Cold Snap triggers: stopped channeling Hammer on Cold Snap alone when better setup is available, while enabling Hammer under Cold Snap + Ice Wall (with movement lead) and Deafening Blast knockback (predicting exact knockback landing spot with immediate edge-cast)
- Added frame-0 Hex tracking (hex_flight): prevents Cold Snap or Forge Spirit from leaking on the single tick between Hex cast and modifier sync before Shard EMP -> Ice Wall
- Dynamic Sun Strike after Chaos Meteor + Deafening Blast + Ice Wall is no longer blocked just because the enemy owns Eul's / Force Staff / BKB: follows through during Blast knockback, Ice Wall + Meteor, and melee engagement (skipping only unsilenced, unrooted mobility abilities)

## v3.2.20

### Русский
- Исправлена постановка обычной Ice Wall в упоре: убран лишний отход назад на дистанции 80-145 юнитов (который разворачивал Инвокера спиной к цели и вызывал задержки и промахи), допуск ближней зоны приведен к реальной геометрии Стенки (pf >= 92), а каст больше не срабатывает посреди разворота
- Уточнена связка Hex + Shard EMP + Ice Wall в Динамике: после Хекса скрипт сразу ставит Shard EMP и сразу следом Ice Wall (не сливая заранее Cold Snap, Meteor и Blast до Стенки и не опуская Стенку вниз после КД EMP)
- Убран зазор на Meteor Hammer после Tornado: EMP больше не влезает перед Хаммером при нехватке запаса времени (требуется запас 0.65-0.90с вместо 0.25с), добавлен ранний старт Хаммера в конце полета Tornado при коротком подбросе и поджат тайминг падения под цели с Eul / BKB

### English
- Fixed point-blank non-Scepter Ice Wall: stopped unnecessary backwards stepout at 80-145u (which turned Invoker away from melee targets and caused delays/misses), aligned near-edge geometry with true Ice Wall reach (pf >= 92), and tightened mid-turn cast gating
- Refined Dynamic Hex + Shard EMP -> Ice Wall sequencing: after Hex, Dynamic immediately casts Shard EMP followed directly by Ice Wall instead of dumping Cold Snap/Meteor/Blast first or dropping Ice Wall priority once EMP goes on cooldown
- Tightened Tornado -> Meteor Hammer timing: stopped EMP from squeezing before Hammer without sufficient time buffer (0.65-0.90s instead of 0.25s), enabled late-flight Hammer pre-channeling for shorter lifts, and tightened landing offset against Eul/BKB owners

## v3.2.19

### Русский
- Панель биндов теперь точно различает режимы Hold и Toggle: удержание (Комбо, Агр, Блокер, Ластхит в Hold, слоты, скиллы и др.) подсвечивается только пока клавиша зажата и не залипает как ВКЛ, переключатели (Билдер, Авто-фарм в Toggle, панели Доджера и Киллстилера, Ластхит v2 в Toggle) показывают реальный статус ВКЛ, а выключенные модули Umbrella скрываются
- Улучшена точность Auto-SS при резком разгоне по прямой (Slardar Sprint, Haste, Phase Boots, Drum active, Silver Edge), а окно подброса Eul's/Wind Waker (eul_flight) теперь ставится строго в радиусе каста с коротким таймаутом 0.35с, чтобы не залипать при подходе издалека или срабатывании Linken's

### English
- Keybinds HUD now accurately distinguishes Hold vs Toggle binds: hold keys (Combo, Aggro, Blocker, Last Hit in Hold mode, slots, spell binds, etc.) highlight strictly while held instead of sticking as ON via CMenuBind:IsToggled(), true toggles (Builder, Auto-Farm in Toggle mode, Dodger/KS panels, Last Hit v2 in Toggle mode) reflect real toggle state, and disabled Umbrella modules are hidden
- Improved Auto-SS lead acceptance during straight-line speed bursts (Slardar Sprint, Haste, Phase Boots, active Drums, Silver Edge), and restricted optimistic Eul/Wind Waker flight tracking (eul_flight) to true cast range with a tight 0.35s expiry so long walks or Linken's procs cannot stall follow-up casts

## v3.2.18

### Русский
- Срочный хотфикс v3.2.17: исправлен критический Lua-краш в update_enemies (tr.ms_boost_end при первом тике врага), из-за которого останавливался OnUpdate и не работали комбо, выбор цели, прекаст и бинды
- Убрана потенциальная ошибка Enum.ButtonCode при включении новой панели биндов (безопасное чтение имен клавиш без pairs по userdata) и уточнен замер базовой скорости цели после сканирования баффов

### English
- Urgent v3.2.17 hotfix: fixed critical Lua error in update_enemies (nil tr.ms_boost_end on an enemy's first tick) that halted OnUpdate and broke combos, target lock, precast, and binds
- Hardened Keybinds HUD key-name lookup against non-table Enum.ButtonCode userdata and moved base move-speed estimation after modifier scanning

## v3.2.17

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

## v3.2.16

### Русский
- EMP и Sun Strike больше не улетают в молоко и под ноги Инвокеру: ограничен максимальный вынос точки EMP от цели (до 360 при ровном беге и 0 по стоящей/контролируемой цели вместо 1000+ за 2.95с), добавлен учет бумеранга Phoenix Icarus Dive и фильтр ровной траектории для Sun Strike, чтобы скиллы не улетали на крипов и в пустоту
- Исправлена работа Ice Wall в Динамик комбо: увеличена рабочая дистанция Стенки (до 460-580 вместо 350-450), Стенка в контроле ставится до Deafening Blast, убрана блокировка уже заинвоченной Стенки и ускорен разворот в align_ice_wall
- Убрана огромная задержка при переключении и переходе в Динамик комбо: защита слота F больше не тратит Invoke впустую на перекладку при долгом КД Invoke (> 1.2с), слот 1-12 быстрее передает эстафету Динамику при КД Invoke, а переключение в бою не стирает таймеры активных скиллов и не фризит кадр записью конфига
- Защита Ethereal Blade и союзного Decrepify от Ветров: Tornado (в комбо и авто-диспеле) больше не сдиспеливает наш или союзный Ethereal Blade / Decrepify с врага и не поднимает цель в неуязвимость под усиление магического урона

### English
- Fixed EMP & Sun Strike flying off-target or onto Invoker/creeps: capped EMP lead offset (max 360u when running, 0u when standing/controlled instead of uncapped 2.95s / 1000u projection), added Phoenix Icarus Dive boomerang handling, and enforced steady-course + 520u cap on combo Sun Strike
- Fixed Ice Wall being ignored or delayed in Dynamic Combo: raised non-Scepter wall reach (460-580u instead of 350-450u), prioritized Ice Wall before Deafening Blast under control, unblocked invoked Ice Wall, and sped up align_ice_wall turn acceptance
- Removed huge delay when switching/transitioning into Dynamic Combo: slot2_swap no longer burns Invoke on an F->D swap when Invoke CD > 1.2s, Slot 1-12 hands off sooner during Invoke CD, and mid-combo slot switches keep active spell timers without blocking the frame on config save
- Protected allied Ethereal Blade & Decrepify from Tornado: combo and auto-dispel Tornado no longer dispels your or an ally's Ethereal Blade / Decrepify off the target

## v3.2.15

### Русский
- Срочный фикс отображения вкладки Invoker Pro: убран LinkHero, из-за которого Umbrella скрывала вкладку скрипта из списка героев при пике Инвокера (верхний слот занят встроенным Invoker)

### English
- Hotfix for missing Invoker Pro menu tab: removed LinkHero which caused Umbrella to hide the script tab from Hero List during Invoker matches because the top slot is already claimed by built-in Invoker

## v3.2.14

### Русский
- Закрепление вкладки Invoker Pro сверху во вкладке Герои: добавлена привязка LinkHero к Инвокеру (интеллект), чтобы скрипт сразу появлялся наверху при пике Инвокера без сброса настроек и биндов
- Точный Meteor Hammer и Starforge после Tornado: во время подброса в ветрах Инвокер подходит в радиус каста и кидает молоток ровно по центру цели, а при экстренном касте издалека убран перелет за край зоны (минимальный запас внутрь круга увеличен с 45 до 180, чтобы враг не мог выбежать)
- Исправлены промахи Sun Strike по стоящим, замедленным и задетым Cold Snap / Ice Wall целям: добавлена жесткая проверка неподвижности перед упреждением, убрано ложное смещение от затухающей скорости и от сорванного Deafening Blast, а Auto-SS по стоящей цели теперь бьет ровно в центр и отменяется, если цель начала бежать до каста

### English
- Pinned Invoker Pro tab at the top of Heroes menu: added LinkHero binding for Invoker (Intellect) so the script surfaces at the top during Invoker matches without resetting configs or binds
- Accurate Meteor Hammer & Starforge after Tornado: Invoker now walks into true cast range during Tornado lift to drop Meteor Hammer dead-center, and emergency edge-casts keep the target at least 180u inside the 400u impact zone instead of grazing the outer edge
- Fixed Sun Strike misses on standing, slowed, Cold Snapped, and post-Blast enemies: enforced stationary check before leading, removed phantom drift from decaying velocity and aborted Deafening Blast, and made Auto-SS lock dead-center on idle targets and cancel if they start moving

## v3.2.13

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

## v3.2.12

### Русский
- Умный тайминг Orchid и Bloodthorn с Tornado: безмолвие до ветров теперь дается только в героев с готовым скиллом-эскейпом, диспелом или неуязвимостью (Storm Spirit, AM, QoP, Puck, Ember, Slark, Jugg, LS и т.п.); в остальных героев (включая Bex & Bogg, даже с Блинком/Еулом/БКБ) сначала летят ветра, а Orchid/Bloodthorn накладывается уже на приземление без потери длительности в воздухе
- Защита от случайного инвока Ghost Walk в Динамик комбо: добавлено чередование сфер в 2+1 рецептах (W-Q-W вместо W-W-Q), безопасный интервал между одинаковыми сферами и обязательная проверка активных сфер перед нажатием Invoke с авто-повтором при потере сферы, а также запрет срабатывания Ghost Walk в конце комбо пока Динамик ждет откат Invoke или тик Метеора/Бласта

### English
- Smart Orchid & Bloodthorn timing with Tornado: pre-Tornado silence is now only cast against heroes with a ready active ability escape, dispel, or spell immunity (Storm Spirit, AM, QoP, Puck, Ember, Slark, Jugg, LS, etc.); against other heroes (including Bex & Bogg, even with Blink/Eul/BKB items), Tornado opens first and Orchid/Bloodthorn lands right after drop so full silence and Soul Burn amp are not wasted mid-air
- Prevented accidental Ghost Walk invokes in Dynamic Combo: interleaved 2+1 orb recipes (e.g. W-Q-W instead of W-W-Q), enforced 1-tick spacing for identical consecutive orbs, added mandatory active-orb verification with retry before pressing Invoke, and blocked mid-Dynamic combo-end Ghost Walk while Invoke CD or active Meteor/Blast is still running

## v3.2.11

### Русский
- Поддержка нового героя Bex & Bogg (Auto-SS и Cataclysm): Cosmic Horrors (Q, оцепенение 2.0-2.5с на 3-4 уровне) добавлен в фильтр союзных умений для автоматического Sun Strike и Cataclysm по 1+ и 2+ целям; 4-секундный ченнел Shriek of Shuggoth (E) вне ульта добавлен в авто-прерывание (Tornado/Cold Snap), Auto-SS и Cataclysm
- Защита от ложных кастов на Engorge, Eldritch Grasp и Madness: жертвы в движущемся Engorge больше не принимаются за стационарный Астрал, авто-СС и Катаклизм ждут окончания выплева и притяжки с W, а Безумие (Madness) не считается стоячим таунтом
- Адаптация против ульта The Howling Mass: ченнел Shriek на ходу внутри ульта игнорируется авто-прерыванием и СС, а Динамик без Аганима не бежит в радиус Engorge ставить бесполезную против 100% резиста к замедлению обычную Стенку

### English
- Full Bex & Bogg support (Auto-SS & Cataclysm): Cosmic Horrors (Q, 2.0-2.5s root at lvl 3-4) added to the ally skill filter for automatic Sun Strike and multi-target Cataclysm; enemy Shriek of Shuggoth (E, 4.0s channel outside ult) added to Auto-Interrupt (Tornado/Cold Snap), Auto-SS, and Cataclysm
- False-cast protection on Engorge, Eldritch Grasp & Madness: moving Engorge victims are no longer misclassified as stationary Astral banish, Auto-SS and Cataclysm pause during Engorge carry, ejection knockback, and W pull, and Madness (+35% MS) is no longer treated as a stationary taunt
- The Howling Mass combat awareness: rolling Shriek inside ult is ignored by channel interrupt/SS, and non-Scepter Dynamic Combo skips walking into Engorge range for melee Ice Wall against 100% slow resistance

## v3.2.10

### Русский
- Ожидание попадания Tornado перед Meteor Hammer / Starforge: Хаммер больше не начинает кастоваться в момент полета ветров до поднятия цели и не уходит в неуязвимость
- Точная Ice Wall в автофарме и захват двойных кемпов: при стане (например, Spirit Breaker) таймеры разворота и шага к точке сбрасываются, разворот перед Стенкой выполняется на месте без забега вперед и без кривого каста, а оценка задевания крипов (и кемпов в тумане) сужена до реального радиуса Стенки
- Надежный Refresher после Auto-Cataclysm и агрессивный Auto-SS: исправлена отмена Refresher из-за задержки наложения КД / Humanizer и ручных кликов движения, добавлен учет ультимативных ченнелов в Катаклизм, а дефолтные тайминги Auto-SS снижены (бег 1.6с, стояние 1.2с)

### English
- Meteor Hammer / Starforge waits for Tornado hit: no longer starts channeling mid-Tornado-flight before lift confirms
- Accurate Auto-Farm Ice Wall & double-camp aggro: resets turn/move timers while stunned, turns in place cleanly without walking forward across the camp, re-checks facing dot before cast, and tightens wall reach estimates (plus fog aggro safety) so dual camps are not missed
- Reliable Auto-Cataclysm Refresher & tuned Auto-SS defaults: fixed Refresher cancellation during Humanizer / CD latency and move-click pauses, included channeled enemy ults in Cataclysm scoring, and tuned default Auto-SS walk (1.6s) / idle (1.2s) timers

## v3.2.9

### Русский
- Очистка списка прерываемых и СС-ченнел скиллов (K.CHANNELS): убраны короткие и спам-способности вроде Powershot у Windranger, Primal Spring, Illuminate, Fortune's End, Impalement и Mana Drain; Tornado, Cold Snap и Auto-SS больше не тратятся впустую на них
- Фильтр Sun Strike для небезопасных ченнелов (K.SS_SKIP_CHANNELS): Auto-SS больше не бьет в Echo Stomp Титана или Solar Guardian ДБ, а также проверяет реальный остаток времени ченнела до приземления СС

### English
- Channel Interrupt & Auto-SS Cleanup (K.CHANNELS): removed short/spam abilities such as Windranger Powershot, Primal Spring, Illuminate, Fortune's End, Impalement, and Mana Drain so Tornado, Cold Snap, and Auto-SS are not wasted on them
- Auto-SS Channel Duration & Safety Filter (K.SS_SKIP_CHANNELS): skipped Echo Stomp and Solar Guardian for Auto-SS and enforced remaining channel duration check before firing Sun Strike

## v3.2.8

### Русский
- Дальние касты без подхода в упор: EMP, Chaos Meteor (с прокаткой), Deafening Blast (волна 1000+), Meteor Hammer / Starforge (край радиуса) и векторная Ice Wall (с Аганимом) теперь клиппуются к дальней кромке каста и не тянут Инвокера пешком в мили-зону из-за упреждения
- Удержание дистанции во время каста и ожидания: при инвоке дальнего скилла, полете Tornado, ожидании циклона или Метеора перед Бластом комбо больше не бежит к цели на дистанцию тычки и не подходит вплотную из-за Keep Distance в move_step
- Оптимальная дистанция обычной Ice Wall: восстановлена нормальная дистанция сближения под Стенку без лишнего захода в упор (435-505 вместо 345)

### English
- True Max-Range Casting (No Point-Blank Walk-In): EMP, Chaos Meteor (roll reach), Deafening Blast (1000+ wave), Meteor Hammer / Starforge (edge reach), and Quas Scepter Ice Wall vectors now clamp to cast range without dragging Invoker into melee on predicted lead
- Hold Range During Invoke, Tornado Flight & Waits: combo no longer marches into 390-555u auto-attack range while invoking ranged spells, waiting for Tornado impact, or timing Cyclone/Meteor follow-ups
- Fixed Normal Ice Wall Spacing & move_step: restored comfortable Ice Wall approach distance (435-505u instead of 345u point-blank) and aligned move_step keep-distance floor with outer attack range

## v3.2.7

### Русский
- Анти-оверкилл Auto Sun Strike: скрипт теперь видит догоняющих союзников с готовым Блинком или прыжком (например, Anti-Mage) и повышенной скоростью бега, а также не тратит глобальный СС по целям на очень низком ХП под активной погоней тиммейтов
- Точность Auto Sun Strike по бегущим и стоячим целям: улучшено упреждение при ровном беге (0.98x времени СС), добавлен якорный контроль отклонения траектории и проверка поворота корпуса от кругового уклонения
- Умные фильтры Auto-SS и настройки по умолчанию: ужесточено окно циклона и требования к контролю против целей с Блинком/БКБ; СС по движению блокируется при готовом эскейпе или БКБ; увеличены пороги ожидания для стабильного бега (2.0с), стояния (1.5с) и пауз на ластхит крипов

### English
- Smarter Auto Sun Strike Anti-Overkill: now detects chasing allies with ready Blink/gap-closers (e.g. Anti-Mage) or speed advantage and holds global Sun Strike on very low-HP targets actively being chased down
- Auto Sun Strike Trajectory & Lead Accuracy: improved straight-runner lead scaling (0.98x delay), added anchored cumulative direction drift detection and hero turn/facing checks to reject subtle curved juking
- Stricter Auto-SS Escape & Default Filters: tightened Cyclone drop timing and disable thresholds against Blink/BKB targets; moving Auto-SS now respects ready escapes/BKB; increased default walk (2.0s), idle (1.5s), and attack-pause thresholds

## v3.2.6

### Русский
- Умный прекаст и защита слотов D/F на 10-14 уровнях: прекаст больше не заменяет готовые скиллы на спеллы в КД, в Динамике соблюдается правильный FIFO-порядок (первый спелл в F, второй в D), а при долгом Invoke (10-14 лвл) комбо сначала тратит готовый спелл в F и не уводит оба слота в КД
- Плавность и Meteor Hammer: удалены дерганые подмены и лишние инвоки из v3.2.5 (в окне ожидания докидываются только уже скрафченные спеллы и не мешают Хаммеру); улучшены края и тайминги каста Meteor Hammer / Starforge в полете Tornado и с дальней границы радиуса
- Точность Ice Wall, отказ от захода в толпу и синхронность Sun Strike: заужены допуски попадания обычной Стенки (без промахов 1х1 на линии), Динамик без Аганима не бежит в гущу файта за Стенкой раньше дальних спеллов, а кольцо на земле и алерты Sun Strike синхронизированы с реальным фактом и готовностью каста

### English
- Smart Precast FIFO & Level 10-14 Slot Protection: preparation no longer overwrites ready D/F spells with on-CD abilities, Dynamic uses optimal FIFO ordering (first cast in F, second in D), and slow-Invoke combos cast ready F spells before invoking
- Snappier Dynamic Flow & Meteor Hammer: removed clunky mid-wait uninvoked swaps from v3.2.5 (wait windows only weave already-invoked D/F spells and never stall Hammer); improved Meteor Hammer / Starforge edge reach and mid-Tornado-flight channeling
- Lane-Accurate Ice Wall & Synced Sun Strike HUD: tightened Ice Wall hit thresholds for reliable 1v1 laning, non-Scepter Dynamic prefers ranged spells over diving into teamfights for Ice Wall, and Sun Strike world timers & lethal badges now strictly match confirmed casts and Auto-SS readiness

## v3.2.5

### Русский
- Защита от захода в Chronosphere и Black Hole: комбо, атака, сближение под дистанцию каста и выравнивание Ice Wall больше не заводят Инвокера пешком в купол Войда или ульту Энигмы и обходят край опасной зоны
- Улучшенная логика Динамика и кнопки Top-Bar SS: кнопка SS сверху теперь ждёт падения цели из Tornado/Eul (повторный клик отменяет); добавлена реализация дальности прокатки Chaos Meteor (700+) и волны Deafening Blast (1000+); повышен приоритет добивания Blast по low-HP; убраны рисковые Sun Strike под конец контроля и пустые Tornado в конце 1х1 комбо; в паузе ожидания Blast/циклона докидываются готовые спеллы; добавлена связка Cold Snap + Tornado против уклонений и после ветров
- Фланговый развод Forged Spirits против клива и AoE: при игре против Kunkka, Sven, Timbersaw, Magnus, Battle Fury и др. форжи разводятся по боковым флангам вокруг цели вдали от оси Инвокера и не сбиваются командой атаки

### English
- Chronosphere & Black Hole walk-in protection: combo movement, attack-chasing, cast-range approach, and Ice Wall alignment no longer walk Invoker into Void Chrono or enemy Black Hole
- Dynamic Combo & Top-Bar SS overhaul: Top-Bar SS clicks wait cleanly for Tornado/Eul drop timers (click again to cancel); long-range Chaos Meteor (700 + roll) and Deafening Blast (1000+ wave) fire without forced walking; Blast prioritizes lethal low-HP kills; removed risky late-control Sun Strikes and pointless end-of-combo Tornadoes; wait windows weave ready fillers; added Cold Snap <-> Tornado sequencing
- Anti-cleave Forged Spirit flanking: against Kunkka, Sven, Timbersaw, Magnus, Battle Fury, and similar cleave/AoE threats, Forged Spirits spread to side flanks away from Invoker's axis without being cancelled by attack orders

## v3.2.4

### Русский
- Комплексная чистка понятности меню без потери настроек: убран дубликат названия Прерывать способности в Авто-сбиве, переименованы неочевидные пункты (Добивать Динамиком после слота 1-12, Визуалы и летал-алерты SS, Приземления только на добивание, Защита от мисклика Ctrl + ЛКМ / Быстрый Alt + ЛКМ) и добавлена 21 подробная подсказка при наведении на ключевые настройки СС, Катаклизма, выбора цели, Hit-and-Run и панелей
- Автоскрытие неиспользуемых биндов слотов: на вкладке Binds теперь показываются только активные слоты по слайдеру Слотов в комбо (лишние скрываются без потери привязок), а заблокированные подпункты предметов и биндов корректно затемняются при выключении
- Оптимизация FPS и чистота кэшей: отключен лишний GPU Render.Blur на мелких плавающих плашках (индикатор D/F над головой и 1-сек тост слота, минус 33% проходов блюра в кадр), исправлено отображение D/F по клавише прекаста во всех режимах и добавлен полный сброс HUD-кэшей между матчами

### English
- Full menu clarity overhaul with 100% config compatibility: resolved duplicate label in Auto Interrupt, clarified ambiguous switches (Continue With Dynamic After Slot, SS Visuals & Lethal Alerts, Landings: Lethal Only, Misclick Guard Ctrl+Click / Quick Alt+Click), and added 21 hover tooltips across Auto Sun Strike, Cataclysm, Target Selection, Hit-and-Run, and Panel Settings
- Clean Binds tab & proper disabled states: unused slot binds above Slot Count are automatically hidden without losing bindings, and item condition / spell bind sub-options now grey out cleanly when disabled
- GPU FPS optimization & inter-match cache hygiene: skipped redundant Render.Blur passes on tiny floating pills (overhead D/F indicator and 1s slot toast, cutting steady-state blur passes by ~33%), fixed overhead D/F visibility while holding Preparation Key in all modes, and cleared all HUD caches on match end

## v3.2.3

### Русский
- Исправлен кривой прогресс-бар перезарядки на иконках Spell Bar и Combo Bar: вместо искривляющейся рамки теперь рисуется ровный аккуратный нижний индикатор КД внутри иконки
- Добавлен новый режим предварительного каста Только слоты (1-12): авто-подготовка работает только когда выбран кастомный слот 1-12, а в Динамике (D) не вмешивается
- Улучшена читаемость меню: Атакующие предметы свернуты в аккуратный выпадающий MultiSelect как остальные списки, Предвар. каст в D переименован в Первый спелл в слот D, а Пауза авто-функций после каста отделена от задержки Автосфер и получила точное описание

### English
- Fixed crooked cooldown progress border on Spell Bar and Combo Bar icons: replaced with a crisp pixel-aligned bottom cooldown bar inside each icon
- Added Custom Slots Only (1-12) mode to Prepare Spells: auto-preparation runs only when a custom slot 1-12 is active and stays hands-off in Dynamic (D)
- Menu clarity polish: collapsed Offensive Items into a compact dropdown MultiSelect matching other item selectors, clarified First Spell in Slot D wording, and cleanly decoupled Manual Cast Auto-Pause from Auto Orbs delay with updated tooltips

## v3.2.2

### Русский
- Исправлен пропуск Авто Sun Strike после перевода камеры: сначала выполняется самоинвок Sun Strike и повторная проверка цели, и только потом двигается камера (нет холостых рывков), случайное движение камеры игроком больше не сбрасывает отложенный выстрел, увеличен таймаут ожидания серверной камеры Humanizer (с автодоводкой при смещении) и добавлен безопасный фоллбек force_minimap при выключенном ограничении SS только в пределах камеры
- Добавлена Кровавая граната (Blood Grenade) в комбо: работает в Динамике (с предиктом перехвата, защитой от броска в воздух под ветрами и без спама нескольких зарядов поверх активного дебаффа), в палитре Combo Builder (ровно 30 иконок в 3 полных ряда), в списке предметов меню, экспорте/импорте конфигов и бейджах Вкл/Выкл в инвентаре

### English
- Fixed Auto Sun Strike moving camera without casting: self-invoke and target re-check now finish before moving the camera (preventing empty camera snaps), accidental player camera nudges before launch no longer cancel the pending shot, Humanizer server camera wait timeout was extended with recenter recovery, and off-bounds casts safely use force_minimap when SS-only-inside-camera is off
- Added Blood Grenade to combos: supported in Dynamic combo (intercept prediction, anti-airborne Tornado guard, and debuff/flight guard so stacked charges are not spammed), Combo Builder palette (completing an exact 3x10 grid), menu offensive items, config import/export, and inventory On/Off badges

## v3.2.1

### Русский
- Исправлена авто-подготовка спеллов (Prepare Spells) в невидимости: сферы Q/W/E и Invoke не сбивают инвиз, поэтому режимы Всегда и Авто (в бою) теперь свободно готовят стартовые спеллы во время Ghost Walk, Shadow Blade, Silver Edge, Glimmer Cape и руны инвиза (при этом Авто-Алакрити, авто-сбив, диспел и прочие активные касты по-прежнему не ломают невидимость)
- Каст Ghost Walk или предмета инвиза больше не держит 6-секундную паузу авто-прекаста от ручного Invoke и не сбрасывает активный запрос подготовки спеллов по клавише

### English
- Fixed Auto Prepare Spells while invisible: Q/W/E orbs and Invoke do not break invisibility, so Always and Auto (Combat) modes now prepare opening spells freely during Ghost Walk, Shadow Blade, Silver Edge, Glimmer Cape, and Invisibility Rune (while Auto-Alacrity, Auto-Interrupt, Auto-Dispel, and other active spell casts remain safely blocked in invis)
- Casting Ghost Walk or an invisibility item no longer holds the 6-second manual Invoke precast pause or clears an active By-Key prepare request

## v3.2.0

### Русский
- Полный визуальный редизайн скрипта под тему Umbrella (Menu.Style + безопасный Render.Blur без артефактов + шрифты MuseoSansEx и иконки FontAwesomeEx) с 4 режимами оформления на выбор: Минимал (строгий плоский без блюра и свечения), Стекло (адаптация под тему меню), Неон (мягкое свечение и градиентные рамки) и Сферы / RGB (переливы энергии Quas/Wex/Exort)
- Новые плавные панели Spell Bar, Combo Bar и Combo Builder: выезжающая ручка перетаскивания, авто-раскрывающаяся строка слотов при наведении, живые индикаторы активных сфер Q/W/E в шапке, компактный вид Динамики без пустых ячеек, пружинная анимация перетаскивания в 2 ряда и корзина удаления при вытаскивании из очереди
- Таймеры перезарядки прямо на иконках превью в Combo Bar (для спеллов и предметов с прогресс-рамкой) + новые мировые круговые таймеры приземления Tornado/циклона, Sun Strike, Chaos Meteor и EMP + единый стиль темы для тоста слота, портретов Auto-SS, бейджей Вкл/Выкл, индикатора D/F и окна Что нового
- Исправлен предварительный каст (Prepare Spells) во время телепортации: Q/W/E и Invoke не сбивают TP, поэтому скрипт теперь корректно готовит стартовые спеллы во время каста TP (как по клавише, так и в авто-режиме)

### English
- Complete visual engine overhaul adapting natively to Umbrella's active theme (Menu.Style + artifact-safe Render.Blur + MuseoSansEx & FontAwesomeEx) with 4 selectable Visual Styles: Minimal (clean flat, zero blur/glow), Glass (theme-adaptive frosted glass), Neon (accent glow & shimmering gradient borders), and Orb Energy / RGB (animated Quas/Wex/Exort energy borders)
- Redesigned Spell Bar, Combo Bar, and Combo Builder with smooth hover drag handle, auto-revealing slot switcher tray, live Q/W/E orb indicators in Combo Bar header, compact Dynamic view with no empty cells, dynamic Builder height at all scales, spring-animated 2-row drag-and-drop queue, and a drag-to-palette Drop to Remove trash zone
- Added live spell & item cooldown timers with radial border sweeps directly on Combo Bar preview icons, compact world radial countdown rings for Tornado/Cyclone landing, Sun Strike, Chaos Meteor, and EMP, and unified theme styling across Switch Toast, Auto-SS portrait pills, inventory On/Off badges, overhead D/F indicator, and the What's New card
- Fixed Spell Preparation during teleportation: Q/W/E orbs and Invoke do not cancel TP channeling, so both By-Key and Auto spell preparation now run cleanly while teleporting

## v3.1.20

### Русский
- Исправлен сброс Фиксированной цели в файте при касте Tornado или Blink: полет Tornado теперь регистрируется сразу в момент каста, а радиус удержания зафиксированной цели больше не схлопывается при уходе ветров/блинка на КД и не перескакивает на стоячего рядом врага
- Исправлено подвисание комбо после смерти цели: при переключении на следующего врага с зажатой кнопкой комбо волна слота и старые флаги (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) сразу сбрасываются, и комбо мгновенно стартует по новой цели без отпускания клавиши
- Исправлен предварительный каст по клавише: добавлен фоллбек для слотов (1-5) при КД спеллов, удержание клавиши прекаста теперь очищает постороннюю очередь инвока и протухшую цель и не стопается об паузу чужих кастов

### English
- Fixed Locked target dropping onto a nearby enemy right after casting Tornado or Blink: Tornado flight is now recorded immediately on cast and locked-target retention range no longer collapses when Tornado/Blink goes on cooldown
- Fixed combo stalling after killing a target while holding the combo key: switching to the next target now resets slot wave state and stale flags (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) immediately so the combo starts cleanly on the new enemy
- Fixed Prepare Spells (By Key) occasionally not firing: added cooldown fallback for custom slots (1-5), holding the prepare key now clears unrelated invoke queues and stale targets, and manual prepare is no longer blocked by external cast yield or humanizer throttling

## v3.1.19

### Русский
- Исправлены бейджи Вкл/Выкл в инвентаре: индикаторы и их клики теперь показываются только когда выбран сам Invoker, и больше не висят поверх инвентаря врагов, союзников, курьера или саммонов
- Исправлено открытие билдера и переключение слотов на мертвом герое (и на паузе): бинд панели билдера и хоткеи смены слотов теперь работают и во время смерти/паузы
- Исправлен каст Авто-Алакрити и авто-функций из инвиза: скрипт учитывает сам инвиз, окно ухода в Ghost Walk / Shadow Blade / Silver Edge / Glimmer / Shadow Amulet и отменяет отложенный авто-инвок (Алакрити, авто-прекаст, авто-сбив и диспел), чтобы не сбивать невидимость

### English
- Fixed HUD inventory On/Off badges lingering on other units: badges and their click hitboxes now render only while your own Invoker is selected, never over enemy, ally, courier, or summon inventories
- Fixed Combo Builder hotkey and slot-switch hotkeys while dead or paused: UI hotkeys now run before alive/pause checks so you can open the Builder and switch slots while dead or paused
- Fixed Auto-Alacrity and auto-utilities casting out of invisibility: added full invis/fade detection (Ghost Walk, Shadow Blade, Silver Edge, Glimmer Cape, Shadow Amulet, Rune) and abort-on-invis for queued auto-invokes (Auto-Alacrity, Auto-Precast, Auto-Interrupt, Auto-Dispel) so invisibility is never broken

## v3.1.18

### Русский
- Защита комбо от каскадных промахов после промаха или пропуска Tornado: в Динамическом комбо и слотах с таймингом ветров скрипт больше не сливает вслепую Chaos Meteor, Sun Strike, Cataclysm и EMP в бегущую или ушедшую в туман цель без контроля сразу после промаха/пропуска ветров, а сначала добирает контроль (Cold Snap, Ice Wall, предметы) или переключается с ушедшей в туман цели на видимого врага
- Точнее предикт Tornado и защита от срыва траектории: скорость врага сразу обнуляется при остановке/атаке/касте вместо фантомной инерции, ограничен максимальный вынос перехвата (включая Charge of Darkness и резкие развороты), а смещение Multi-Target AoE для Tornado уменьшено с 48% до 30% радиуса, чтобы не стаскивать ветра с основной цели
- Каст Meteor Hammer и Starforge по краю радиуса взрыва (400 + бонус AoE): если цель в ветрах или контроле стоит дальше дальности каста (600), но достает краем круга до ~910 юнитов, предмет ставится мгновенно на максимальной дистанции каста без лишней пробежки в упор

### English
- Anti-whiff guard after Tornado miss or Smart-Tornado skip: Dynamic combo and timed custom slots no longer blindly dump Chaos Meteor, Sun Strike, Cataclysm, or EMP onto an uncontrolled moving/fogged target right after Tornado misses or gets skipped; instead they re-establish control (Cold Snap, Ice Wall, items) or unlock off a missed fogged target onto visible enemies
- Cleaner Tornado prediction & AoE aim: enemy velocity zeroes immediately on stop/attack/channel instead of carrying stale inertia, intercept lead distance is capped (including against high-speed charges and sudden stops), and Tornado Multi-Target AoE shift is tightened from 48% to 30% so it never pulls Tornado off the primary target
- Meteor Hammer & Starforge edge-casting: uses the 400 impact radius (+ AoE bonuses) to cast immediately at max cast range toward a lifted/controlled target up to ~910 range instead of walking into 600 range first

## v3.1.17

### Русский
- Исправлен Авто Sun Strike по TP в тумане без вижена без урезания Rage: убран слепой нелетальный спам по фулл-ХП врагам с базы на вышки без вижена (включая пресет Rage и выключенную галку летального урона), при этом сохранены летальные рейдж-снайпы по свежему треку лоу-ХП врага в тумане (при включенной опции SS в старт TP), летальные снайпы фонтана и нелетальные удары по видимым TP

### English
- Fixed blind Auto Sun Strike spam on unseen base-to-tower TPs without nerfing Rage: blocked non-lethal/blind casts on fogged lane towers and TPs from the enemy base (even with Lethal Only off or in Rage preset), while preserving lethal fog-TP snipes on recently tracked low-HP targets (when Fog TP is enabled), lethal fountain snipes, and non-lethal casts on visible TPs

## v3.1.16

### Русский
- Исправлен Авто Sun Strike по телепортам без вижена: скрипт больше никогда не кидает Sun Strike в прилеты TP на вышки в тумане войны (в том числе при выключенной опции летального урона или в пресете Rage) и всегда игнорирует TP врагов с базы/фонтана

### English
- Fixed Auto Sun Strike firing on unseen lane TPs: the script now never casts Sun Strike onto fogged lane/tower TP landings without vision (even with Lethal Only off or in the Rage preset), always skips TPs originating from the enemy base/fountain, and requires lethal damage for fountain TP snipes

## v3.1.15

### Русский
- Учтен Mana Shield Медузы в расчете эффективного HP: Авто Sun Strike, HUD-индикатор летальности, трекер TP в тумане и Динамическое комбо больше не считают Медузу с маной ваншотной целью по ее низкому HP

### English
- Accounted for Medusa's Mana Shield in effective HP calculations: Auto Sun Strike, lethality HUD, fog TP tracking, and Dynamic combo no longer treat a Medusa with mana as lethal based on her raw low HP

## v3.1.14

### Русский
- Уточнена логика EMP против Хускара и целей без маны: в слотовых комбо EMP всегда кастуется как задано в слоте, а в Динамическом комбо при тимфайте рядом с врагами с маной EMP кастуется и наводится прямо на врагов с маной в радиусе взрыва (в соло-Хускара в динамике по-прежнему не тратится)

### English
- Refined EMP vs Huskar / manaless targets: Custom combo slots now always cast EMP as configured, while Dynamic combo casts EMP during teamfights when mana-using enemies are nearby and aims EMP directly onto those mana targets/clusters (still never wastes EMP on solo Huskar in Dynamic)

## v3.1.13

### Русский
- Исправлен каст EMP в Хускара и цели без маны: Динамическое комбо, слотовые комбо, Smart Precast, оценка урона и каст готовых спеллов из D/F больше не тратят EMP на Хускара и цели с нулевой маной (даже с высоким Wex или Shard), если рядом в радиусе EMP нет других врагов с маной

### English
- Fixed casting EMP on Huskar and manaless/zero-mana targets: Dynamic combo, custom slots, Smart Precast, damage estimation, and cast-crafted fallback no longer waste EMP on Huskar or 0-mana targets (even with high Wex or Aghanim's Shard) unless another nearby enemy hero in EMP AoE has mana

## v3.1.12

### Русский
- Исправлен пропуск Авто Sun Strike после перевода камеры и самоинвока: убрана ошибочная отмена каста по целям в циклоне, астрале, Disruption, Аегисе, TP в тумане войны и под BKB (чистый урон пробивает невосприимчивость к эффектам), убран сброс выстрела при занятом серверном тике авто-ордеров и улучшено ожидание синхронизации серверной камеры перед кастом
- Исправлена ошибка записи при автообновлении (в том числе на Windows с кириллицей в имени пользователя и при блокировке .tmp/.backup/переименования): добавлен автоматический переход на относительный путь scripts/ и резервная прямая запись файла с побайтовой проверкой и откатом

### English
- Fixed Auto Sun Strike cancelling after camera movement or self-invoke: removed false target invalidation on cyclones, Astral/Disruption, Aegis, fog TPs, and Debuff/Magic Immunity (Sun Strike Pure damage pierces BKB), stopped same-tick auto-order throttling from aborting a pending camera shot, and improved server camera bounds waiting before firing
- Fixed Auto-Update write error (including Cyrillic Windows usernames and restricted .tmp/.backup/rename environments): added automatic relative scripts/ path fallback, best-effort backups, and direct write fallback with byte-for-byte verification and rollback

## v3.1.11

### Русский
- Исправлена просадка FPS при открытом окне обновления и списка изменений (Что нового): перенос строк и замеры текста всей истории версий теперь кэшируются 1 раз при открытии окна вместо пересчета на каждом кадре, не сбрасывают общий кэш размеров текста HUD, а рендер переведен на легкую отрисовку без тяжелого GPU Blur/Shadow и с мгновенным отсечением невидимых строк при прокрутке

### English
- Fixed FPS drop while the Update / What's New panel is open: word wrapping and text layout across the full version history are now cached once on open instead of running thousands of Render.TextSize calls per frame and thrashing the shared HUD text-size cache; replaced heavy per-frame Render.Blur/Shadow passes with lightweight rendering and early viewport culling while scrolling

## v3.1.10

### Русский
- Защита от дубликатов скрипта при загрузке: если в папке scripts лежат несколько копий invoker_pro*.lua (например после ручной загрузки с GitHub или синхронизации нового лаунчера Umbrella), запускается только одна самая свежая версия без дублирования меню и потери FPS
- Автоматическая очистка копий и умный апдейтер: скрипт безопасно сводит дубликаты в единый invoker_pro.lua после проверки целостности файла (другие скрипты не затрагиваются), а автообновление корректно обновляет переименованные копии и чистит старые дубликаты перед перезагрузкой
- Статус автообновления и сохранение состояния: в режиме Выкл больше не показывается ложная подпись (последняя) без проверки GitHub, а флаги окна Что нового и пропуска версии переведены на надежное хранилище db

### English
- Duplicate script load guard: when multiple invoker_pro*.lua copies exist in scripts/ (e.g. from manual browser downloads or Umbrella launcher sync), only the single newest version runs with zero menu duplication or FPS loss
- Safe duplicate consolidation & smarter auto-updater: automatically consolidates verified Better Invoker copies into invoker_pro.lua after byte-for-byte validation (never touching unrelated scripts), and auto-update now handles renamed/numbered files and cleans old copies before reload
- Accurate updater status & persistence: stops displaying a misleading (latest) label when Auto Update is Off or unchecked, and migrates updater state (post-update card and skipped version) to Umbrella's persistent db store

## v3.1.9

### Русский
- Синхронизация фонового OnUpdate с тиком сервера Dota 2 (30 Гц): тяжелые проверки врагов, Авто-SS и фоновых помощников больше не гоняются вхолостую по 3-8 раз на один и тот же серверный тик, при этом бинды, активное комбо, Invoke и Cast Guard остаются на полной частоте кадров без задержек
- Ускорение авто-прерывания, нейтральных сейвов и трекера врагов: в Auto Interrupt проверка союзных ульт теперь идет только при реальном TP/ченнеле врага, в нейтральных сейвах кэшируется наличие активной защитной нейтралки до скана героев, убраны лишние аллокации таблиц в enemy_hp_mem и расширен запас радиуса ss_split_count (195 -> 240) для перепадов высот
- Облегчение OnDraw и HUD-панелей: вдвое меньше треугольников и проекций WorldToScreen в визуализаторе двойных кемпов, O(1) поиск способностей и кэш смещения HP-бара над головой, кэш кулдаунов панели спеллов (0.05с) и бейджей инвентаря (0.08с с мгновенным обновлением по клику/смене слота)

### English
- Synced background OnUpdate loops with Dota 2's 30 Hz server tick: enemy tracking, Auto-SS, and background assists no longer run redundantly 3-8x on the same server tick, while keybinds, active combos, Invoke, and Cast Guard remain at full frame rate with zero added latency
- Faster Auto-Interrupt, neutral saves & enemy tracker: Auto-Interrupt now checks ally teamfight locks only when an enemy is actually channeling/TPing, neutral saves cache owned defensive neutrals before scanning heroes, enemy_hp_mem updates in place with less GC churn, and ss_split_count widens its InRadius pre-filter (195 -> 240) for cliff elevation safety
- Lighter OnDraw & HUD panels: halved WorldToScreen projections and triangles in the Double-Camp Visualizer, O(1) ability-to-spell lookup and cached overhead HP-bar offset, 0.05s spell bar cooldown cache, and 0.08s inventory badge cache with instant invalidation on click or inventory change

## v3.1.8

### Русский
- Оптимизация FPS в Авто Sun Strike: кэширование позиций фонтанов 1 раз за матч, перевод подсчета сплита урона (ss_split_count) с полного NPCs.GetAll() на локальный NPCs.InRadius, ранний выход по контролю и летальному урону до тяжелых проверок сетки и союзников, фильтрация Рошана/Торментора по флагам
- Оптимизация FPS в визуалах и рендере: кэширование расчетов ассистента Sun Strike (индикатор HP и круг предикта) на 0.08с с отключением тяжелого поиска пути GridNav.BuildPath в OnDraw, отсечение внеэкранных колец и кемпов до проекции WorldToScreen, кэширование всех Render.TextSize и редкий опрос Panorama HUD
- Оптимизация OnUpdate и частиц: ленивый разбор модификаторов врагов без лишних вызовов API на пассивных баффах, пропуск скана Spirit Bear при отсутствии вражеского Lone Druid, кэш способностей врагов, перевод проверки блинка PA/Riki/Marci на NPCs.InRadius, ускорение кэша строений/саммонов и мгновенный выход колбэков частиц без FFI

### English
- Auto Sun Strike FPS optimization: caches fountain coordinates once per match, replaces full-map NPCs.GetAll() in ss_split_count with local NPCs.InRadius, short-circuits control and moving lethal branches before split/overkill/pathing work, and filters Roshan/Tormentor via native unit flags
- Visuals & render FPS optimization: caches Sun Strike visual assistant math (HP badge & prediction ring) at 0.08s and disables heavy GridNav.BuildPath detours during OnDraw, culls off-screen rings and farm spots before WorldToScreen projection, caches all Render.TextSize calls, and relaxes Panorama HUD rect polling
- OnUpdate & particle callback optimization: lazy modifier ability/caster resolution skipping passive buffs, skips Spirit Bear map scans when no enemy Lone Druid is present, caches enemy Counterspell/Teleportation ability lookups, switches PA/Riki/Marci blink target scan to NPCs.InRadius, speeds up structure/summon scans, and adds zero-FFI fast exits to particle callbacks

## v3.1.7

### Русский
- Авто-SS при своем телепорте: усилена проверка канала/TP (modifier_teleporting), сбрасываются отложенный и камерный авто Sun Strike при запуске TP и отменена стрельба по устаревшей точке после окончания телепорта
- Атос/Глейпнир и комбо-слоты: в фиксированных слотах Tornado больше не поднимает цель в полете или под рутом Атоса/Глейпнира, а в умных предметах Атос не перебивает Tornado только из-за диспела у врага
- Слот 9 (Tornado -> EMP -> SS -> Meteor): ускорен вылет EMP под приземление Tornado в таймингах и убран пропуск Chaos Meteor на длинном КД Invoke посреди уже запущенного комбо
- Автофарм и инвиз: расширен допуск позиции при блоке крипами перед стенкой (без вечной дергатни), а также убрана лишняя блокировка предкаста и задержка комбо сразу после ручного Ghost Walk

### English
- Auto-SS during Teleport: detects modifier_teleporting in channel checks, aborts queued/camera Auto Sun Strike on manual TP cast, and drops stale shots after teleporting
- Atos/Gleipnir & combo slots: fixed combo slots no longer lift targets already rooted or during Atos flight, and smart items no longer pre-cast Atos before Tornado solely for enemy dispels
- Slot 9 (Tornado -> EMP -> SS -> Meteor): allows EMP to pre-cast cleanly at the end of Tornado flight without stalling and stops skipping Chaos Meteor mid-combo on long Invoke cooldown
- Auto-Farm & invisibility: relaxes stand arrival tolerance when creeps block the farm spot (stopping move jitter), drops obsolete non-Ghost-Walk precast lock, and clears manual cast yield immediately on combo press

## v3.1.6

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

## v3.1.5

### Русский
- Динамик (уровень 13+, Tornado + Meteor): скрипт больше не заинвокивает EMP на длинном КД Invoke (> 2.2с) во время полета/подъема Tornado, не проваливается в наземный фоллбек и не тратит Invoke на EMP перед Deafening Blast после Chaos Meteor
- Очередь Invoke и трекеры комбо: защита от дублирующего инвока и перехвата авто-SS во время комбо/ручного инвока, проверка слота D при отказе по КД (C04), обработка отказа очереди (on_fail), точная оценка числа орбов в авто-прерывании (C03), подтверждение канала Meteor Hammer/Starforge и реальной позиции Tornado
- Блинк, состояние и интерфейс: проверка проходимости/дистанции блинка и защита от прыжка в толпу на низком HP; в режиме 'Умный в комбо' Tornado и слотовые касты в радиусе не вызывают лишний Blink; чистый сброс состояний при смерти/выключении (C15), ревизии хранилища слотов и проверка записи (D02/D05), защита драга и перехвата стрелок (D06/D07)
- Авто Sun Strike, Катаклизм и автообновление: для авто-SS корректный возврат камеры при отмене каста; для Катаклизма повторная проверка живых целей перед Refresher и учет КД Invoke перед ожиданием волны (Катаклизм камеру не двигает); запрет отката обновлений на ветку main

### English
- Dynamic (Level 13+ Tornado + Meteor): stopped invoking uninvoked EMP on long Invoke cooldown (> 2.2s) during Tornado flight/lift, blocked fallthrough into ground combos, and saved Invoke for Deafening Blast after Chaos Meteor
- Invoke queue & cast tracking: coalesces duplicate invokes, prevents auto-SS from hijacking active combo/manual invokes, checks strict D-slot requirement on cooldown (C04), adds on_fail handling, aligns Auto-Interrupt invoke estimate with actual orb presses (C03), and verifies Hammer channel + sent Tornado pos
- Blink, state cleanup & UI: validates Blink destination traversability/range and guards low-HP dives; 'Smart in Combo' Blink mode skips unnecessary Blink for in-range Tornado/slot spells; cleans queued/cast states on death/disable (C15), orders slot storage by revision with write checks (D02/D05), and guards builder drag/key capture (D06/D07)
- Auto Sun Strike, Cataclysm & auto-updater: cleans up and restores Auto-SS camera on aborted casts; re-verifies live targets before Refresher Cataclysm and gates future wave wait by Invoke readiness (Cataclysm never moves camera); removes main branch fallback from updates

## v3.1.4

### Русский
- Сбитие Линки: убраны предметы, которые не сбивают Linken's Sphere в Dota 2 (Urn of Shadows, Spirit Vessel, Essence Distiller, Psychic Headband, Crippling Crossbow, Brick)
- Стабильность между матчами и точность трекеров: добавлен сброс manual_cast_yield_until при новом матче, исправлено засчитывание попаданий Sun Strike в OnEntityHurt (проверка способности и окна удара), сохранение цели в pending_cast, возврат статуса cast_ss_or_cata, обновление фильтров SS после импорта и быстрый каст Ice Wall с Аганимом
- Автообновление: улучшена безопасная запись файла с проверкой бэкапа и содержимого, защита от наложения сетевых запросов и строгое сравнение версий
- Динамик (Tornado + Sun Strike): заинвоканное Tornado после Cold Snap больше не пропускается при включённом касте созданных спеллов; исправлено упреждение Sun Strike под Deafening Blast с Shard EMP и Scepter Ice Wall
- Позиционка, сферы и переходы: Инвокер больше не подбегает вплотную в центр Tornado (в том числе при выключенном Hit & Run) и не заходит на 200u при постановке Ice Wall; в Авто-переключение сфер добавлен ползунок 'Задержка после ордера пользователя' с надёжным распознаванием ручных Q/W/E/Invoke и предметов; улучшен переход со слотов комбо в Динамик при длинном КД Invoke
- Автофарм двойных кемпов Ice Wall: герой больше не заходит в упор (160u) к нижним и закрытым деревьями кемпам при аггре; Meteor Hammer/Starforge дожидается схода обоих сагренных кемпов и точнее подбирает точку удара; убрана зацикленная перебежка turn_wall при подталкивании крипами, добавлено подтверждение старта канала Hammer (M09), учёт step_wall_wait_mh (M11) и перенос пересчёта точек из OnDraw в OnUpdate (M10)

### English
- Break Linken's Sphere: removed items that do not trigger Linken's Sphere in Dota 2 (Urn of Shadows, Spirit Vessel, Essence Distiller, Psychic Headband, Crippling Crossbow, Brick)
- Match reset & tracker fixes: reset manual_cast_yield_until between matches, fixed Sun Strike hit detection in OnEntityHurt (ability check + impact window), preserved cast target in pending_cast, accurate cast_ss_or_cata return value, SS filter refresh after import, and Scepter quick Ice Wall targeting
- Auto-updater: safer file write with verified backup and content checks, request generation guard against overlapping callbacks, and strict tuple version comparison
- Dynamic (Tornado + Sun Strike): crafted Tornado after Cold Snap is no longer skipped when casting ready/crafted spells; fixed Sun Strike prediction under Deafening Blast with Shard EMP and Quas Scepter Ice Wall
- Positioning, Orbs & Transitions: Invoker no longer walks into Tornado center (including with Hit & Run off) or steps to 200u during Ice Wall alignment; added 'Delay After User Order' slider inside Auto Orbs with reliable manual Q/W/E/Invoke/item detection; smoother fixed-slot to Dynamic handoff when Invoke is on long cooldown
- Double-Camp Ice Wall Auto-Farm: stopped walking point-blank (160u) into foggy or tree-occluded camps when aggroing; Meteor Hammer/Starforge waits for both pulled camps to converge with improved two-camp aim; fixed turn_wall creep-push bounce loop, added Hammer channel start confirmation (M09), honored step_wall_wait_mh (M11), and moved spot rebuild out of OnDraw into OnUpdate (M10)

## v3.1.3

### Русский
- Быстрые слоты (Cataclysm / Meteor / Blast / Refresher): убраны искусственные ожидания взрыва Sun Strike/Cataclysm перед Deafening Blast и конца отталкивания Blast перед Cataclysm, чтобы 11-12 слоты и Refresher-прокаст вылетали с максимальной скоростью
- Динамик: возвращён приоритет анти-блинк Cold Snap против героев с мобильностью/Блинком и добавлен мгновенный добор Sun Strike с упреждением прямо под отталкивание от Deafening Blast (включая связку через Refresher)

### English
- Fast combo slots (Cataclysm / Meteor / Blast / Refresher): removed artificial delays holding Deafening Blast for Sun Strike/Cataclysm or holding Cataclysm after Blast knockback, restoring full-speed Slot 11/12 and Refresher burst
- Dynamic: restored anti-blink Cold Snap priority against mobility/blink heroes and added instant predicted Sun Strike follow-up during Deafening Blast knockback (including after Refresher)

## v3.1.2

### Русский
- Исправлен конфликт Sun Strike / Cataclysm и Deafening Blast: Blast больше не выталкивает врага из активного луча СС/Катаклизма (выжидает взрыв и отталкивает сразу после урона, в том числе по героям с блинком вроде Anti-Mage)
- Исправлена работа настройки 'Кастовать, если создано' в Динамике: уже заинвоканный Tornado больше не игнорируется против героев с мобильностью (Anti-Mage, QoP и др.), если Cold Snap не находится в слотах

### English
- Fixed Sun Strike / Cataclysm + Deafening Blast conflict: Blast now waits for an active Sun Strike or Cataclysm beam to detonate before knocking the target back (even against blink heroes like Anti-Mage)
- Fixed 'Use Ready Spells First' in Dynamic: an already-invoked Tornado is no longer skipped against mobility heroes (Anti-Mage, QoP, etc.) when Cold Snap is not already in D/F

## v3.1.1

### Русский
- Динамик и пинг (60мс+): исправлена синхронизация свапа слотов D/F, защита готовых спеллов в D, уважение ручных кастов во время комбо и стабильный набор сфер без случайного прожатия Ghost Walk посреди боя
- Tornado + EMP + Sun Strike: убран конфликт автокаста наземного SS вместо подъёма в Tornado, и скрипт теперь корректно успевает вставлять EMP перед Sun Strike при достаточном времени полёта/подъёма
- Защита от прыжка в упор (PA / Riki / Marci): учитывается наличие цели для блинка при проверке эскейпа; при нападении вплотную в приоритете Tornado/Blast вместо Ice Wall, а анти-инициация в первую очередь жмёт уже готовые спеллы
- Meteor Hammer в комбо: убран пропуск в Динамике, предмет кастуется строго по приоритету в Tornado, контроль и Cold Snap (включая ранние уровни Quas)
- Плавность комбо и визуал: убрано двойное упреждение Sun Strike по пингу, мгновенный Cold Snap после Tornado без лишней паузы, отложена авто-Shiva до приземления, добавлен значок '2x' и двойной луч для Cataclysm в стиле Immortal, а также расширена кнопка умных предметов в конструкторе

### English
- Dynamic Invoke & 60ms+ Ping Sync: fixed slot-swap loops, protected already-ready spells in slot D, yields to manual casts during combo, and invokes exact orb recipes to eliminate accidental mid-fight Ghost Walk invokes
- Tornado + EMP + Sun Strike Flow: prevented raw ground Sun Strike from overriding a Tornado opener and reliably weaves EMP before Sun Strike when lift timing allows
- Isolated Melee Blink Defense (PA / Riki / Marci): checks for valid blink targets before treating unit-target blinks as escapes, prioritizes Tornado/Blast over close-range Ice Wall, and fires ready invoked spells first in Anti-Initiation
- Meteor Hammer Priority: removed the accidental skip filter in Dynamic so Meteor Hammer follows item priority and channels cleanly into Tornado, hard control, or Cold Snap
- Combo Polish & Visuals: removed ping double-lead on Sun Strike, instant Cold Snap on Tornado landing, deferred auto-Shiva past Tornado lift, added dual-beam '2x' Immortal badge for Cataclysm, and widened Smart Items button in Builder

## v3.1.0

### Русский
- Умная защита 2-го слота (F) и 2-шаговый подъём в Динамике: скрипт больше не перезаписывает готовый Метеор, SS, Cataclysm или EMP при вызове сетапа - либо сразу даёт готовый спелл, либо перекладывает его в D с нулевым КД Invoke и поднимает цель в Tornado
- Визуальный ассистент Sun Strike и летал-уведомления (шестерёнка у визуалов SS): бейдж летала / остатка HP над врагом, круг предикта на земле (Сплошной / Свечение / Пунктир) и кликабельные уведомления о летале с лимитом по минуте матча - работают даже с выключенным Авто-SS для легитной игры
- Защита от лишнего перепризыва Forged Spirit в Динамике: учитывает реальный максимум духов от Q/E (1/2/3) и не тратит Invoke, если все духи уже живы рядом с боем (в пределах 1000)
- Тонкий порядок предметов в Условиях: настройка 'Юзать до Tornado' и опция 'Рут поверх Hex' для накидывания Atos/Gleipnir в хекс
- Раздельная подстройка тайминга для Авто Sun Strike и Авто Cataclysm (-0.35s .. +0.15s) и переключатель классических / Immortal иконок в панелях

### English
- Dynamic Slot-2 (F) Protection & 2-Step Tornado Lift Plan: stops overwriting a ready Meteor, SS, Cataclysm, or EMP when invoking setup - either casts the ready slot first or free-swaps it to D (0s Invoke CD) before lifting into Tornado
- Sun Strike Visual Assistant & Lethal Alerts (gear on SS Visuals): enemy HP-bar lethal/remaining-HP badge, ground prediction ring (Solid / Glow / Dotted), and clickable lethal alerts with local chat option and match-minute cutoff - works even with Auto-SS off for Legit play
- Smart Forged Spirit respawn guard in Dynamic: checks live Q/E spirit cap (1/2/3) and skips wasting Invoke when max spirits are already alive within 1000u of the fight
- Granular Item Ordering in Item Conditions: added 'Use Before Tornado' item list and 'Use Root in Hex' toggle
- Separate Timing Offset sliders for Auto Sun Strike and Auto Cataclysm (-0.35s .. +0.15s), plus a Classic / Immortal spell icon style switch for HUD panels

## v3.0.11

### Русский
- Исправлен Hit & Run в комбо: скрипт больше не спамит приказом атаки каждые 0.16с прямо посреди замаха (особенно заметно на ранних уровнях и под замедлением скорости атаки вроде Dual Breath Джакиро) и не сбивает замах сменой цели или шагом, плюс корректно двигается при обезоруживании

### English
- Fixed Hit & Run in combos: stops re-sending attack orders every 0.16s mid-windup (especially noticeable at low Attack Speed or under slows like Jakiro's Dual Breath), prevents movement/target switches from canceling an active swing before projectile launch, and moves cleanly while disarmed

## v3.0.10

### Русский
- Улучшен Chaos Meteor в Динамике и расчёт его траектории: скрипт больше не сливает Метеор в спину убегающему без контроля врагу, если тот по скорости выйдет из зоны падения, а при достижимой цели кидает без лишней оттяжки назад
- Исправлен ранний геймплей без Wex (W = 0): улучшен захват цели под дальность Cold Snap и Sun Strike, в Динамике на дистанции больше не навязывается подход вплотную ради Ice Wall раньше Cold Snap/Sun Strike, а Sun Strike теперь корректно летит под Cold Snap при активных тычках или Форжах

### English
- Improved Chaos Meteor in Dynamic mode and landing prediction: stops wasting Meteor on uncontrolled enemies running away faster than it can catch, and removes backwards pull-back when a fleeing target is still reachable
- Fixed early gameplay without Wex (W = 0): improved target acquisition range for Cold Snap and Sun Strike, stopped Dynamic from forcing melee Ice Wall before ranged Cold Snap/Sun Strike, and allowed Sun Strike on Cold-Snapped targets under active right-click or Forged Spirit pressure

## v3.0.9

### Русский
- Во вкладке Configs добавлена кнопка «Переименовать выбранный» для обоих списков: переименовывает любой ваш конфиг слотов (IVP1) и полный конфиг (IVP2, включая My Backup) без перезаписи текущих настроек

### English
- Added a Rename selected button to both columns in the Configs tab: rename any saved Combo Slots config (IVP1) or Full Script config (IVP2, including My Backup) directly in the list without applying it

## v3.0.8

### Русский
- Добавлена отдельная вкладка Configs: слева конфиги слотов комбо (IVP1), справа полные конфиги всего скрипта (IVP2) с переносом всех настроек и опцией включения слотов 1-12
- Добавлены три встроенных профиля: Standard, Legit (плавный человечный каст и Sun Strike только в пределах камеры без резких снапов) и Rage (максимальный автокаст, стил Рошана/Торментора и автозащита)
- Настройки текущих пользователей при обновлении не сбрасываются; при наличии кастомных настроек автоматически создаётся профиль My Backup, а бинды клавиш и автообновление никогда не перезаписываются

### English
- Added a dedicated Configs tab: Combo Slots (IVP1) on the left and Full Script Configs (IVP2) on the right to export and import all script settings with an optional Include Combo Slots (1-12) toggle
- Added three built-in profiles: Standard, Legit (smooth cadence and camera-gated Sun Strike without sudden camera jumps), and Rage (maximum automation, objective steals, and auto defense)
- Existing user settings stay untouched on update; if custom settings are detected, a My Backup profile is auto-saved, and keybinds plus auto-update mode are never overwritten

## v3.0.7

### Русский
- В Auto Usage появился живой Фильтр скиллов для Авто Sun Strike и Cataclysm: отдельные списки союзных сетапов и вражеских ченнелингов с иконками скиллов из текущего матча (настройки сохраняются между играми)
- Сетка Шамана, Телекинез Рубика и Ремнант Войд Спирита больше не тратят Sun Strike по фулл-ХП в обход режима Условие по контролю

### English
- Added a live Skill Filter in Auto Usage for Auto Sun Strike and Cataclysm: separate lists of ally setups and enemy channelings showing only abilities in your current match (saved across games)
- Shaman Shackles, Rubick Telekinesis, and Void Spirit Remnant no longer bypass Control Condition to fire Sun Strike on full-HP targets

## v3.0.6

### Русский
- В Комбо по курсору теперь работает Cataclysm: если он стоит в выбранном слоте, кастуется по очереди (с таймингом под падение из Tornado), а в Динамике включается сам при 2+ врагах рядом с курсором или тимфайте на карте

### English
- Cataclysm now works in Combo-to-Cursor mode: casts on schedule when placed in your combo slot (timed to Tornado landing), and triggers smartly in Dynamic when 2+ enemies are near the cursor or a teamfight is happening

## v3.0.5

### Русский
- В Комбо по курсору теперь работает Cold Snap: автоматически кидается в ближайшего к курсору врага в радиусе каста

### English
- Cold Snap now works in Combo-to-Cursor mode by automatically targeting the nearest enemy to your cursor within cast range

## v3.0.4

### Русский
- Усилена защита Tornado от союзной Дуэли Легиона, Хроно, Блэкхола и других ульт (включая замах союзника, траекторию ветров, отмену каста и авто-помощники)
- В режиме Комбо по курсору герой больше не бежит в точку курсора и спокойно кидает дальние прокасты с безопасной дистанции
- При подходе к дальним спеллам герой останавливается ровно на границе радиуса каста

### English
- Hardened Tornado protection around ally Legion Duel, Chronosphere, Black Hole, and teamfight ultimates (windup, path, Cast Guard cancel, and auto-assists)
- Combo-to-Cursor no longer walks into the cursor spot when idle, allowing safe long-range casts
- When stepping in for long-range spells, Invoker now stops right at max cast range instead of walking closer

## v3.0.3

### Русский
- Окно Что нового теперь нормально листается колёсиком, ползунком и стрелками
- Авто-диспел Tornado теперь снимает с врагов ещё и Руну Щита

### English
- Fixed scrolling in the What's New window (mouse wheel, scrollbar drag, and arrows)
- Auto-Dispel Tornado now strips Shield Rune from enemies as well

## v3.0.2

### Русский
- Авто Sun Strike и Cataclysm теперь летят под ульту Аппарата (с учётом добивания) и подкоп Никса
- Умная проверка на короткие станы: скрипт не тратит Sun Strike впустую, если враг успеет убежать
- Клавиша предкаста больше не залипает после автофарма леса стенкой

### English
- Auto Sun Strike and Cataclysm now combo with AA Ice Blast (with shatter math) and Nyx Impale
- Short-stun safety check avoids wasting Sun Strike when a fast enemy can walk out
- Fixed the Preparation key getting stuck after auto-farming jungle camps with Ice Wall

## v3.0.1

### Русский
- Tornado больше не улетает в сторону на ступеньках, резких разворотах и в тумане войны
- Авто Sun Strike учитывает живые вышки и бараки и не пытается кидать сквозь них
- Настройка Сохранять дистанцию теперь работает правильно: герой не лезет в упор к врагу
- Динамик стал точнее кидать Tornado, Метеор, Starforge и Meteor Hammer
- Герой больше не гонится за убегающим врагом ради тычки, когда можно добить Бластом

### English
- Tornado no longer veers off on ramps, sharp turns, or when enemies enter fog
- Auto Sun Strike accounts for living towers and barracks instead of aiming through them
- Keep Distance now stops Invoker at proper range even with Kiting turned off
- Dynamic combo casts Tornado, Chaos Meteor, Starforge, and Meteor Hammer much more reliably
- Stopped chasing fleeing low-HP enemies for right-clicks when Deafening Blast finishes them

## v3.0.0

### Русский
- Появилось автообновление прямо в чите с удобным окном списка изменений
- Убрано редкое зависание комбо после Alacrity и улучшен прокаст после Tornado
- Заметно вырос FPS с включёнными панелями без потери внешнего вида
- Добавлено добивание на 1-2 тычки и работающий Кайтинг в режиме движения к курсору
- Добавлен лёгкий трейсер к цели и готовый пресет Standard на 12 комбо-слотов
- Исправлено лишнее авто-Alacrity на крипах и лишний Cataclysm в одиночную цель

### English
- Added built-in auto-updater with version checks and an in-game What's New card
- Fixed rare combo stall after Alacrity and tightened follow-ups after Tornado
- Major FPS optimization for visual HUD panels with the same clean look
- Added 1-2 hit right-click finishers and Kiting support in Move-to-Cursor mode
- Added subtle locked-target tracer and built-in Standard preset (12 combo slots)
- Fixed false Auto-Alacrity on creeps and unnecessary solo Cataclysm casts
