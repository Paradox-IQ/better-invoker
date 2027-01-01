# Better Invoker (Invoker Pro) — Full Feature Guide

**Language:** English | [Русская версия](FEATURES.md) · [Changelog](CHANGELOG.md) · [Direct Download (Latest)](https://github.com/Paradox-IQ/better-invoker/releases/latest/download/invoker_pro.lua)

Menu location: **`Heroes -> Hero List -> Invoker Pro`** *(disable the default Invoker script first)*.

> **Compatibility:** if Umbrella's built-in **General -> Kill Stealer** causes Auto Sun Strike delays or interrupts combo attacks, temporarily turn off **Enable** in `General -> Kill Stealer` (or toggle it off in the in-game KS panel during the match). Also check if `[v2]Last Hit Helper` has non-lasthit attack cancelling enabled while your lasthit bind is active.

---

## Why Better Invoker Exists & How It Beats the Default Script

The default Umbrella Invoker follows rigid, hardcoded sequences: it often lifts enemies out of ally ultimates, throws spells into BKB/Lotus, wastes Sun Strike on dodging enemies, tangles items, or walks straight on top of threats.

**Better Invoker (`Invoker Pro`)** is rebuilt from the ground up around real Dota 2 teamfights: it reads enemy items and escapes, ally lockdown durations, health, shields/barriers, living towers, high-ground terrain, and dynamically adapts spell order, items, and positioning.

---

## 1. Smart Dynamic (`D`) & 12-Slot Combo Builder

- **Adaptive Dynamic Combo (`D`):**
  - Checks enemy escapes, BKB, and dispels before committing. Against mobile heroes (Anti-Mage, Queen of Pain, Void Spirit, Storm Spirit, etc.) it opens with Hex, Silence, or instant lockdown instead of wasting Tornado first.
  - Never lifts enemies with Tornado while they are already locked down by ally ultimates (Chronosphere, Black Hole, Reverse Polarity, Duel, etc.).
  - Can open cleanly with **Tornado** into **Starforge / Meteor Hammer** when nearby enemies aren't threatening and the target has no instant escape.
  - **Joint 4.5s Adaptive-Depth Planner (Dynamic):** evaluates combined spell, item, and Refresher second-rotation sequences up to 4.5s ahead with adaptive depth, accounting for mana, cooldowns, Invoke time, current `D`/`F` spells, orb levels, control windows, and enemy defensive buttons. Works with Ready D/F Priority both on and off, and stabilizes choices before and during combos to avoid pointless D/F cycling on tiny distance shifts.
  - **Cast Crafted First & Slot-2 (`F`) Protection:** before invoking a new spell, Dynamic inspects ready high-value spells in slot `F` (`Meteor`, `Sun Strike`, `Cataclysm`, `EMP`, `Blast`, `Tornado`), casting the ready spell first or free-swapping it to `D` (0s Invoke CD) and executing a 2-step **Tornado** lift plan instead of discarding it.
  - **Fixed Slot & `Slot Only` Protection:** in `Slot Only` item mode, auto-Blink and stray offensive item insertions are strictly blocked; `Cold Snap -> Ice Wall -> Sun Strike / Cataclysm` openers, Tornado priority (respecting `Use Before Tornado`), and Hammer/Starforge sequencing stay protected.
  - **Smart Forged Spirit Respawn Guard:** reads your live Quas/Exort spirit cap (`1/2/3`) in Dynamic and avoids wasting Invoke when all spirits are already alive within `1000u` of the fight.
  - Lets you toggle which spells Dynamic is allowed to invoke and use.
- **12 Custom Combo Slots + Built-in `Standard` Preset:**
  - Use the visual **Combo Builder** (default key `7`) to build custom spell & item chains with mouse drag-and-drop (including full late-game Refresher combos).
  - Ships with a ready-to-play 12-slot `Standard` preset covering early ganks, QW/QE mid-game combos, and full Refresher late-game bursts.
  - Supports **code Export / Import** so you can back up or share your 12 slots in one string.
  - Optional fallback to **Dynamic** as soon as a fixed slot finishes its sequence.
- **Combo Switcher Bar:**
  - Cycle between `D` and slots `1..12` via hotkeys or **mouse wheel** (with Ctrl, Alt, or hovering the bar).
  - Shows a sleek cursor badge next to your mouse so you never take your eyes off the fight.
- **Move-to-Cursor Combo:** dedicated key to unleash your selected combo toward the cursor position without locking onto a hero.
- **Speed Profiles & Timing Offset:** choose `Fast`, `Normal`, or `Smooth` invocation pacing plus fine millisecond timing offset.

---

## 2. Cast Precision, Cast Guard & Smart Shield Handling

- **Accurate Timings & Prediction:**
  - Calculates exact landing times for **Tornado**, **Eul's Scepter**, **Wind Waker**, astral banishes (Astral Imprisonment, Disruption), and **Aegis** reincarnation so Chaos Meteor, Sun Strike, EMP, Cataclysm, Deafening Blast, and Ice Wall hit right as invulnerability ends.
  - **Chaos Meteor + Deafening Blast sync:** aims close-range Meteor accurately (including targets crossing over Invoker under Hex), holds Blast until Meteor drops along its roll direction, protects active Sun Strike from early knockback, and respects active EMP Shard pull windows.
  - **Ice Wall & Knockback Precision:** improved Ice Wall alignment against moving targets, post-knockback Sun Strike prediction, and Hammer/Starforge reach checks after Blast displacement.
  - **Vector Aghanim's Ice Wall:** places Ice Wall accurately along the target's movement angle without stalling Invoker.
  - **Terrain & Fog-of-War handling:** Tornado and Blast no longer veer sideways on high-ground ramps or sharp turns; AoE spells follow into fog smoothly without throwing blind shots when an enemy reverses direction.
  - **AoE Cluster:** adjusts AoE aim to hit multiple grouped enemies when possible.
- **Cast Guard (Auto-Cancel Bad Windups):**
  - If an enemy dies, blinks away, activates BKB/Lotus/Eul, or walks outside AoE radius mid-castpoint, Cast Guard cancels the windup so you don't waste mana or cooldowns.
- **Smart Shield, Reflect & Linken's Logic:**
  - Tracks **Lotus Orb**, Anti-Mage **Counterspell**, **Mirror Shield**, **Blade Mail**, and **BKB** remaining durations: avoids reflecting single-target spells back at you, pauses attacks/combos/Auto-SS/Forged Spirits against active **Blade Mail** (configurable via **`Attack into Blade Mail`**, off by default), and times spells cleanly for the moment BKB expires.
  - **Auto Linken's Breaker:** pops Linken's automatically using your draggable priority list (Cold Snap, Force Staff, Rod of Atos, Nullifier, Orchid, etc.) before major lockdown.

---

## 3. Advanced Auto Sun Strike & Cataclysm

Automatically casts **Sun Strike** and **Cataclysm** (with Aghanim's Scepter) globally across the map:
- **Supported Triggers:**
  - Enemy Town Portal scrolls (including TP start detection).
  - Tornado, Eul's, Astral, and Aegis landings (configurable: Kill Only vs Always).
  - Ally & self crowd control (stuns, hexes, roots, channels, and big ultimates).
  - **Live Skill Filter for Auto-SS & Cataclysm:** in `Auto Usage -> Skill Filter (SS / Cataclysm)`, the menu lists only abilities present in your current match — split into **Ally Setups** and **Enemy Channelings** with real icons and persistent saved toggles. Unchecking a skill disables only that trigger without adding the enemy to full ignore or affecting combo safety.
  - **Ancient Apparition & Nyx Assassin Synergy:** understands **Ice Blast** (accounts for 0 HP regeneration during the debuff, DoT ticks after magic resistance, and the 12–14% max HP shatter threshold), **Ice Blast Shard** freezes, and **Nyx Impale** stuns. For short stuns (`0.85s+`), runs a speed, BKB, and escape safety check so fast targets don't simply walk out.
  - **Moving & Idle Enemies:** fires only on steady movers or stationary targets, checks **living towers and barracks** along the trajectory so shots aren't wasted against buildings, and pauses briefly if the enemy starts juking.
  - **Anti-Overkill & Smart Cataclysm:** holds Sun Strike if allies or lethal damage are already finishing the target, and prevents wasting a 90s Cataclysm on a lone hero when no real teamfight is happening.
  - **Objective Steal:** optional **Roshan** and **Tormentor** last-hit steal based on live DPS calculation.
- **Top-Bar Enemy Quick Controls:**
  - Beneath the top enemy hero portraits you see live Sun Strike readiness and killability per hero.
  - **LMB** triggers an instant manual prediction shot; **RMB** toggles ignoring that enemy for Auto Sun Strike.
- **Auto-Camera & Independent Offsets:** dedicated **`SS Timing Offset`** and **`Cataclysm Timing Offset`** sliders (`-0.35s .. +0.15s`) to fine-tune Auto-SS / Auto-Cataclysm impact timing independently, plus optional smooth camera pan and return.
- **Sun Strike Visual Assistant & Lethal Alerts (gear on `Sun Strike Visuals`, works even with Auto-SS off for Legit play):**
  - **Enemy HP-Bar Badge:** displays a `LETHAL` indicator (with cooldown timer when on CD) or remaining effective HP (`+X`) after Sun Strike above visible enemy health bars.
  - **Predict Landing Circle:** draws the predicted Sun Strike impact zone on the ground (`Solid`, `Glow`, or `Dotted` style, custom color, and `Only When Lethal` filter).
  - **Lethal SS Alerts:** clickable side toast notifications (click jumps camera to target) plus optional client-only local chat alerts with customizable duration and match-minute cutoff.

---

## 4. Items, Neutral Items & In-Game Inventory Toggles

- **Offensive Items:** Hex, Abyssal Blade, Bloodthorn, Orchid, Nullifier, Ethereal Blade, Dagon, Rod of Atos, Gleipnir, Shiva's Guard, Starforge, Meteor Hammer, Bloodslinger, and Refresher Orb, with drag-and-drop priority, hex/stun overlap prevention, refined **`Hex -> EMP Shard -> Meteor Hammer / Starforge`** timing checks (remaining control, turn time, mana, Invoke readiness), **`Use Root in Hex`** (stack Atos/Gleipnir during Hex), and **`Use Before Tornado`** item overrides.
- **Smart Blink Dagger / Overwhelming / Swift / Arcane Blink:** `Off`, `Initiation Only`, `Smart`, or **`Adaptive`** (automatically picks optimal jump distance and flanking angle around moving targets for Ice Wall, Chaos Meteor, Deafening Blast, and Tornado while checking obstacles, elevation, danger zones, and nearby threats; explicit slot Blink keeps your configured offset slider).
- **Defensive Items & Neutrals:** BKB (based on nearby enemy count or low HP %), Satanic, Lotus Orb, Black Grimoire, plus offensive & defensive neutral items (Minotaur Horn, Psychic Headband, Idol of Screeauk, Ash Legion Shield, Flicker, etc.) at your chosen HP threshold.
- **On-Screen Inventory Toggles:** small enable/disable badges directly on your HUD inventory slots (including the active neutral item slot) let you toggle any item in or out of combos mid-match without opening menus, with a hover tooltip showing auto-combo, Linken's breaker, and explicit combo-slot status (requires a clean click-and-release on the same badge so dragging items never triggers accidental toggles).

---

## 5. Auto-Orbs (Quas / Wex / Exort) & Spell Precast

- **Auto-Orbs:**
  - Sets your preferred idle orbs (`Exort`, `Quas`, `Wex`, or disabled) when out of combat.
  - Automatically swaps to **Quas** when below your HP threshold for regen, **Wex** while walking for movement speed, and **Exort** when right-clicking (also works under **Ghost Walk** invisibility safely since patch 7.37b).
  - Adjustable **Delay After User Order** and **Return Delay**: pauses Auto-Orbs after manual Q/W/E/R, spell, or item casts so it never fights your hands even in Always mode.
- **Spell Precast:**
  - Works on hotkey, automatically out of combat, or when enemies approach nearby.
  - Pre-invokes the first two ready spells of your selected combo slot (or best opener pair for Dynamic) into `D` and `F`.

---

## 6. Auto-Assisting Features

- **Smart Auto-Alacrity:**
  - Shows a live roster of your current teammates plus **Forged Spirit** right inside the menu: toggle each hero on/off and drag to set priority order, or let the script automatically pick the ally with the highest right-click damage.
  - Optionally buffs your carry even during combos, supports match-minute start/stop windows, and respects your minimum mana threshold.
- **Auto-Interrupt:** cancels enemy teleports and dangerous channeled spells instantly with Cold Snap or Tornado.
- **Auto-Dispel:** strips enemy buffs (Windrun, Overpower, Surge, Aphotic Shield, Glimmer Cape) and Power Runes (Double Damage, Haste, Regeneration, Arcane, and **Shield Rune**) with Tornado.
- **Anti-Initiation:** reacts automatically with Hex, Cold Snap, Tornado, Deafening Blast, Eul's, or Ghost Walk when enemies jump in or charge toward you (or nearby allies).
- **Defensive Tornado:** emergency self-peel with Tornado when your HP drops critically low.
- **Auto-Ghost Walk:** triggers Ghost Walk at low HP, purges Dust/Silences with your defensive items if enabled, and switches into triple **Wex** for maximum escape speed.

---

## 7. Targeting, Kiting, Unit Micro & Double-Camp Ice Wall Farm

- **Target Selection & Visuals:**
  - `Locked` or `Free` target modes, search radius, customizable target ring (color, size, opacity), subtle target tracer line from Invoker to target, plus checkboxes for Illusions, Clones, and Spirit Bear.
- **Keep Distance % & Kiting:**
  - With **Keep Distance %**, Invoker stops cleanly at your configured attack-range percentage in Enemy-Move mode instead of running face-first into melee range.
  - With **Kiting** enabled, Invoker steps back cleanly between right-clicks in both Move-to-Enemy and Move-to-Cursor styles.
  - **1–2 Hit Right-Click Finisher:** finishes low-HP enemies with attacks when they cannot escape, without blindly chasing fleeing targets when Deafening Blast is ready.
- **Unit Control (Forged Spirits & Illusions):**
  - Focuses your combo target during fights; outside combos, Forged Spirits spread out to push/farm, wake allies from Nightmare, or clear wards.
- **Double-Camp Jungle Farm with Ice Wall:**
  - Highlights double-camp spots in the jungle where a single **Ice Wall** clears two neutral camps at once.
  - Hold or toggle key: walks to the stand point, pulls both camps if needed, aligns facing angle, drops Ice Wall (plus optional Starforge / Meteor Hammer), finishes leftover creeps, and exits cleanly when done or when you leave the spot.

---

## 8. HUD Panels, Quick Binds & Built-in Auto-Updater

- **Ability Cooldown Panel:** displays all 10 Invoker spells and cooldowns; click any icon to invoke that spell immediately (`Tornado`, `Meteor`, `Sun Strike`, etc.). Supports **`Classic`** / **`Immortal`** spell icon styles across HUD panels, Builder, Ability Indicator, and alerts, plus dragging (with optional Ctrl-drag lock).
- **Hero HUD Indicators:** shows your current `D`/`F` spells, queued next invoke, and active item toggles; Dynamic mode keeps the status readout clean by hiding noisy `Invoke` / `Cast` / `Attacking` flicker while keeping useful wait and control indicators.
- **Quick Spell Binds:** dedicated hotkeys for every spell + Cataclysm (either `Invoke Only` or `Invoke + Cast`) and instant self-cast Ghost Walk / Alacrity keys.
- **Built-in Auto-Updater:** checks GitHub releases automatically, opens a scrollable **What's New** window (mouse wheel, draggable scrollbar, track click, and arrow keys) with version history, updates/reloads inside Dota 2 in one click, and automatically guards against duplicate `invoker_pro*.lua` copies in `scripts/`.

---

## 9. Configs & Full Script Profiles (`Configs` Tab)

- **Dedicated `Configs` Tab:** organized cleanly into two columns:
  - **Left — `Combo Configs` (`IVP1:`):** save, rename, load, delete, and share your 12 custom Combo Builder slots.
  - **Right — `Full Script Configs` (`IVP2:`):** full export, rename, and import of every script setting (switches, sliders, multi-selects, colors, Auto-SS skill filter lists, plus the **Include Combo Slots (1-12)** toggle).
  - In both columns, **Rename selected** lets you rename any saved user config (including **`My Backup`**) directly in the dropdown list without overwriting your active settings.
- **Built-in Full Profiles:**
  - **`Standard`** — clean script defaults.
  - **`Legit`** — smooth, human-looking playstyle: smooth combo cadence, longer manual-click pause, Auto Sun Strike restricted to targets on your camera without off-screen snaps, and no auto-blink or instant auto-interrupts.
  - **`Rage`** — maximum automation and cast speed (`Fast`), smart Blink initiation, global Auto Sun Strike (including TPs and moving prediction), Roshan/Tormentor steals, auto-interrupts, and auto-defensive Tornado/Ghost Walk.
- **Update Safety & Keybind Protection:**
  - Updating never resets your current settings; if customized settings exist, a **`My Backup`** profile is auto-saved once so you can test presets and revert in one click.
  - Applying profiles or importing `IVP2` codes **never overwrites** your hotkeys (`Binds`) or Auto-Update mode.
  - Extra-long `IVP2` codes that overflow the menu input box are automatically written to and read from `invoker_pro_full_export.txt`.
