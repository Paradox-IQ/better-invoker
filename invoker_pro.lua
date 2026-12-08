
local qLocalization = (function()
	local lib = {}

	local a = function(...)
		return ...
	end

	local state = {
		lang = Menu.Find("SettingsHidden", "", "", "", "Main", "Language"),
		instances = {},
	}

	local setters = {
		ToolTip = "tooltip",
	}

	local helpers
	do
		helpers = {
			resolve = a(function(root, path)
				for key in path:gmatch("[^.]+") do
					if type(root) ~= "table" then
						return
					end

					root = root[key]
				end

				return root
			end),

			is_object = a(function(value)
				return type(value) == "table" or type(value) == "userdata"
			end),

			has_method = a(function(object, name)
				return helpers.is_object(object) and type(object[name]) == "function"
			end),

			is_menu_object = a(function(value)
				return helpers.has_method(value, "Name") and helpers.has_method(value, "Type")
			end),

			is_list = a(function(value)
				if type(value) ~= "table" or #value == 0 then
					return false
				end

				for i = 1, #value do
					if type(value[i]) ~= "string" then
						return false
					end
				end

				return true
			end),

			is_indexed_list = a(function(object)
				return helpers.has_method(object, "List") and not helpers.has_method(object, "ListEnabled")
			end),
		}
	end

	function lib.new(translations)
		local languages = {}

		for i, name in ipairs(state.lang and state.lang:List() or {}) do
			local code = name:match("%a+")

			if code and translations[code] then
				languages[i - 1] = code
			end
		end

		local localization = {
			translations = translations,
			languages = languages,
			objects = {},
		}

		local methods
		do
			methods = {
				get_language = a(function(language_index)
					if language_index == nil and state.lang then
						language_index = state.lang:Get()
					end

					return localization.languages[language_index] or "en"
				end),

				localize = a(function(path, language_index)
					if type(path) ~= "string" then
						return path
					end

					local language = methods.get_language(language_index)

					return helpers.resolve(localization.translations[language], path)
						or helpers.resolve(localization.translations.en, path)
						or path
				end),

				has = a(function(path)
					if type(path) ~= "string" then
						return false
					end

					return helpers.resolve(localization.translations.en, path) ~= nil
						or helpers.resolve(localization.translations[methods.get_language()], path) ~= nil
				end),

				localize_items = a(function(items, language_index)
					local result, localized = {}, false

					for i = 1, #items do
						local value = items[i]

						if methods.has(value) then
							result[i] = methods.localize(value, language_index)
							localized = true
						else
							result[i] = value
						end
					end

					return result, localized
				end),

				apply = a(function(object, kind, path, language_index)
					if kind == "label" then
						object:ForceLocalization(methods.localize(path, language_index))
					elseif kind == "tooltip" then
						object:ToolTip(methods.localize(path, language_index))
					elseif kind == "items" then
						local value = object:Get()

						object:Update((methods.localize_items(path, language_index)))
						object:Set(value)
					end
				end),

				track = a(function(object, kind, path, apply_now)
					local record = localization.objects[object]

					if record == nil then
						record = {}
						localization.objects[object] = record
					end

					record[kind] = path

					if apply_now then
						methods.apply(object, kind, path)
					end
				end),

				register = a(function(object, path)
					if not methods.has(path) or not helpers.has_method(object, "ForceLocalization") then
						return
					end

					methods.track(object, "label", path, true)
				end),

				update = a(function(language_index)
					for object, record in pairs(localization.objects) do
						for kind, path in pairs(record) do
							methods.apply(object, kind, path, language_index)
						end
					end
				end),

				wrap = a(function(target, bind_self)
					if not helpers.is_object(target) then
						return target
					end

					local proxy

					proxy = setmetatable({}, {
						__index = function(_, key)
							local member = target[key]

							if type(member) ~= "function" then
								return member
							end

							return function(...)
								local args = table.pack(...)

								if bind_self and args[1] == proxy then
									table.remove(args, 1)
									args.n = args.n - 1
								end

								if key == "Switch" and args.n < 2 then
									args[2] = false
									args.n = 2
								end

								local name_path, item_paths

								if setters[key] then
									if methods.has(args[1]) then
										methods.track(target, setters[key], args[1], false)

										args[1] = methods.localize(args[1])
									end
								else
									local name_index = bind_self and 1 or args.n

									if methods.has(args[name_index]) then
										name_path = args[name_index]
									end

									local items_index

									if key == "Combo" then
										items_index = 2
									elseif key == "Update" and helpers.is_indexed_list(target) then
										items_index = 1
									end

									if items_index ~= nil and helpers.is_list(args[items_index]) then
										local items, localized = methods.localize_items(args[items_index])

										if localized then
											item_paths = args[items_index]
											args[items_index] = items
										end
									end
								end

								local results

								if bind_self then
									results = table.pack(member(target, table.unpack(args, 1, args.n)))
								else
									results = table.pack(member(table.unpack(args, 1, args.n)))
								end

								for i = 1, results.n do
									local result = results[i]

									if helpers.is_menu_object(result) then
										if name_path then
											methods.register(result, name_path)
										end

										if item_paths then
											methods.track(result, "items", item_paths, false)
											item_paths = nil
										end

										results[i] = methods.wrap(result, true)
									end
								end

								if item_paths then
									methods.track(target, "items", item_paths, false)
								end

								return table.unpack(results, 1, results.n)
							end
						end,

						__newindex = function(_, key, value)
							target[key] = value
						end,
					})

					return proxy
				end),
			}
		end

		state.instances[methods] = true

		return {
			GetLanguage = methods.get_language,

			Get = methods.localize,
			Localize = methods.localize,

			Update = methods.update,
			Register = methods.register,

			Wrap = methods.wrap,

			WrapLibrary = function(library)
				return methods.wrap(library, false)
			end,
		}
	end

	if state.lang then
		state.lang:SetCallback(function(this)
			local language_index = this:Get()

			for methods in pairs(state.instances) do
				methods.update(language_index)
			end
		end, true)
	else
		Log.Write("[qLocalization] Language widget not found, using English fallback")
	end

	return lib
end)()
local localization = qLocalization.new({
	en = {
		ivp_group_hero = "Combo",
		ivp_group_items = "Items & Priority",
		ivp_group_orbs = "Auto Orbs",
		ivp_group_cd_panel = "Spell Bar",
		ivp_group_builder = "Combo Builder",
		ivp_group_combo_bar = "Combo Bar",
		ivp_group_interrupt = "Auto Interrupt",
		ivp_group_assist = "Survival & Diagnostics",
		ivp_group_slot_binds = "Combo Slot Selection",
		ivp_group_self_binds = "Self Cast Binds",
		ivp_group_spell_binds = "Quick Prepare Spells",
		ivp_group_target = "Target Selection",
		ivp_group_hitrun = "Hit and Run",
		ivp_group_units = "Unit Controller",
		ivp_group_hud_ind = "Ability & Item Indicators",
		ivp_enable = "Enable",
		ivp_enable_tip = "Master switch for Invoker Pro.",
		ivp_gear_extra = "Dynamic & Timing",
		ivp_debug = "Debug log",
		ivp_debug_tip = "Writes invoke, combo, and timing info to log.",
		ivp_manual_pause = "Manual order pause",
		ivp_manual_pause_tip = "Pause Auto Orbs after your own ability or orb order.",
		ivp_timing_offset = "Landing Timing Offset",
		ivp_timing_offset_tip = "Fine-tune Tornado/Eul drop timing (negative = cast earlier).",
		ivp_combo_speed = "Combo Speed",
		ivp_combo_speed_tip = "Fast = instant burst orbs/invoke (default); Balanced = standard pacing; Smooth = deliberate pacing for max control. Can be overridden per slot in Combo Builder.",
		ivp_spd_fast = "Fast (Burst)",
		ivp_spd_normal = "Balanced",
		ivp_spd_smooth = "Smooth (Control)",
		ivp_hud_spd_auto = "Spd: Global",
		ivp_hud_spd_fast = "Spd: Fast",
		ivp_hud_spd_normal = "Spd: Normal",
		ivp_hud_spd_smooth = "Spd: Smooth",
		ivp_inv_ctrl_toggle = "Toggle Items With Ctrl + LMB Only",
		ivp_inv_ctrl_toggle_tip = "Prevents accidental toggling when dragging items between inventory slots. Hold Ctrl and click an item to toggle it.",
		ivp_panels_ctrl_drag = "Drag Panels With Ctrl Only",
		ivp_panels_ctrl_drag_tip = "Locks Spell Bar, Combo Bar, and Builder positions unless Ctrl is held while dragging.",
		ivp_smart_tornado = "Smart Tornado Gate",
		ivp_smart_tornado_tip = "Avoid lifting enemy when allies are already hitting in melee/close range.",
		ivp_tornado_escape_check = "Hex/Silence Before Tornado",
		ivp_tornado_escape_check_tip = "If target has ready BKB or escape and Hex/Orchid is ready, control before Tornado.",
		ivp_smart_dyn_ss = "Smart Dynamic Sun Strike",
		ivp_smart_dyn_ss_tip = "In Dynamic, cast Sun Strike only under disable, cyclone, or heavy Ice Wall + Cold Snap slow.",
		ivp_dyn_spells = "Dynamic Combo Spells",
		ivp_dyn_spells_tip = "Enable or disable specific spells in Dynamic mode.",
		ivp_fog_combo_time = "Continue Combo in Fog",
		ivp_fog_combo_time_tip = "Seconds to keep casting AoE and timing spells onto last known position after target enters fog.",
		ivp_fog_chase = "Chase Into Fog",
		ivp_fog_chase_tip = "Walk into unwarded fog toward last seen target position during combo.",
		ivp_combo_key = "Target Combo",
		ivp_combo_key_tip = "Hold to run active combo on locked target.",
		ivp_cursor_key = "Cursor Combo",
		ivp_cursor_key_tip = "Hold to cast combo at ground cursor point.",
		ivp_gear_cursor = "Cursor behavior",
		ivp_cursor_follow = "Follow live cursor",
		ivp_cursor_follow_tip = "Update aim point continuously instead of locking on press.",
		ivp_precast_mode = "Prepare Spells",
		ivp_precast_mode_tip = "Automatically invoke opening spells from active slot.",
		ivp_precast_off = "Off",
		ivp_precast_key_mode = "By Key",
		ivp_precast_auto = "Always",
		ivp_precast_smart = "Auto (Combat)",
		ivp_precast_key = "Preparation Key",
		ivp_precast_key_tip = "Prepare opening spells on press/hold. In Dynamic mode, pressing near an enemy hero prepares the ideal spell pair against that target's live escapes, BKB, and dispels.",
		ivp_precast_d = "First Spell in Slot D",
		ivp_precast_d_tip = "Place first combo spell into slot D during preparation.",
		ivp_cast_crafted = "Use Ready Spells First",
		ivp_cast_crafted_tip = "In Dynamic mode prefer suitable spells already in D/F.",
		ivp_cast_crafted_disabled = "Cast Crafted Even If Disabled",
		ivp_cast_crafted_disabled_tip = "In Dynamic mode, cast spells already in D/F even if disabled in Dynamic spells. Disabled spells are never invoked.",
		ivp_aoe_cluster = "Multi-Target AoE Aim",
		ivp_aoe_cluster_tip = "Shift Tornado, EMP, Meteor and Blast toward nearby enemy heroes to hit multiple targets. Turn off for strict single-target solo kills.",
		ivp_continue_dynamic = "Continue with Dynamic",
		ivp_continue_dynamic_tip = "Keep casting Dynamic actions after a custom slot finishes.",
		ivp_items_enable = "Item Usage & Conditions",
		ivp_items_enable_tip = "Allow automatic item casts during combos.",
		ivp_gear_item_cond = "Item Conditions",
		ivp_bkb_enemies = "BKB Min Enemies",
		ivp_bkb_enemies_tip = "Minimum enemies nearby to trigger BKB in combo.",
		ivp_bkb_hp = "BKB Below HP",
		ivp_bkb_hp_tip = "Also trigger BKB when hero HP falls below this percent.",
		ivp_hex_no_overlap = "Avoid Hex Overlap",
		ivp_hex_no_overlap_tip = "Chain Hex cleanly when stun or cyclone is ending.",
		ivp_mhammer_control_only = "Hammer/Starforge Only on Control",
		ivp_mhammer_control_only_tip = "Never channel Meteor Hammer or Starforge on an uncontrolled enemy in Dynamic.",
		ivp_refresher_min_cd = "Refresher Min Spells CD",
		ivp_refresher_min_cd_tip = "Use Refresher only when at least this many core spells are on CD.",
		ivp_blink_safe_dist = "Blink Offset Distance",
		ivp_blink_safe_dist_tip = "Keep this distance from target when blinking in.",
		ivp_items = "Offensive Items",
		ivp_items_tip = "Drag to set priority; click to toggle items in combo.",
		ivp_self_items = "Defensive Items",
		ivp_self_items_tip = "Self buffs triggered by combat conditions during combo.",
		ivp_linkens = "Break Linken's Sphere",
		ivp_linkens_tip = "Drag to set priority for breaking spell block.",
		ivp_auto_orbs = "Auto Orbs",
		ivp_auto_orbs_tip = "Return default orbs after casts and switch Q/W/E dynamically.",
		ivp_gear_orbs = "Orb Settings",
		ivp_default_orb = "Default Return Orb",
		ivp_default_orb_tip = "Automatically return 3 orbs after spells or attacks when idle.",
		ivp_orb_def_e = "Exort (Damage)",
		ivp_orb_def_q = "Quas (Regen)",
		ivp_orb_def_w = "Wex (Speed)",
		ivp_orb_def_none = "Do Not Return",
		ivp_default_orb_delay = "Return Delay",
		ivp_default_orb_delay_tip = "Seconds of idle time (standing still, not attacking, HP above Quas threshold) after casts or manual orbs before returning to the Default Return Orb.",
		ivp_orb_user_delay = "Delay After User Order",
		ivp_orb_user_delay_tip = "Full pause of ALL Auto Orbs (including Wex on walk, Exort on attack, and Quas) after your manual Q/W/E, Invoke, or spell/item cast.",
		ivp_quas_hp = "Quas Below HP",
		ivp_quas_hp_tip = "Switch to triple Quas below this HP percentage.",
		ivp_wex_walk = "Wex Walk Delay",
		ivp_wex_walk_tip = "Continuous move duration before switching to triple Wex.",
		ivp_exort_attack = "Exort on Attack",
		ivp_exort_attack_tip = "Switch to triple Exort immediately when attacking.",
		ivp_orb_mode = "Orb Work Mode",
		ivp_orb_mode_tip = "Choose when Auto Orbs may change active spheres.",
		ivp_orb_outside = "Outside Combo",
		ivp_orb_always = "Always",
		ivp_orb_combo = "Combo Only",
		ivp_orb_allowed = "Allowed Orbs",
		ivp_orb_allowed_tip = "Orbs permitted for automatic switching.",
		ivp_cd_panel = "Show Spell Bar",
		ivp_cd_panel_tip = "Shows Invoker spells and cooldowns.",
		ivp_cd_scale = "Spell Bar Size",
		ivp_cd_style = "Panel Style",
		ivp_style_classic = "Classic",
		ivp_style_rounded = "Rounded",
		ivp_style_titan = "Titan",
		ivp_cd_click_invoke = "Click to Invoke",
		ivp_cd_click_invoke_tip = "Left click any spell icon to invoke it immediately.",
		ivp_cd_orient = "Spell Bar Layout",
		ivp_cd_orient_h = "Horizontal",
		ivp_cd_orient_v = "Vertical",
		ivp_cd_orient_g = "Grid 2x5",
		ivp_cd_format = "Format",
		ivp_cd_fmt_compact = "Compact",
		ivp_cd_fmt_extended = "Extended (Orbs & D/F)",
		ivp_cd_filter = "Ability Filter",
		ivp_cd_flt_any = "Any",
		ivp_cd_flt_cd = "On Cooldown Only",
		ivp_cd_show_cd = "Show Cooldown Timers",
		ivp_hide_under_menu = "Hide When Menu Open",
		ivp_builder_key = "Open Combo Builder",
		ivp_builder_key_tip = "Toggle the 12-slot interactive Combo Builder.",
		ivp_builder_scale = "Builder Size",
		ivp_slot_count = "Builder Slots Count",
		ivp_slot_count_tip = "Number of editable combo slots shown (up to 12).",
		ivp_reset_combos = "Reset Default Combos",
		ivp_combo_bar = "Show Combo Bar",
		ivp_combo_bar_tip = "Compact on-screen bar for switching active combo slot.",
		ivp_combo_bar_scale = "Combo Bar Size",
		ivp_combo_bar_status = "Show Execution Status",
		ivp_combo_bar_preview = "Show Slot Queue Preview",
		ivp_auto_interrupt = "Auto Interrupt Casts",
		ivp_auto_interrupt_tip = "Cancel nearby enemy channels and teleports.",
		ivp_interrupt_spells = "Interrupt Spells",
		ivp_interrupt_spells_tip = "Drag to order Cold Snap or Tornado priority.",
		ivp_interrupt_tp = "Cancel Teleports",
		ivp_interrupt_channels = "Cancel Channeled Spells",
		ivp_interrupt_invoke = "Allow Invoke to Interrupt",
		ivp_interrupt_invoke_tip = "Invoke Cold Snap or Tornado if not currently in D/F.",
		ivp_auto_ghost_hp = "Panic Ghost Walk",
		ivp_auto_ghost_hp_tip = "Invoke and cast Ghost Walk on critical HP near enemies.",
		ivp_gear_ghost = "Panic Threshold",
		ivp_ghost_hp_pct = "Trigger Below HP",
		ivp_ghost_wex_after = "Switch Wex After Ghost",
		ivp_def_tornado = "Self-Save Defensive Tornado",
		ivp_def_tornado_tip = "Lift solo pursuing enemy with Tornado when HP is low and no allies nearby.",
		ivp_gear_def_tornado = "Defensive Tornado Settings",
		ivp_def_tornado_hp = "Below Hero HP",
		ivp_def_tornado_range = "Enemy Threat Distance",
		ivp_switch_enable = "Combo Switcher",
		ivp_switch_enable_tip = "Cycle through combo slots using Next/Prev hotkeys or mouse wheel.",
		ivp_gear_switch = "Combo Switcher Settings",
		ivp_switch_next = "Next Combo",
		ivp_switch_next_tip = "Switch to the next combo slot. Hold to keep scrolling.",
		ivp_switch_prev = "Previous Combo",
		ivp_switch_prev_tip = "Switch to the previous combo slot. Hold to keep scrolling.",
		ivp_bind_switch_next_name = "Invoker Pro: Next Combo",
		ivp_bind_switch_prev_name = "Invoker Pro: Prev Combo",
		ivp_switch_wrap = "Wrap Around (Loop)",
		ivp_switch_wrap_tip = "Jump from the last slot back to the first and vice versa.",
		ivp_switch_skip_empty = "Skip Empty Slots",
		ivp_switch_skip_empty_tip = "Skip slots that have no spells or items configured.",
		ivp_switch_include_dyn = "Include Dynamic [D]",
		ivp_switch_include_dyn_tip = "Include Dynamic mode (D) in the switcher cycle.",
		ivp_switch_wheel = "Mouse Wheel",
		ivp_switch_wheel_tip = "Switch combo slots with the mouse wheel without zooming the camera.",
		ivp_switch_wheel_off = "Off",
		ivp_switch_wheel_ctrl = "Ctrl + Wheel",
		ivp_switch_wheel_alt = "Alt + Wheel",
		ivp_switch_wheel_bar = "Over Slot Bar",
		ivp_switch_hold_delay = "Hold Start Delay",
		ivp_switch_hold_delay_tip = "Delay in milliseconds before continuous scrolling starts while holding a key.",
		ivp_switch_hold_speed = "Hold Scroll Speed",
		ivp_switch_hold_speed_tip = "Interval in milliseconds between slot steps while holding a key.",
		ivp_switch_toast = "Cursor Mini-Badge",
		ivp_switch_toast_tip = "Briefly show the selected combo slot and icons next to the cursor.",
		ivp_slot_bind_d = "Select Dynamic D",
		ivp_slot_bind_1 = "Select Combo 1",
		ivp_slot_bind_2 = "Select Combo 2",
		ivp_slot_bind_3 = "Select Combo 3",
		ivp_slot_bind_4 = "Select Combo 4",
		ivp_slot_bind_5 = "Select Combo 5",
		ivp_slot_bind_6 = "Select Combo 6",
		ivp_slot_bind_7 = "Select Combo 7",
		ivp_slot_bind_8 = "Select Combo 8",
		ivp_slot_bind_9 = "Select Combo 9",
		ivp_slot_bind_10 = "Select Combo 10",
		ivp_slot_bind_11 = "Select Combo 11",
		ivp_slot_bind_12 = "Select Combo 12",
		ivp_bind_self_ghost = "Ghost Walk",
		ivp_gear_self_ghost = "Ghost Walk Settings",
		ivp_self_ghost_wex = "Switch Triple Wex After",
		ivp_bind_self_alacrity = "Self Alacrity",
		ivp_spell_bind_quick = "Quick Cast After Invoke",
		ivp_spell_bind_quick_tip = "Automatically cast spell once right after hot-invoke finishes.",
		ivp_sb_mode_lbl = "Cast Mode",
		ivp_sb_mode_global = "Use Global Setting",
		ivp_sb_mode_cast = "Always Quick Cast",
		ivp_sb_mode_inv = "Invoke Only",
		ivp_sb_wall_angled = "Auto Angled Placement",
		ivp_sb_cold_snap = "Cold Snap",
		ivp_sb_ice_wall = "Ice Wall",
		ivp_sb_emp = "EMP",
		ivp_sb_tornado = "Tornado",
		ivp_sb_alacrity = "Alacrity",
		ivp_sb_deafening_blast = "Deafening Blast",
		ivp_sb_sun_strike = "Sun Strike",
		ivp_sb_cataclysm = "Cataclysm",
		ivp_sb_chaos_meteor = "Chaos Meteor",
		ivp_sb_forge_spirit = "Forge Spirit",
		ivp_target_style = "Target Lock Style",
		ivp_target_locked = "Locked",
		ivp_target_free = "Closest to Cursor",
		ivp_target_radius = "Search Radius",
		ivp_target_indicator = "Show Target Ring",
		ivp_gear_target_ind = "Target Ring Settings",
		ivp_target_ind_size = "Ring Size",
		ivp_target_ind_alpha = "Opacity",
		ivp_target_ind_color = "Ring Color",
		ivp_target_tracer = "Target Tracer",
		ivp_target_tracer_tip = "Subtle translucent line from Invoker to the locked combo target in fights.",
		ivp_target_works_on = "Works On",
		ivp_target_works_on_tip = "Additional unit types eligible as combo targets.",
		ivp_target_unsafe = "Unsafe Target Select",
		ivp_target_unsafe_tip = "Prefer closest enemy to hero even outside cursor lock.",
		ivp_no_target_mode = "If No Target",
		ivp_no_target_move = "Move to Cursor",
		ivp_no_target_idle = "Stay Still",
		ivp_hitrun = "Hit and Run",
		ivp_hitrun_tip = "Cancel backswing and step between attacks in combo.",
		ivp_attack_in_combo = "Attack in Combo",
		ivp_move_style = "Combo Movement",
		ivp_move_enemy = "To Enemy",
		ivp_move_cursor = "To Cursor",
		ivp_move_none = "Stay Still",
		ivp_keep_distance = "Keep Distance %",
		ivp_kiting = "Kiting (Step Back in Melee)",
		ivp_kiting_tip = "Step away between attacks if target gets too close.",
		ivp_unit_control = "Units in Combo",
		ivp_unit_control_tip = "Command Forged Spirits and illusions during combo.",
		ivp_unit_types = "Controlled Unit Types",
		ivp_unit_attack = "Attack Combo Target",
		ivp_unit_utility = "Forged Spirit Micro Utility",
		ivp_unit_utility_tip = "Wake allies from Bane Nightmare and spread Forged Spirits around targets.",
		ivp_gear_unit_util = "Spirit Micro Rules",
		ivp_forge_wake_nightmare = "Wake Allies from Bane Nightmare",
		ivp_inv_item_badges = "HUD Inventory Item Toggle (On/Off)",
		ivp_inv_item_badges_tip = "Click On/Off directly on inventory item slots to enable/disable in combo.",
		ivp_hud_ability_ind = "Overhead Spells (D/F)",
		ivp_hud_ability_ind_tip = "Shows active D/F spell icons and queued invoke above Invoker's head.",
		ivp_gear_hud_ind = "Overhead Spells Settings",
		ivp_hud_ind_scale = "Icon Size",
		ivp_hud_ind_offset_y = "Vertical Offset",
		ivp_hud_ind_alpha = "Opacity",
		ivp_hud_ind_show_queue = "Show Queued Invoke",
		ivp_hud_ind_only_combo = "Only During Combo",
		ivp_inv_hotkey_toggle = "Alt+Click Slot to Toggle Item",
		ivp_inv_hotkey_toggle_tip = "Allow Alt+LMB anywhere on an inventory slot to toggle combo usage.",
		ivp_bind_combo_name = "Invoker Pro: Combo",
		ivp_bind_cursor_name = "Invoker Pro: Cursor Combo",
		ivp_bind_precast_name = "Invoker Pro: Prepare",
		ivp_bind_builder_name = "Invoker Pro: Builder",
		ivp_bind_slot_name = "Invoker Pro: Select Slot",
		ivp_bind_self_name = "Invoker Pro: Self Cast",
		ivp_bind_spell_name = "Invoker Pro: Prepare Spell",
		ivp_hud_builder_title = "Invoker Pro Combo Builder",
		ivp_hud_dyn = "Dynamic",
		ivp_hud_slot = "Slot",
		ivp_hud_timed = "Timed Order",
		ivp_hud_strict = "Raw Strict",
		ivp_hud_smart_items_on = "Smart Items: On",
		ivp_hud_smart_items_off = "Items: Slot Only",
		ivp_hud_clear = "Clear",
		ivp_hud_palette = "Spells and Items (LMB to Add)",
		ivp_hud_queue = "Combo Queue (LMB Hold & Drag / RMB Remove)",
		ivp_hud_empty = "Empty slot, click icons below to build combo",
		ivp_hud_dyn_title = "Dynamic Combo",
		ivp_hud_dyn_hint = "LMB: enable or disable spell in Dynamic",
		ivp_hud_dyn_all = "Enable All",
		ivp_st_idle = "Ready",
		ivp_st_invoke = "Invoking",
		ivp_st_wait_lift = "Wait Lift",
		ivp_st_wait_torn = "Wait Tornado",
		ivp_hud_fow = "FoW",
		ivp_st_cast = "Casting",
		ivp_st_linken = "Breaking Linken",
		ivp_st_done = "Attacking",
		ivp_st_no_target = "No Target",
		ivp_st_channel = "Channeling",
		ivp_badge_on = "On",
		ivp_badge_off = "Off",
		ivp_sec_unit = "s",
		ivp_group_iw_farm = "Ice Wall Farm",
		ivp_iw_farm_enable = "Double-Camp Visualizer",
		ivp_iw_farm_enable_tip = "Shows optimal Ice Wall frame, stand circle, and facing arrow between nearby camp pairs on Radiant and Dire.",
		ivp_gear_iw_farm = "Farm Indicator Settings",
		ivp_iw_farm_range = "Show Distance",
		ivp_iw_farm_range_tip = "Only display camp spots within this distance from Invoker.",
		ivp_iw_farm_only_alive = "Only With Visible Creeps",
		ivp_iw_farm_only_alive_tip = "Hide spots unless alive neutral creeps are currently visible near the camps.",
		ivp_iw_farm_color = "Indicator Color",
		ivp_iw_farm_alpha = "Transparency",
		ivp_gear_iw_farm_auto = "Auto-Cast Rules",
		ivp_iw_farm_auto_invoke = "Auto-Invoke Ice Wall",
		ivp_iw_farm_auto_invoke_tip = "Automatically invoke Ice Wall when positioned on a farm spot.",
		ivp_iw_farm_hammer = "Cast Meteor Hammer / Starforge",
		ivp_iw_farm_hammer_tip = "After placing the farm Ice Wall, automatically channel Meteor Hammer or Starforge onto the camp.",
		ivp_iw_farm_auto_aggro = "Auto-Aggro & Pull Camps",
		ivp_iw_farm_auto_aggro_tip = "Automatically pulls both camps from max attack range, handles fog/trees and wall-aggro spots, then casts Wall and Hammer.",
		ivp_iw_farm_hammer_order = "Hammer / Wall Order",
		ivp_iw_farm_hammer_order_tip = "Auto uses Hammer->Wall on tight converging camps (no stunners) and Wall->Hammer on wide/wall-aggro spots or vs stunner creeps.",
		ivp_farm_ord_auto = "Auto (Smart)",
		ivp_farm_ord_mh_first = "Hammer First -> Wall",
		ivp_farm_ord_wall_first = "Wall First -> Hammer",
		ivp_iw_farm_finish_atk = "Finish Creeps With Attacks",
		ivp_iw_farm_finish_atk_tip = "While holding the farm key after Wall and Hammer, auto-attack high-HP and escaping creeps.",
		ivp_farm_stand = "STAND",
		ivp_farm_turn = "TURN",
		ivp_farm_ready = "READY",
		ivp_blink_mode = "Blink Behavior in Combo",
		ivp_blink_mode_tip = "Choose when Blink Dagger may be used automatically during combo.",
		ivp_blink_off = "Off (Slot Only)",
		ivp_blink_init = "Initiate Only (> 750)",
		ivp_blink_smart = "Smart in Combo",
		ivp_iw_farm_key = "Auto-Farm Camp Pair Key",
		ivp_iw_farm_key_tip = "Hold or toggle near a spot: pulls both camps from max range with Wex orbs, switches to Exort, casts Ice Wall, and channels Meteor Hammer / Starforge.",
		ivp_iw_farm_key_mode = "Key Activation Mode",
		ivp_iw_farm_key_mode_tip = "Hold: farm while holding the key. Toggle: press once to run the full farm cycle until camps are cleared; press again or issue any hero order to cancel.",
		ivp_farm_key_hold = "Hold",
		ivp_farm_key_toggle = "Toggle",
		ivp_bind_farm_name = "Invoker Pro: Ice Wall Farm",
		ivp_farm_move = "MOVE",
		ivp_farm_wall = "WALL",
		ivp_farm_hammer = "HAMMER",
		ivp_farm_aggro1 = "AGGRO 1",
		ivp_farm_aggro2 = "AGGRO 2",
		ivp_farm_bait = "WAIT STUN",
		ivp_group_ss = "Auto Sun Strike",
		ivp_group_steal = "Boss Steal",
		ivp_group_cata = "Auto Cataclysm",
		ivp_ss_enable = "Enable Auto Sun Strike",
		ivp_ss_enable_tip = "Automatically invokes and casts Sun Strike on guaranteed and high-confidence targets.",
		ivp_ss_min_mana = "Min Mana %",
		ivp_ss_with_scepter = "Allow Single SS With Scepter",
		ivp_ss_self_invoke = "Auto Invoke Sun Strike",
		ivp_ss_anti_overkill = "Anti-Overkill Check",
		ivp_ss_anti_overkill_tip = "Skip Sun Strike if nearby allies are already finishing a doomed low-HP target.",
		ivp_ss_landing = "Landing Timings",
		ivp_gear_ss_landing = "Landing Settings",
		ivp_ss_land_tp = "Teleports (TP Scroll)",
		ivp_ss_tp_start = "SS on TP Start (Fog)",
		ivp_ss_tp_start_tip = "Cast lethal Sun Strike directly on an enemy's teleport start point (including in Fog of War) using passive HP regen estimation, instead of waiting for fountain arrival.",
		ivp_ss_land_cyclone = "Cyclones / Astral / Aegis",
		ivp_ss_land_lethal = "Cyclone Lethal Only",
		ivp_ss_land_lethal_tip = "When enabled, Auto Sun Strike on Cyclone, Astral, and TP landings fires only if lethal. TPs from enemy base are always skipped, and unseen lane TPs in Fog of War only fire on lethal kills when Fog TP is enabled.",
		ivp_ss_controlled = "Controlled & Channeling",
		ivp_gear_ss_ctrl = "Control Rules",
		ivp_ss_ctrl_mode = "Control Condition",
		ivp_ss_mode_always = "Always",
		ivp_ss_mode_lethal = "If Lethal",
		ivp_ss_mode_near = "Near Lethal",
		ivp_ss_hard_always = "Always Into Long Lockdowns",
		ivp_ss_channel = "Channeled Spells",
		ivp_ss_moving = "Lethal Moving / Standing",
		ivp_gear_ss_moving = "Prediction Filters",
		ivp_ss_walk_time = "Stable Run Time",
		ivp_ss_idle_time = "Standing Still Time",
		ivp_ss_dodge_pause = "Pause Dodger After 2 Misses",
		ivp_ss_steady_check = "Steady Course Filter",
		ivp_ss_steady_check_tip = "Only fire moving Sun Strike when enemy holds a steady direction and speed without curving.",
		ivp_cast_guard = "Smart Cast Cancel",
		ivp_cast_guard_tip = "Cancels spell/item windup if the target dies, blinks away, or pops Lotus, Counterspell, Mirror Shield, or BKB.",
		ivp_gear_cast_guard = "Cast Cancel Settings",
		ivp_cast_guard_aoe = "Cancel Missed AoE Casts",
		ivp_cast_guard_aoe_tip = "Cancels ground/AoE windups if the target dies or blinks out with no other enemies inside.",
		ivp_cast_guard_manual = "Guard Manual Targeted Casts",
		ivp_cast_guard_manual_tip = "Also cancels your manual single-target casts if the enemy pops reflect or BKB during windup.",
		ivp_shield_smart = "Smart Shield & Reflect Check",
		ivp_shield_smart_tip = "Tracks Lotus Orb, Anti-Mage Counterspell, Mirror Shield, and exact BKB duration vs spell travel time.",
		ivp_umbrella_synergy = "Umbrella Synergy (Dodger / KS)",
		ivp_umbrella_synergy_tip = "Yields cleanly to Umbrella Dodger, Killstealer, and Humanizer without triggering long manual pauses.",
		ivp_anti_init = "Anti-Initiation",
		ivp_anti_init_tip = "Instantly disables enemies who blink/jump onto you or charge in as Spirit Breaker.",
		ivp_gear_anti_init = "Anti-Initiation Settings",
		ivp_anti_init_spells = "Reaction Priority",
		ivp_anti_init_spells_tip = "Drag to order defensive reactions against incoming initiators.",
		ivp_anti_init_radius = "Threat Radius",
		ivp_anti_init_allies = "Protect Nearby Allies",
		ivp_anti_init_allies_tip = "Also react when an initiator blinks onto or charges a nearby ally (great for support Invoker).",
		ivp_anti_init_charge = "Stop Spirit Breaker Charge",
		ivp_anti_init_charge_tip = "Interrupts Spirit Breaker Charge of Darkness heading toward you or protected allies.",
		ivp_anti_init_invoke = "Auto Invoke Reaction",
		ivp_anti_init_invoke_tip = "Allow invoking the chosen reaction spell if it is not currently on D/F.",
		ivp_ss_safety_rad = "No Auto SS Near Enemies",
		ivp_ss_safety_rad_tip = "Pauses global Auto Sun Strike when an enemy hero is within this distance.",
		ivp_ss_visual = "Show SS Ground Circle",
		ivp_ss_quick_bar = "Top-Bar Portrait Sun Strike",
		ivp_ss_quick_bar_tip = "Compact SS buttons directly under enemy top-bar portraits (LMB predicted SS, RMB toggle auto-SS block).",
		ivp_gear_ss_quick_bar = "Top-Bar SS Settings",
		ivp_ss_quick_ctrl_rmb = "Ctrl + RMB to Block Auto-SS",
		ivp_ss_quick_ctrl_rmb_tip = "Require holding Ctrl when right-clicking a portrait button to toggle OFF, preventing accidental blocks while moving.",
		ivp_ss_quick_y_off = "Vertical Offset (Y)",
		ivp_ss_quick_y_off_tip = "Move the top-bar Sun Strike buttons up or down so they do not overlap Umbrella HUD icons.",
		ivp_ss_quick_scale = "Button Size",
		ivp_ss_quick_scale_tip = "Scale the width, height, and font size of the top-bar Sun Strike buttons.",
		ivp_ss_roshan = "Auto Steal Roshan",
		ivp_ss_tormentor = "Auto Steal Tormentor",
		ivp_cata_enable = "Enable Auto Cataclysm",
		ivp_cata_enable_tip = "Automatically casts Cataclysm when multiple enemies are locked down or lifted in Tornado.",
		ivp_cata_min_mana = "Min Mana %",
		ivp_cata_mode = "Cataclysm Condition",
		ivp_cata_min_heroes = "Min Controlled Heroes",
		ivp_cata_self_invoke = "Auto Invoke Cataclysm",
		ivp_cata_tornado = "Sync With Tornado",
		ivp_cata_refresher = "Use Refresher After Cataclysm",
		ivp_group_ss_filter = "Skill Filter (SS / Cataclysm)",
		ivp_ss_ally_skills = "Ally Setups",
		ivp_ss_ally_skills_tip = "Choose which ally control, astral, or ultimate skills can trigger Auto Sun Strike (and Cataclysm). Unchecking a skill only disables that trigger without ignoring the enemy completely.",
		ivp_ss_flt_empty_ally = "Ally setups: none in this match",
		ivp_ss_enemy_skills = "Enemy Channelings",
		ivp_ss_enemy_skills_tip = "Choose which stationary enemy channeling skills can trigger Auto Sun Strike. Unchecking a skill stops casting on that channel, while TP, stuns, and lethal shots still work.",
		ivp_ss_flt_empty_enemy = "Enemy channelings: none in this match",
		ivp_cata_use_skill_filter = "Apply to Auto Cataclysm",
		ivp_cata_use_skill_filter_tip = "Also respect unchecked ally setups (such as Magnus RP) when deciding Auto Cataclysm.",
		ivp_act_cold_snap = "Cold Snap",
		ivp_act_ghost_walk = "Ghost Walk",
		ivp_act_ice_wall = "Ice Wall",
		ivp_act_emp = "EMP",
		ivp_act_tornado = "Tornado",
		ivp_act_alacrity = "Alacrity",
		ivp_act_sun_strike = "Sun Strike",
		ivp_act_cataclysm = "Cataclysm",
		ivp_act_forge_spirit = "Forge Spirit",
		ivp_act_chaos_meteor = "Chaos Meteor",
		ivp_act_deafening_blast = "Deafening Blast",
		ivp_act_hex = "Hex",
		ivp_act_bloodthorn = "Bloodthorn",
		ivp_act_orchid = "Orchid",
		ivp_act_nullifier = "Nullifier",
		ivp_act_ethereal = "Ethereal Blade",
		ivp_act_dagon = "Dagon",
		ivp_act_shiva = "Shiva's Guard",
		ivp_act_veil = "Veil of Discord",
		ivp_act_gleipnir = "Gleipnir",
		ivp_act_atos = "Rod of Atos",
		ivp_act_eul = "Eul's Scepter",
		ivp_act_wind_waker = "Wind Waker",
		ivp_act_vessel = "Spirit Vessel",
		ivp_act_urn = "Urn of Shadows",
		ivp_act_essence_distiller = "Essence Distiller",
		ivp_act_bloodslinger = "Bloodslinger",
		ivp_act_meteor_hammer = "Meteor Hammer",
		ivp_act_starforge = "Starforge",
		ivp_act_crellas_crozier = "Crella's Crozier",
		ivp_act_skypiercer = "Skypiercer",
		ivp_act_caduceus = "Caduceus",
		ivp_act_abyssal = "Abyssal Blade",
		ivp_act_diffusal = "Diffusal Blade",
		ivp_act_disperser = "Disperser",
		ivp_act_halberd = "Heaven's Halberd",
		ivp_act_harpoon = "Harpoon",
		ivp_act_force_staff = "Force Staff",
		ivp_act_hurricane_pike = "Hurricane Pike",
		ivp_act_refresher = "Refresher Orb",
		ivp_act_bkb = "BKB",
		ivp_act_lotus = "Lotus Orb",
		ivp_act_glimmer = "Glimmer Cape",
		ivp_act_ghost = "Ghost Scepter",
		ivp_act_bloodstone = "Bloodstone",
		ivp_act_blade_mail = "Blade Mail",
		ivp_act_manta = "Manta Style",
		ivp_act_pipe = "Pipe",
		ivp_act_crimson = "Crimson Guard",
		ivp_act_solar = "Solar Crest",
		ivp_act_mjollnir = "Mjollnir",
		ivp_act_blink = "Blink Dagger",
		ivp_auto_dispel = "Auto-Dispel Tornado",
		ivp_auto_dispel_tip = "Automatically purge dangerous buffs and power runes from nearby enemies with Tornado.",
		ivp_gear_dispel = "Dispel Rules",
		ivp_dispel_invoke = "Auto-Invoke Tornado",
		ivp_dispel_range = "Max Range",
		ivp_auto_alacrity = "Smart Auto-Alacrity",
		ivp_auto_alacrity_tip = "Automatically cast Alacrity on attacking allies or Invoker when fighting.",
		ivp_gear_alacrity = "Alacrity Rules",
		ivp_alacrity_ally = "Buff Attacking Carry Ally",
		ivp_alacrity_priority = "Ally Priority",
		ivp_alacrity_priority_tip = "List Order follows your drag-and-drop order below. Highest Attack Damage picks the enabled ally with the highest total right-click damage (with buffs/bonus).",
		ivp_alac_prio_list = "List Order (Drag & Drop)",
		ivp_alac_prio_dmg = "Highest Attack Damage",
		ivp_alacrity_targets = "Teammates & Priority",
		ivp_alacrity_targets_tip = "Click to toggle allies or Forged Spirit on/off. Drag icons left-to-right to set priority (first = highest). Invoker buffs himself automatically when no priority ally qualifies.",
		ivp_alacrity_in_combo = "Also Buff Ally During Combo",
		ivp_alacrity_in_combo_tip = "When Combo casts Alacrity, cast it on an eligible priority ally/Forged Spirit in range instead of Invoker.",
		ivp_alacrity_invoke = "Auto-Invoke Alacrity",
		ivp_alacrity_mana = "Min Mana %",
		ivp_alacrity_min_start = "Start From Minute",
		ivp_alacrity_min_start_tip = "Minimum in-game minute before Auto-Alacrity activates (0 = from start; automatically halved in Turbo).",
		ivp_alacrity_min_end = "Stop After Minute (0 = Always)",
		ivp_alacrity_min_end_tip = "Optional end minute for Auto-Alacrity (0 = never stop; automatically halved in Turbo).",
		ivp_ghost_purge_save = "Auto-Purge Dust / Silence Before Ghost",
		ivp_ghost_purge_save_tip = "Automatically use ready Disperser, Manta, or Lotus to dispel Dust, Silence, or Root right before Ghost Walk.",
		ivp_neutrals_enable = "Use Neutral Items",
		ivp_neutrals_enable_tip = "Allow Invoker Pro to automatically cast active neutral items in combo and for saves.",
		ivp_gear_neutrals = "Neutral Item Rules",
		ivp_neutral_save_hp = "Save Neutral Below HP",
		ivp_neutral_save_hp_tip = "HP threshold to trigger defensive neutral items and Psychic Headband push.",
		ivp_fallen_sky_control_only = "Fallen Sky Only on Control",
		ivp_fallen_sky_control_only_tip = "Only cast Fallen Sky onto enemies in Tornado, stun, hex, root, or Ice Wall.",
		ivp_neutral_off = "Offensive Neutrals",
		ivp_neutral_off_tip = "Active neutral items used offensively in combos (drag to reorder priority).",
		ivp_neutral_def = "Defensive & Save Neutrals",
		ivp_neutral_def_tip = "Active neutral items used to survive, heal, or push away diving enemies.",
		ivp_act_fallen_sky = "Fallen Sky",
		ivp_act_jidi_pollen_bag = "Jidi Pollen Bag",
		ivp_act_crippling_crossbow = "Crippling Crossbow",
		ivp_act_brick = "Brick",
		ivp_act_heavy_blade = "Heavy Blade",
		ivp_act_demonicon = "Book of the Dead",
		ivp_act_riftshadow_prism = "Riftshadow Prism",
		ivp_act_kobold_cup = "Kobold Cup",
		ivp_act_minotaur_horn = "Minotaur Horn",
		ivp_act_psychic_headband = "Psychic Headband",
		ivp_act_idol_of_screeauk = "Idol of Scree'Auk",
		ivp_act_ash_legion_shield = "Ash Legion Shield",
		ivp_act_metamorphic_mandible = "Metamorphic Mandible",
		ivp_act_seeds_of_serenity = "Seeds of Serenity",
		ivp_act_polliwog_charm = "Polliwog Charm",
		ivp_act_mana_draught = "Mana Draught",
		ivp_act_flicker = "Flicker",
		ivp_combo_end_ghost = "Ghost Walk After Combo",
		ivp_combo_end_ghost_tip = "Automatically enter Ghost Walk after finishing or releasing a combo.",
		ivp_gear_ceg = "End-Combo Ghost Walk Rules",
		ivp_ceg_off = "Off",
		ivp_ceg_done = "After Combo Finishes",
		ivp_ceg_lowhp = "On Low HP After Combo",
		ivp_ceg_always = "Always After Cast / Release",
		ivp_combo_end_ghost_hp = "Trigger Below HP",
		ivp_combo_end_ghost_wex = "Switch Triple Wex After",
		ivp_forge_spread = "Spread Forged Spirits Apart",
		ivp_forge_spread_tip = "Positions multiple Forged Spirits at different angles so AoE/cleave cannot kill both easily.",
		ivp_ss_in_invis = "Cast while invisible",
		ivp_ss_in_invis_tip = "Allow Auto Sun Strike and Cataclysm to cast while invisible; casting breaks invisibility.",
		ivp_ss_cam_move = "Move camera",
		ivp_ss_cam_move_tip = "Move camera to off-screen Auto Sun Strike target before casting.",
		ivp_gear_ss_cam = "Camera settings",
		ivp_ss_cam_only = "SS only inside camera",
		ivp_ss_cam_only_tip = "Only cast Auto Sun Strike when target point is inside camera view; waits for camera move if enabled.",
		ivp_ss_cam_return = "Return camera after SS",
		ivp_ss_cam_return_tip = "Return camera to previous position after Sun Strike lands; manual camera movement cancels return.",
		ivp_ss_cam_return_delay = "Return delay",
		ivp_ss_cam_return_delay_tip = "Seconds after Sun Strike impact before returning camera.",
		ivp_ss_cam_cd = "Camera move cooldown",
		ivp_ss_cam_cd_tip = "Minimum seconds between automatic off-screen camera moves.",
		ivp_group_configs = "Combo Configs",
		ivp_cfg_preset = "Saved Configs",
		ivp_cfg_preset_tip = "List of your saved combo slot configs.",
		ivp_cfg_empty = "No saved configs",
		ivp_cfg_load = "Load Selected",
		ivp_cfg_name = "Config Name",
		ivp_cfg_name_tip = "Name for saving or sharing your combo config.",
		ivp_cfg_save = "Save Config & Code",
		ivp_cfg_delete = "Delete Selected",
		ivp_cfg_code = "Config Code (Ctrl+C / Ctrl+V)",
		ivp_cfg_code_tip = "Save or Export fills this field (Ctrl+A, Ctrl+C to copy). Paste an IVP1 code here and click Import.",
		ivp_cfg_export = "Get Code of Current Slots",
		ivp_cfg_import = "Import From Code",
		ivp_cfg_status = "Status: ready",
		ivp_cfg_st_saved = "Saved",
		ivp_cfg_st_loaded = "Loaded",
		ivp_cfg_st_deleted = "Deleted",
		ivp_cfg_st_exported = "Code ready (Ctrl+A, Ctrl+C)",
		ivp_cfg_st_imported = "Imported",
		ivp_cfg_st_invalid = "Invalid or broken code",
		ivp_cfg_st_empty = "No saved config selected",
		ivp_cfg_st_trunc = "Input field cut off code",
		ivp_slots_backup = "Slots Backup",
		ivp_presets_backup = "Presets Backup",
		ivp_group_full_configs = "Full Script Configs",
		ivp_fcfg_preset = "Profiles & saved configs",
		ivp_fcfg_preset_tip = "Built-in profiles (Standard, Legit, Rage) and your saved full configs. Keybinds and auto-update settings are never overwritten.",
		ivp_fcfg_empty = "No saved configs",
		ivp_fcfg_load = "Apply selected profile",
		ivp_fcfg_name = "Profile name",
		ivp_fcfg_name_tip = "Name for saving your full config or sharing it as an IVP2 code.",
		ivp_fcfg_save = "Save full config & code",
		ivp_fcfg_delete = "Delete selected",
		ivp_fcfg_include_slots = "Include Combo Slots (1-12)",
		ivp_fcfg_include_slots_tip = "When ON, exported and imported IVP2 codes also transfer all 12 combo builder slots. Built-in profiles keep your current slots.",
		ivp_fcfg_code = "Full code IVP2 (Ctrl+C / Ctrl+V)",
		ivp_fcfg_code_tip = "Save or Export fills this field (Ctrl+A, Ctrl+C). Paste an IVP2 code and click Import. Very long codes are also saved to invoker_pro_full_export.txt.",
		ivp_fcfg_export = "Export full config (IVP2)",
		ivp_fcfg_import = "Import full config",
		ivp_fcfg_status = "Status: ready",
		ivp_fcfg_st_saved = "Saved",
		ivp_fcfg_st_loaded = "Applied",
		ivp_fcfg_st_deleted = "Deleted",
		ivp_fcfg_st_builtin_del = "Built-in profiles cannot be deleted",
		ivp_fcfg_st_exported = "Code ready (Ctrl+A, Ctrl+C)",
		ivp_fcfg_st_file_export = "Long code: saved to invoker_pro_full_export.txt",
		ivp_fcfg_st_imported = "Imported",
		ivp_fcfg_st_invalid = "Invalid or broken IVP2 code",
		ivp_fcfg_st_empty = "No profile selected",
		ivp_fpresets_backup = "Full Configs Backup",
		ivp_cfg_rename = "Rename selected",
		ivp_cfg_st_renamed = "Renamed",
		ivp_cfg_st_name_empty = "Enter a new name first",
		ivp_cfg_st_builtin_ren = "Standard config cannot be renamed",
		ivp_cfg_st_name_exists = "A config with this name already exists",
		ivp_fcfg_rename = "Rename selected",
		ivp_fcfg_st_renamed = "Renamed",
		ivp_fcfg_st_name_empty = "Enter a new name first",
		ivp_fcfg_st_builtin_ren = "Built-in profiles cannot be renamed",
		ivp_fcfg_st_name_exists = "A profile with this name already exists",
		ivp_hud_dyn_crafted_on = "Cast D/F: ON",
		ivp_hud_dyn_crafted_off = "Cast D/F: OFF",
		ivp_group_update = "Auto Update",
		ivp_upd_mode = "Mode",
		ivp_upd_mode_tip = "Ask: shows a compact card with changelog and choice. Auto: installs silently in main menu. Off: manual check only.",
		ivp_upd_m_ask = "Ask me",
		ivp_upd_m_auto = "Auto",
		ivp_upd_m_off = "Off",
		ivp_upd_status_lbl = "v3.0.0",
		ivp_upd_check = "Check / Update",
		ivp_upd_check_tip = "Check GitHub for a newer version and open the update card if available.",
		ivp_upd_changelog = "What's New",
		ivp_upd_changelog_tip = "Open a compact summary of changes for the current or available version.",
		ivp_upd_reload = "Reload Scripts",
		ivp_upd_reload_tip = "Reload Umbrella scripts now to apply the downloaded update.",
		ivp_upd_st_idle = "%s (latest)",
		ivp_upd_st_checking = "%s (checking...)",
		ivp_upd_st_downloading = "Downloading %s...",
		ivp_upd_st_avail = "Available: %s",
		ivp_upd_st_ready = "Installed %s (reload)",
		ivp_upd_st_err = "%s (no response)",
		ivp_upd_st_nowrite = "%s (write error)",
		ivp_upd_st_off = "%s (auto off)",
		ivp_upd_st_dup = "%s (duplicates: %d)",
		ivp_upd_card_title = "Better Invoker",
		ivp_upd_card_sub_avail = "Update available",
		ivp_upd_card_sub_done = "Updated",
		ivp_upd_card_sub_cur = "What's new",
		ivp_upd_card_dl = "Downloading update...",
		ivp_upd_card_ready = "Update installed. Reload scripts to apply.",
		ivp_upd_card_fallback = "Stability fixes and small improvements.",
		ivp_upd_btn_update = "Update",
		ivp_upd_btn_later = "Later",
		ivp_upd_btn_skip = "Skip",
		ivp_upd_btn_reload = "Reload now",
		ivp_upd_btn_ok = "Got it",
		ivp_upd_toast_ready = "[Better Invoker] Updated to %s! Reloading...",
		ivp_upd_toast_avail = "[Better Invoker] New version %s is available",
		ivp_upd_toast_latest = "[Better Invoker] Already on the latest version (%s)",
		ivp_upd_toast_dedup = "[Better Invoker] Removed %d duplicate copy(ies), kept invoker_pro.lua. If they return, clean C:\\Umbrella\\scripts",
		ivp_upd_toast_dedup_lock = "[Better Invoker] Found %d duplicate script file(s) in scripts/ that could not be removed automatically. Delete extra invoker_pro*.lua files manually.",
		ivp_items_before_tornado = "Use Before Tornado",
		ivp_items_before_tornado_tip = "Always cast checked items before Tornado instead of saving them for landing catch or waiting behind Tornado.",
		ivp_root_in_hex = "Use Root in Hex",
		ivp_root_in_hex_tip = "Allow stacking Rod of Atos / Gleipnir on an already hexed target instead of saving the root until Hex ends.",
		ivp_icon_style = "Spell Icon Style",
		ivp_icon_style_tip = "Choose Classic or Immortal spell icons (Sun Strike, Cataclysm, Tornado, Deafening Blast, Alacrity) for HUD panels and indicators.",
		ivp_icon_classic = "Classic",
		ivp_icon_immortal = "Immortal",
		ivp_ss_time_offset = "SS Timing Offset",
		ivp_ss_time_offset_tip = "Fine-tune Auto Sun Strike impact timing (negative = cast earlier, positive = wait slightly longer).",
		ivp_cata_time_offset = "Cataclysm Timing Offset",
		ivp_cata_time_offset_tip = "Fine-tune Auto Cataclysm impact timing (negative = cast earlier, positive = wait slightly longer).",
		ivp_gear_ss_vis = "SS Visuals & Lethal Alerts",
		ivp_ss_lethal_hp = "Lethal / Remaining HP on Enemy Bar",
		ivp_ss_lethal_hp_tip = "Show LETHAL badge or remaining HP after Sun Strike above enemy hero health bars (works even when Auto-SS is off).",
		ivp_ss_hp_only_lethal = "Show Only When Lethal",
		ivp_ss_hp_only_lethal_tip = "Hide the HP badge unless Sun Strike deals lethal damage (including cooldown countdown when on CD).",
		ivp_ss_hp_scale = "HP Badge Scale",
		ivp_ss_hp_off_y = "HP Badge Y Offset",
		ivp_ss_predict_ring = "Predict Landing Circle",
		ivp_ss_predict_ring_tip = "Draw the predicted Sun Strike impact zone on the ground under moving or controlled enemies.",
		ivp_ss_predict_style = "Circle Style",
		ivp_ss_ring_solid = "Solid",
		ivp_ss_ring_glow = "Glow",
		ivp_ss_ring_dotted = "Dotted",
		ivp_ss_predict_only_lethal = "Circle Only When Lethal",
		ivp_ss_predict_only_lethal_tip = "Draw the predicted Sun Strike circle only if Sun Strike is lethal for that hero.",
		ivp_ss_predict_color = "Circle Color",
		ivp_ss_notif_enable = "Lethal SS Alerts",
		ivp_ss_notif_enable_tip = "Notify when a visible enemy hero can be killed by Sun Strike while SS is ready (great for Legit play).",
		ivp_ss_notif_side = "Side Clickable Notification",
		ivp_ss_notif_side_tip = "Show native side toast alert (clicking it jumps camera to target).",
		ivp_ss_notif_chat = "Local Chat Alert",
		ivp_ss_notif_chat_tip = "Print a client-only lethal alert line in chat.",
		ivp_ss_notif_dur = "Alert Duration",
		ivp_ss_notif_until_min = "Disable Alerts After (min)",
		ivp_ss_notif_until_min_tip = "Automatically stop lethal alerts after this match minute (0 = always active).",
		ivp_ss_notif_tag = "LETHAL SS",
		ivp_ss_notif_chat_fmt = "[Better Invoker] Sun Strike lethal on %s (%d HP)",
	},
	ru = {
		ivp_group_hero = "Настройки героя",
		ivp_group_items = "Настройки предметов",
		ivp_group_orbs = "Настройки переключателя",
		ivp_group_cd_panel = "Панель перезарядок",
		ivp_group_builder = "Комбо билдер",
		ivp_group_combo_bar = "Панель комбо",
		ivp_group_interrupt = "Настройки прерывания",
		ivp_group_assist = "Спасение и логи",
		ivp_group_slot_binds = "Быстрый выбор слота",
		ivp_group_self_binds = "Применение на себя",
		ivp_group_spell_binds = "Предварительный каст",
		ivp_group_target = "Выбор цели",
		ivp_group_hitrun = "Атака и движение",
		ivp_group_units = "Контроллер юнитов",
		ivp_group_hud_ind = "Индикатор способностей и предметов",
		ivp_enable = "Включить",
		ivp_enable_tip = "Главный переключатель Invoker Pro.",
		ivp_gear_extra = "Динамика и тайминги",
		ivp_debug = "Подробный лог",
		ivp_debug_tip = "Пишет в лог шаги инвока, комбо и таймингов.",
		ivp_manual_pause = "Пауза после ручного приказа",
		ivp_manual_pause_tip = "Приостановка автосфер после нажатия ваших способностей или сфер.",
		ivp_timing_offset = "Коррекция тайминга ветров",
		ivp_timing_offset_tip = "Точная подстройка падения под ветра/Еул (отрицательное = раньше).",
		ivp_combo_speed = "Скорость комбо",
		ivp_combo_speed_tip = "Быстрая = мгновенный бурст и инвок (по умолчанию); Обычная = сбалансированный ритм; Плавная = размеренный каст для макс. контроля. Можно задать отдельно на каждый слот в Билдере.",
		ivp_spd_fast = "Быстрая (Бурст)",
		ivp_spd_normal = "Обычная",
		ivp_spd_smooth = "Плавная (Контроль)",
		ivp_hud_spd_auto = "Скор: Общая",
		ivp_hud_spd_fast = "Скор: Быстр.",
		ivp_hud_spd_normal = "Скор: Обычн.",
		ivp_hud_spd_smooth = "Скор: Плавн.",
		ivp_inv_ctrl_toggle = "Переключать предметы по Ctrl + ЛКМ",
		ivp_inv_ctrl_toggle_tip = "Не дает случайно отключить предмет при перетаскивании слотов в инвентаре. Зажми Ctrl и кликни по предмету для переключения.",
		ivp_panels_ctrl_drag = "Двигать панели только с Ctrl",
		ivp_panels_ctrl_drag_tip = "Защищает панель перезарядок, панель комбо и билдер от случайного сдвига мышкой без зажатого Ctrl.",
		ivp_smart_tornado = "Умное Tornado",
		ivp_smart_tornado_tip = "Не поднимает цель в ветра, если союзники рядом уже бьют врага.",
		ivp_tornado_escape_check = "Сайленс/Хекс до Tornado",
		ivp_tornado_escape_check_tip = "Если у врага готов эскейп/BKB и доступен Хекс/Орчид, жмет контроль до ветров.",
		ivp_smart_dyn_ss = "Умный Sun Strike в Динамике",
		ivp_smart_dyn_ss_tip = "В Динамике кидает СС только под контроль, ветра или замедление стенкой и снэпом.",
		ivp_dyn_spells = "Заклинания в Динамике",
		ivp_dyn_spells_tip = "Какие способности разрешены в динамическом комбо.",
		ivp_fog_combo_time = "Память цели в тумане",
		ivp_fog_combo_time_tip = "Сколько секунд продолжать тайминги и AoE касты в последнюю точку после ухода цели в туман войны.",
		ivp_fog_chase = "Идти в туман за целью",
		ivp_fog_chase_tip = "Разрешить авто-сближению заходить в туман без вижна при удержании комбо.",
		ivp_combo_key = "Клавиша комбо",
		ivp_combo_key_tip = "Удерживайте для выполнения выбранного комбо по цели.",
		ivp_cursor_key = "Комбо по курсору",
		ivp_cursor_key_tip = "Удерживайте для прокаста в точку под курсором.",
		ivp_gear_cursor = "Наведение курсора",
		ivp_cursor_follow = "Следовать за курсором",
		ivp_cursor_follow_tip = "Обновлять точку в реальном времени вместо фиксации при нажатии.",
		ivp_precast_mode = "Режим предвар. каста",
		ivp_precast_mode_tip = "Автоматически вызывать стартовые спеллы выбранного слота.",
		ivp_precast_off = "Выкл",
		ivp_precast_key_mode = "Клавиша",
		ivp_precast_auto = "Всегда",
		ivp_precast_smart = "Авто (в бою)",
		ivp_precast_key = "Клавиша предвар. каста",
		ivp_precast_key_tip = "Готовит стартовые спеллы при нажатии или удержании. В Динамике при нажатии рядом с врагом подбирает пару именно под его готовые эскейпы, БКБ и диспелы.",
		ivp_precast_d = "Предвар. каст в D",
		ivp_precast_d_tip = "Ставить первый спелл комбо именно в слот D при подготовке.",
		ivp_cast_crafted = "Кастовать, если создано",
		ivp_cast_crafted_tip = "В Динамике сначала тратит подходящие готовые спеллы из D/F.",
		ivp_cast_crafted_disabled = "Кидать созданные, даже если выкл.",
		ivp_cast_crafted_disabled_tip = "В Динамике кастует спеллы, которые уже в слотах D/F, даже если они выключены в списке Динамики. Выключенные спеллы не инвокаются.",
		ivp_aoe_cluster = "AoE-наведение на группу",
		ivp_aoe_cluster_tip = "Смещать Tornado, EMP, Meteor и Blast в сторону соседних врагов, чтобы задевать нескольких. Выключи для точного соло-килла строго в цель.",
		ivp_continue_dynamic = "Переключить на динамическое",
		ivp_continue_dynamic_tip = "Продолжать динамическим комбо после завершения слота 1-12.",
		ivp_items_enable = "Использование предметов",
		ivp_items_enable_tip = "Разрешает автокаст предметов внутри комбо.",
		ivp_gear_item_cond = "Условия предметов",
		ivp_bkb_enemies = "BKB мин врагов рядом",
		ivp_bkb_enemies_tip = "Сколько врагов рядом нужно для авто-нажатия BKB в комбо.",
		ivp_bkb_hp = "BKB при ХП ниже",
		ivp_bkb_hp_tip = "Также нажимать BKB, если здоровье упало ниже этого процента.",
		ivp_hex_no_overlap = "Не перебивать контроль Хексом",
		ivp_hex_no_overlap_tip = "Чейнить Hex в конец стана или ветров без наложения.",
		ivp_mhammer_control_only = "Хаммер/Старфордж только под контроль",
		ivp_mhammer_control_only_tip = "В Динамике и умных предметах не ченнелит Хаммер/Старфордж в бегущую цель.",
		ivp_refresher_min_cd = "Refresher мин спеллов в КД",
		ivp_refresher_min_cd_tip = "Жать Refresher только если столько способностей на перезарядке.",
		ivp_blink_safe_dist = "Отступ блинка от цели",
		ivp_blink_safe_dist_tip = "На каком расстоянии от врага останавливаться после блинка.",
		ivp_items = "Атакующие предметы",
		ivp_items_tip = "Перетаскивайте для приоритета; клик включает или отключает.",
		ivp_self_items = "Командные и сейв предметы",
		ivp_self_items_tip = "Защитные предметы, используемые в комбо по условиям.",
		ivp_linkens = "Сбитие Линки",
		ivp_linkens_tip = "Приоритет предметов и Cold Snap для сбивания Linken's Sphere перед комбо.",
		ivp_auto_orbs = "Авто-переключение сфер",
		ivp_auto_orbs_tip = "Возвращает 3 сферы после каста и переключает Quas/Wex/Exort.",
		ivp_gear_orbs = "Пороги и возврат сфер",
		ivp_default_orb = "Дефолт сферы после каста",
		ivp_default_orb_tip = "Какие 3 сферы возвращать автоматически после кастов и тычек.",
		ivp_orb_def_e = "Exort (Урон тычки)",
		ivp_orb_def_q = "Quas (Реген)",
		ivp_orb_def_w = "Wex (Скорость)",
		ivp_orb_def_none = "Не возвращать",
		ivp_default_orb_delay = "Задержка возврата",
		ivp_default_orb_delay_tip = "Через сколько секунд простоя (герой стоит, не атакует и ХП выше порога Quas) возвращать дефолтные сферы после кастов и ручных сфер.",
		ivp_orb_user_delay = "Задержка после ордера пользователя",
		ivp_orb_user_delay_tip = "Полная пауза любых авто-сфер (включая Wex при беге, Exort при атаке и Quas) после ручных нажатий Q/W/E, Invoke или каста спеллов/предметов.",
		ivp_quas_hp = "Quas при ХП ниже",
		ivp_quas_hp_tip = "Включать три Quas при здоровье ниже порога.",
		ivp_wex_walk = "Время бега для Wex",
		ivp_wex_walk_tip = "Сколько идти без остановки перед включением трех Wex.",
		ivp_exort_attack = "Exort при атаке",
		ivp_exort_attack_tip = "Мгновенно ставить три Exort в момент атаки.",
		ivp_orb_mode = "Тип работы",
		ivp_orb_mode_tip = "Когда разрешено менять сферы автоматически.",
		ivp_orb_outside = "Вне комбо",
		ivp_orb_always = "Всегда",
		ivp_orb_combo = "В комбо",
		ivp_orb_allowed = "Сферы для переключения",
		ivp_orb_allowed_tip = "Какие сферы разрешено включать автоматически.",
		ivp_cd_panel = "Включить панель",
		ivp_cd_panel_tip = "Отображает заклинания Инвокера и их перезарядки.",
		ivp_cd_scale = "Размер",
		ivp_cd_style = "Стиль иконки",
		ivp_style_classic = "Классика",
		ivp_style_rounded = "Закругленный",
		ivp_style_titan = "Титан",
		ivp_cd_click_invoke = "Клик для создания",
		ivp_cd_click_invoke_tip = "Левый клик по иконке сразу инвокает спелл.",
		ivp_cd_orient = "Ориентация",
		ivp_cd_orient_h = "Горизонтально",
		ivp_cd_orient_v = "Вертикально",
		ivp_cd_orient_g = "Сетка 2x5",
		ivp_cd_format = "Формат",
		ivp_cd_fmt_compact = "Компактный",
		ivp_cd_fmt_extended = "Расширенный (сферы и D/F)",
		ivp_cd_filter = "Типы способностей",
		ivp_cd_flt_any = "Любой",
		ivp_cd_flt_cd = "Только в КД",
		ivp_cd_show_cd = "Показывать таймеры КД",
		ivp_hide_under_menu = "Скрывать при открытом меню",
		ivp_builder_key = "Открыть Комбо Билдер",
		ivp_builder_key_tip = "Открывает или скрывает редактор 12 слотов комбо на экране.",
		ivp_builder_scale = "Размер",
		ivp_slot_count = "Слотов в комбо",
		ivp_slot_count_tip = "Сколько слотов доступно для настройки и показа (до 12).",
		ivp_reset_combos = "Сбросить до стандартных комбо",
		ivp_combo_bar = "Включить панель комбо",
		ivp_combo_bar_tip = "Компактная полоска на экране для выбора активного слота.",
		ivp_combo_bar_scale = "Размер",
		ivp_combo_bar_status = "Показывать статус каста",
		ivp_combo_bar_preview = "Иконки очереди слота",
		ivp_auto_interrupt = "Прерывать способности",
		ivp_auto_interrupt_tip = "Автоматически сбивает вражеские касты и телепорты рядом.",
		ivp_interrupt_spells = "Способности для прерывания",
		ivp_interrupt_spells_tip = "Приоритет Cold Snap и Tornado для сбивания.",
		ivp_interrupt_tp = "Сбитие телепортов",
		ivp_interrupt_channels = "Прерывать способности",
		ivp_interrupt_invoke = "Инвокать для сбития",
		ivp_interrupt_invoke_tip = "Автоматически набирать Cold Snap или Tornado, если их нет в D/F.",
		ivp_auto_ghost_hp = "Авто Ghost Walk при лоу ХП",
		ivp_auto_ghost_hp_tip = "Срочно нажимает Ghost Walk при критическом здоровье рядом с врагом.",
		ivp_gear_ghost = "Порог спасения",
		ivp_ghost_hp_pct = "Срабатывать ниже ХП",
		ivp_ghost_wex_after = "Включать Wex после инвиза",
		ivp_def_tornado = "Сейв Tornado при преследовании",
		ivp_def_tornado_tip = "Поднимает одиночного врага в ветра, если вас догоняют на лоу ХП без союзников.",
		ivp_gear_def_tornado = "Настройки сейв-ветров",
		ivp_def_tornado_hp = "Ниже ХП героя",
		ivp_def_tornado_range = "Дистанция врага",
		ivp_switch_enable = "Переключатель комбо",
		ivp_switch_enable_tip = "Перелистывание слотов комбо клавишами Вперёд/Назад или колесом мыши.",
		ivp_gear_switch = "Настройки переключателя",
		ivp_switch_next = "Следующее комбо",
		ivp_switch_next_tip = "Переключить на следующий слот. Удержание плавно листает дальше.",
		ivp_switch_prev = "Предыдущее комбо",
		ivp_switch_prev_tip = "Переключить на предыдущий слот. Удержание плавно листает дальше.",
		ivp_bind_switch_next_name = "Invoker Pro: След. комбо",
		ivp_bind_switch_prev_name = "Invoker Pro: Пред. комбо",
		ivp_switch_wrap = "Листать по кругу",
		ivp_switch_wrap_tip = "Переходить с последнего слота на первый и обратно.",
		ivp_switch_skip_empty = "Пропускать пустые слоты",
		ivp_switch_skip_empty_tip = "Перескакивать слоты без настроенных способностей.",
		ivp_switch_include_dyn = "Включать Динамик [D]",
		ivp_switch_include_dyn_tip = "Включать динамическое комбо (D) в цикл перелистывания.",
		ivp_switch_wheel = "Колесо мыши",
		ivp_switch_wheel_tip = "Листать слоты колесом мыши без зума камеры.",
		ivp_switch_wheel_off = "Выкл",
		ivp_switch_wheel_ctrl = "Ctrl + колесо",
		ivp_switch_wheel_alt = "Alt + колесо",
		ivp_switch_wheel_bar = "Над панелью слотов",
		ivp_switch_hold_delay = "Задержка удержания",
		ivp_switch_hold_delay_tip = "Пауза в миллисекундах перед началом автопрокрутки при удержании клавиши.",
		ivp_switch_hold_speed = "Скорость прокрутки",
		ivp_switch_hold_speed_tip = "Интервал в миллисекундах между переключениями при удержании.",
		ivp_switch_toast = "Мини-бейдж у курсора",
		ivp_switch_toast_tip = "На секунду показывать выбранный слот и иконки рядом с курсором.",
		ivp_slot_bind_d = "Выбрать Динамик D",
		ivp_slot_bind_1 = "Слот #1",
		ivp_slot_bind_2 = "Слот #2",
		ivp_slot_bind_3 = "Слот #3",
		ivp_slot_bind_4 = "Слот #4",
		ivp_slot_bind_5 = "Слот #5",
		ivp_slot_bind_6 = "Слот #6",
		ivp_slot_bind_7 = "Слот #7",
		ivp_slot_bind_8 = "Слот #8",
		ivp_slot_bind_9 = "Слот #9",
		ivp_slot_bind_10 = "Слот #10",
		ivp_slot_bind_11 = "Слот #11",
		ivp_slot_bind_12 = "Слот #12",
		ivp_bind_self_ghost = "Ghost Walk",
		ivp_gear_self_ghost = "Настройки Ghost Walk",
		ivp_self_ghost_wex = "Ставить три Wex после инвиза",
		ivp_bind_self_alacrity = "Alacrity на себя",
		ivp_spell_bind_quick = "Быстрый каст после Invoke",
		ivp_spell_bind_quick_tip = "Сразу применяет заклинание в курсор или врага после инвока.",
		ivp_sb_mode_lbl = "Режим нажатия",
		ivp_sb_mode_global = "Как в общей настройке",
		ivp_sb_mode_cast = "Всегда быстро кастовать",
		ivp_sb_mode_inv = "Только набрать",
		ivp_sb_wall_angled = "Умная стенка под углом",
		ivp_sb_cold_snap = "Cold Snap",
		ivp_sb_ice_wall = "Ice Wall",
		ivp_sb_emp = "EMP",
		ivp_sb_tornado = "Tornado",
		ivp_sb_alacrity = "Alacrity",
		ivp_sb_deafening_blast = "Deafening Blast",
		ivp_sb_sun_strike = "Sun Strike",
		ivp_sb_cataclysm = "Cataclysm",
		ivp_sb_chaos_meteor = "Chaos Meteor",
		ivp_sb_forge_spirit = "Forge Spirit",
		ivp_target_style = "Стиль",
		ivp_target_locked = "Фиксированная",
		ivp_target_free = "Ближе к курсору",
		ivp_target_radius = "Радиус поиска",
		ivp_target_indicator = "Индикатор цели",
		ivp_gear_target_ind = "Настройки индикатора цели",
		ivp_target_ind_size = "Размер кольца",
		ivp_target_ind_alpha = "Прозрачность",
		ivp_target_ind_color = "Цвет кольца",
		ivp_target_tracer = "Трейсер к цели",
		ivp_target_tracer_tip = "Лёгкая полупрозрачная линия от Инвокера к зафиксированной цели в файте.",
		ivp_target_works_on = "Работает на",
		ivp_target_works_on_tip = "Дополнительные цели для комбо (иллюзии, клоны, медведь).",
		ivp_target_unsafe = "Небезопасный выбор",
		ivp_target_unsafe_tip = "Брать ближайшего к герою врага даже далеко от курсора.",
		ivp_no_target_mode = "Если нет цели",
		ivp_no_target_move = "Переместиться к курсору",
		ivp_no_target_idle = "Не двигаться",
		ivp_hitrun = "Включено",
		ivp_hitrun_tip = "Смещаться между тычками при удержании комбо по цели.",
		ivp_attack_in_combo = "Атака в комбо",
		ivp_move_style = "Стиль движения",
		ivp_move_enemy = "К цели",
		ivp_move_cursor = "К курсору",
		ivp_move_none = "Не передвигаться",
		ivp_keep_distance = "Сохранять дистанцию %",
		ivp_kiting = "Кайтинг",
		ivp_kiting_tip = "Отходить на дистанцию атаки между тычками, если враг подошел вплотную.",
		ivp_unit_control = "Юниты в комбо",
		ivp_unit_control_tip = "Управлять Форжами и иллюзиями во время комбо.",
		ivp_unit_types = "Типы юнитов",
		ivp_unit_attack = "Атаковать цель комбо",
		ivp_unit_utility = "Микро-помощь Форжей",
		ivp_unit_utility_tip = "Сбитие сна Бейна и развод Форжей по сторонам вокруг цели.",
		ivp_gear_unit_util = "Функции Форжей",
		ivp_forge_wake_nightmare = "Будить союзников от сна Бейна",
		ivp_inv_item_badges = "Индикатор предметов (Вкл/Выкл в инвентаре)",
		ivp_inv_item_badges_tip = "Кликабельные кнопки Вкл/Выкл прямо на слотах предметов справа снизу.",
		ivp_hud_ability_ind = "Способности над героем (D/F)",
		ivp_hud_ability_ind_tip = "Показывает иконки текущих слотов D/F и инвока над головой Инвокера.",
		ivp_gear_hud_ind = "Настройки индикатора над героем",
		ivp_hud_ind_scale = "Размер иконок",
		ivp_hud_ind_offset_y = "Смещение по вертикали",
		ivp_hud_ind_alpha = "Прозрачность",
		ivp_hud_ind_show_queue = "Показывать следующий инвок",
		ivp_hud_ind_only_combo = "Только во время комбо",
		ivp_inv_hotkey_toggle = "Переключение слота через Alt+Клик",
		ivp_inv_hotkey_toggle_tip = "Разрешить переключать Вкл/Выкл по Alt+ЛКМ на любом месте слота.",
		ivp_bind_combo_name = "Invoker Pro: Комбо",
		ivp_bind_cursor_name = "Invoker Pro: По курсору",
		ivp_bind_precast_name = "Invoker Pro: Предвар. каст",
		ivp_bind_builder_name = "Invoker Pro: Билдер",
		ivp_bind_slot_name = "Invoker Pro: Выбор слота",
		ivp_bind_self_name = "Invoker Pro: На себя",
		ivp_bind_spell_name = "Invoker Pro: Набрать спелл",
		ivp_hud_builder_title = "Конструктор комбо Invoker Pro",
		ivp_hud_dyn = "Динамик",
		ivp_hud_slot = "Слот",
		ivp_hud_timed = "Тайминг ветров",
		ivp_hud_strict = "Строгий (без пауз)",
		ivp_hud_smart_items_on = "Умные предметы: Вкл",
		ivp_hud_smart_items_off = "Предметы: Только слот",
		ivp_hud_clear = "Очистить",
		ivp_hud_palette = "Способности и предметы (ЛКМ добавить)",
		ivp_hud_queue = "Очередь комбо (ЛКМ зажать и тащить / ПКМ убрать)",
		ivp_hud_empty = "Слот пустой, нажмите на иконки ниже для сборки",
		ivp_hud_dyn_title = "Динамик комбо",
		ivp_hud_dyn_hint = "ЛКМ: вкл/выкл заклинание в Динамике",
		ivp_hud_dyn_all = "Вкл все",
		ivp_st_idle = "Готов",
		ivp_st_invoke = "Инвок",
		ivp_st_wait_lift = "Ждем ветра",
		ivp_st_wait_torn = "Полет ветров",
		ivp_hud_fow = "Туман",
		ivp_st_cast = "Каст",
		ivp_st_linken = "Сбитие Линки",
		ivp_st_done = "Бьем с руки",
		ivp_st_no_target = "Нет цели",
		ivp_st_channel = "Ченнелинг",
		ivp_badge_on = "Вкл",
		ivp_badge_off = "Выкл",
		ivp_sec_unit = "с",
		ivp_group_iw_farm = "Фарм через Ice Wall",
		ivp_iw_farm_enable = "Визуализация двойных кемпов",
		ivp_iw_farm_enable_tip = "Показывает рамку Ice Wall, круг позиции и стрелку разворота между парами кемпов на Radiant и Dire.",
		ivp_gear_iw_farm = "Настройки индикатора фарма",
		ivp_iw_farm_range = "Дистанция показа",
		ivp_iw_farm_range_tip = "Показывать точки фарма только в пределах этой дистанции от героя.",
		ivp_iw_farm_only_alive = "Только с видимыми крипами",
		ivp_iw_farm_only_alive_tip = "Скрывать точки, если рядом с кемпами сейчас нет видимых живых нейтралов.",
		ivp_iw_farm_color = "Цвет индикатора",
		ivp_iw_farm_alpha = "Прозрачность",
		ivp_gear_iw_farm_auto = "Правила авто-каста",
		ivp_iw_farm_auto_invoke = "Авто-инвок Ice Wall",
		ivp_iw_farm_auto_invoke_tip = "Автоматически набирает Ice Wall, когда вы встаете на точку фарма.",
		ivp_iw_farm_hammer = "Кастовать Meteor Hammer / Starforge",
		ivp_iw_farm_hammer_tip = "При фарме двойного кемпа автоматически кастует Meteor Hammer или Starforge по сведенным крипам.",
		ivp_iw_farm_auto_aggro = "Авто-агр и сведение кемпов",
		ivp_iw_farm_auto_aggro_tip = "Автоматически агрит оба кемпа с макс. дистанции атаки (работает без вардов), сводит их и кастует стенку с Хаммером.",
		ivp_iw_farm_hammer_order = "Порядок Хаммера и стенки",
		ivp_iw_farm_hammer_order_tip = "Авто выбирает Хаммер->Стенка на плотных спотах без станов и Стенка->Хаммер на широких спотах, авто-агре стенкой и против стан-крипов.",
		ivp_farm_ord_auto = "Авто (Умный)",
		ivp_farm_ord_mh_first = "Сначала Хаммер -> Стенка",
		ivp_farm_ord_wall_first = "Сначала Стенка -> Хаммер",
		ivp_iw_farm_finish_atk = "Добивать жирных крипов с руки",
		ivp_iw_farm_finish_atk_tip = "Если продолжать держать клавишу фарма после стенки и Хаммера, добивать с руки самых жирных и уходящих крипов.",
		ivp_farm_stand = "ВСТАТЬ",
		ivp_farm_turn = "ПОВЕРНИСЬ",
		ivp_farm_ready = "ГОТОВО",
		ivp_blink_mode = "Режим Blink в комбо",
		ivp_blink_mode_tip = "Когда можно автоматически нажимать Blink Dagger в комбо.",
		ivp_blink_off = "Выкл (только в слоте)",
		ivp_blink_init = "Только инициация (> 750)",
		ivp_blink_smart = "Умный в комбо",
		ivp_iw_farm_key = "Кнопка авто-фарма кемпов",
		ivp_iw_farm_key_tip = "Зажмите или нажмите (в режиме переключателя) рядом со спотом: сам заагрит кемпы с макс. ренджа под Wex, переключится на Exort, поставит Ice Wall и даст Meteor Hammer / Starforge.",
		ivp_iw_farm_key_mode = "Режим кнопки фарма",
		ivp_iw_farm_key_mode_tip = "Удержание: фармит пока зажата клавиша. Переключатель: нажмите один раз для полного цикла до зачистки кемпов; повторное нажатие или любое ручное действие героем сразу отменяет фарм.",
		ivp_farm_key_hold = "Удержание",
		ivp_farm_key_toggle = "Переключатель",
		ivp_bind_farm_name = "Invoker Pro: Фарм через Ice Wall",
		ivp_farm_move = "ПОЗИЦИЯ",
		ivp_farm_wall = "СТЕНКА",
		ivp_farm_hammer = "ХАММЕР",
		ivp_farm_aggro1 = "АГР 1",
		ivp_farm_aggro2 = "АГР 2",
		ivp_farm_bait = "ЖДЕМ СТАН",
		ivp_group_ss = "Авто Sun Strike",
		ivp_group_steal = "Стил боссов",
		ivp_group_cata = "Авто Cataclysm",
		ivp_ss_enable = "Включить авто Sun Strike",
		ivp_ss_enable_tip = "Автоматически инвокает и кастует Sun Strike по надежным целям.",
		ivp_ss_min_mana = "Минимум маны %",
		ivp_ss_with_scepter = "Обычный SS при Скипетре",
		ivp_ss_self_invoke = "Авто-инвок Sun Strike",
		ivp_ss_anti_overkill = "Защита от оверкилла",
		ivp_ss_anti_overkill_tip = "Не тратит Sun Strike, если союзники рядом уже гарантированно добивают цель.",
		ivp_ss_landing = "SS при приземлении",
		ivp_gear_ss_landing = "Настройки приземления",
		ivp_ss_land_tp = "Телепорты (TP)",
		ivp_ss_tp_start = "SS в старт TP (туман)",
		ivp_ss_tp_start_tip = "Кидает летальный Sun Strike прямо в точку начала телепорта врага (включая туман войны) с учетом пассивного регена ХП, не дожидаясь прилета на фонтан.",
		ivp_ss_land_cyclone = "Ветра / Еул / Астрал / Аегис",
		ivp_ss_land_lethal = "Ветра только под летальный урон",
		ivp_ss_land_lethal_tip = "Если включено, Авто Sun Strike в приземление после ветров, астрала и TP срабатывает только под летальный урон. TP с вражеской базы всегда пропускаются, а по прилетам на вышки в тумане без вижена каст идет только под летальный килл при включенной опции TP в тумане.",
		ivp_ss_controlled = "Цели в контроле и ченнелинге",
		ivp_gear_ss_ctrl = "Правила по контролю",
		ivp_ss_ctrl_mode = "Условие по контролю",
		ivp_ss_mode_always = "Всегда",
		ivp_ss_mode_lethal = "При летальном уроне",
		ivp_ss_mode_near = "Близко к летальному",
		ivp_ss_hard_always = "Всегда в долгий контроль",
		ivp_ss_channel = "Прерываемые касты",
		ivp_ss_moving = "Бегущие и стоячие цели",
		ivp_gear_ss_moving = "Фильтры предикта",
		ivp_ss_walk_time = "Время стабильного бега",
		ivp_ss_idle_time = "Время стояния на месте",
		ivp_ss_dodge_pause = "Пауза уклоняющегося после 2 промахов",
		ivp_ss_steady_check = "Фильтр ровного курса",
		ivp_ss_steady_check_tip = "Бьет Sun Strike по бегущему только при стабильном направлении и скорости без плавных поворотов.",
		ivp_cast_guard = "Отмена лишнего каста",
		ivp_cast_guard_tip = "Отменяет каст в кастпоинт, если цель умерла, ублинковалась или нажала Лотус, Контрспелл, Mirror Shield или БКБ.",
		ivp_gear_cast_guard = "Настройки отмены каста",
		ivp_cast_guard_aoe = "Отменять AoE при уходе цели",
		ivp_cast_guard_aoe_tip = "Отменяет каст по земле, если цель умерла или ублинковалась из зоны и других врагов там нет.",
		ivp_cast_guard_manual = "Отменять и ручные касты",
		ivp_cast_guard_manual_tip = "Также отменяет твои ручные направленные касты, если враг нажал отражение или БКБ во время замаха.",
		ivp_shield_smart = "Умный учет щитов и отражений",
		ivp_shield_smart_tip = "Учитывает Lotus Orb, Counterspell Антимага, Mirror Shield и точный остаток БКБ с временем прилета спелла.",
		ivp_umbrella_synergy = "Синергия с Umbrella (Dodger / KS)",
		ivp_umbrella_synergy_tip = "Аккуратно уступает приказам Dodger, Killstealer и Humanizer, отличая внешние скрипты от ручных кликов.",
		ivp_anti_init = "Анти-инициация",
		ivp_anti_init_tip = "Мгновенно контрит врагов, которые блинканулись/прыгнули в тебя или летят разбегом Баратрума.",
		ivp_gear_anti_init = "Настройки анти-инициации",
		ivp_anti_init_spells = "Приоритет реакций",
		ivp_anti_init_spells_tip = "Перетащи для задания порядка защитных реакций против инициаторов.",
		ivp_anti_init_radius = "Радиус угрозы",
		ivp_anti_init_allies = "Защищать союзников рядом",
		ivp_anti_init_allies_tip = "Реагирует и на прыжки/разбеги в ближайших союзников (удобно для саппорт-Инвокера).",
		ivp_anti_init_charge = "Перехват разбега Баратрума",
		ivp_anti_init_charge_tip = "Сбивает Charge of Darkness Баратрума, летящего в тебя или защищаемых союзников.",
		ivp_anti_init_invoke = "Авто-инвок реакции",
		ivp_anti_init_invoke_tip = "Разрешает инвокать выбранный скилл реакции, если его нет в слотах D/F.",
		ivp_ss_safety_rad = "Запрет авто SS рядом с врагом",
		ivp_ss_safety_rad_tip = "Отключает глобальный авто Sun Strike, если рядом есть вражеский герой.",
		ivp_ss_visual = "Круг Sun Strike на земле",
		ivp_ss_quick_bar = "Sun Strike под портретами (Top-Bar)",
		ivp_ss_quick_bar_tip = "Аккуратные кнопки под верхними портретами врагов (ЛКМ быстрый СС с предиктом, ПКМ блок авто-СС).",
		ivp_gear_ss_quick_bar = "Настройки кнопок SS",
		ivp_ss_quick_ctrl_rmb = "Ctrl + ПКМ для блока авто-СС",
		ivp_ss_quick_ctrl_rmb_tip = "Требовать зажатый Ctrl при ПКМ по кнопке под портретом для переключения OFF, чтобы не выключать случайно при ходьбе.",
		ivp_ss_quick_y_off = "Смещение по вертикали (Y)",
		ivp_ss_quick_y_off_tip = "Сдвигает кнопки Sun Strike под портретами выше или ниже, чтобы не перекрывать HUD-иконки Umbrella.",
		ivp_ss_quick_scale = "Размер кнопок",
		ivp_ss_quick_scale_tip = "Изменяет размер кнопок Sun Strike под верхними портретами.",
		ivp_ss_roshan = "Стил Рошана",
		ivp_ss_tormentor = "Стил Торментора",
		ivp_cata_enable = "Включить авто Cataclysm",
		ivp_cata_enable_tip = "Автоматически применяет Cataclysm, когда враги в контроле или подняты в ветрах.",
		ivp_cata_min_mana = "Минимум маны %",
		ivp_cata_mode = "Условие Cataclysm",
		ivp_cata_min_heroes = "Минимум врагов",
		ivp_cata_self_invoke = "Авто-инвок Cataclysm",
		ivp_cata_tornado = "Синхронизация с Tornado",
		ivp_cata_refresher = "Refresher после Cataclysm",
		ivp_group_ss_filter = "Фильтр скиллов (СС / Катаклизм)",
		ivp_ss_ally_skills = "Союзные сетапы",
		ivp_ss_ally_skills_tip = "Выберите, под какие способности и предметы союзников срабатывает Авто Sun Strike (и Cataclysm). Снятие галочки отключает только этот триггер, не добавляя врага в полный игнор.",
		ivp_ss_flt_empty_ally = "Союзные сетапы: в матче не найдены",
		ivp_ss_enemy_skills = "Вражеские ченнелинги",
		ivp_ss_enemy_skills_tip = "Выберите, по каким стоячим ченнел-скиллам врагов кидать Авто Sun Strike. Снятие галочки убирает каст только в этот ченнел, не мешая ТП, станам и добиваниям.",
		ivp_ss_flt_empty_enemy = "Вражеские ченнелинги: в матче не найдены",
		ivp_cata_use_skill_filter = "Учитывать в Авто Cataclysm",
		ivp_cata_use_skill_filter_tip = "Учитывать снятые галочки союзных сетапов (например, RP Магнуса) при срабатывании Авто Cataclysm.",
		ivp_act_cold_snap = "Cold Snap",
		ivp_act_ghost_walk = "Ghost Walk",
		ivp_act_ice_wall = "Ice Wall",
		ivp_act_emp = "EMP",
		ivp_act_tornado = "Tornado",
		ivp_act_alacrity = "Alacrity",
		ivp_act_sun_strike = "Sun Strike",
		ivp_act_cataclysm = "Cataclysm",
		ivp_act_forge_spirit = "Forge Spirit",
		ivp_act_chaos_meteor = "Chaos Meteor",
		ivp_act_deafening_blast = "Deafening Blast",
		ivp_act_hex = "Хекс",
		ivp_act_bloodthorn = "Бладторн",
		ivp_act_orchid = "Орчид",
		ivp_act_nullifier = "Нулифаер",
		ivp_act_ethereal = "Езериал",
		ivp_act_dagon = "Дагон",
		ivp_act_shiva = "Шива",
		ivp_act_veil = "Вейл",
		ivp_act_gleipnir = "Глейпнир",
		ivp_act_atos = "Атос",
		ivp_act_eul = "Еул",
		ivp_act_wind_waker = "Винд Вейкер",
		ivp_act_vessel = "Вессел",
		ivp_act_urn = "Урна",
		ivp_act_essence_distiller = "Дистиллятор",
		ivp_act_bloodslinger = "Бладслингер",
		ivp_act_meteor_hammer = "Метеор Хаммер",
		ivp_act_starforge = "Старфордж",
		ivp_act_crellas_crozier = "Посох Креллы",
		ivp_act_skypiercer = "Скайпирсер",
		ivp_act_caduceus = "Кадуцей",
		ivp_act_abyssal = "Абиссал",
		ivp_act_diffusal = "Диффуза",
		ivp_act_disperser = "Дисперсер",
		ivp_act_halberd = "Хальберда",
		ivp_act_harpoon = "Гарпун",
		ivp_act_force_staff = "Форс Стафф",
		ivp_act_hurricane_pike = "Пика",
		ivp_act_refresher = "Рефрешер",
		ivp_act_bkb = "БКБ",
		ivp_act_lotus = "Лотус",
		ivp_act_glimmer = "Глиммер",
		ivp_act_ghost = "Гост",
		ivp_act_bloodstone = "Бладстоун",
		ivp_act_blade_mail = "БМ",
		ivp_act_manta = "Манта",
		ivp_act_pipe = "Пайп",
		ivp_act_crimson = "Кримсон",
		ivp_act_solar = "Солар",
		ivp_act_mjollnir = "Мьельнир",
		ivp_act_blink = "Блинк",
		ivp_auto_dispel = "Авто-развеивание Tornado",
		ivp_auto_dispel_tip = "Автоматически снимает опасные баффы (Aeon Disk, Windrun, Ghost, ДД/Хаста) с врагов через Tornado.",
		ivp_gear_dispel = "Правила развеивания",
		ivp_dispel_invoke = "Авто-инвок Tornado",
		ivp_dispel_range = "Макс дистанция",
		ivp_auto_alacrity = "Умный авто-Alacrity",
		ivp_auto_alacrity_tip = "Автоматически баффает бьющего союзного кора или Инвокера в бою.",
		ivp_gear_alacrity = "Настройки Alacrity",
		ivp_alacrity_ally = "Баффать бьющего союзника",
		ivp_alacrity_priority = "Приоритет союзников",
		ivp_alacrity_priority_tip = "По списку берет порядок перетаскивания ниже. Макс. урон с руки выбирает среди включенных того, у кого выше полный урон с тычки (с баффами и плюсами).",
		ivp_alac_prio_list = "Порядок в списке (Drag & Drop)",
		ivp_alac_prio_dmg = "Макс. урон с руки",
		ivp_alacrity_targets = "Союзники и приоритет",
		ivp_alacrity_targets_tip = "Клик включает/выключает союзников или Форжа. Перетаскивайте иконки слева направо для приоритета (первый = главный). На себя Инвокер кидает сам, когда приоритетный союзник не бьет рядом.",
		ivp_alacrity_in_combo = "В комбо тоже баффать союзника",
		ivp_alacrity_in_combo_tip = "Когда комбо само кастует Alacrity, кидать его на подходящего приоритетного союзника/Форжа в радиусе вместо себя.",
		ivp_alacrity_invoke = "Авто-инвок Alacrity",
		ivp_alacrity_mana = "Минимум маны %",
		ivp_alacrity_min_start = "Начинать с минуты",
		ivp_alacrity_min_start_tip = "Минута игры, с которой начнет работать авто-Alacrity (0 = сразу со старта; в Турбо делится на 2 автоматически).",
		ivp_alacrity_min_end = "До минуты (0 = всегда)",
		ivp_alacrity_min_end_tip = "Необязательная конечная минута для авто-Alacrity (0 = работает до конца игры; в Турбо делится на 2).",
		ivp_ghost_purge_save = "Снять Dust / Сайленс перед Ghost Walk",
		ivp_ghost_purge_save_tip = "Автоматически жмет готовый Disperser, Manta или Lotus для снятия Dust, сайленса или рута прямо перед Ghost Walk.",
		ivp_neutrals_enable = "Нейтральные предметы",
		ivp_neutrals_enable_tip = "Разрешить скрипту автоматически использовать активные нейтральные предметы в комбо и для сейва.",
		ivp_gear_neutrals = "Правила нейтралок",
		ivp_neutral_save_hp = "Сейв-нейтралки ниже ХП",
		ivp_neutral_save_hp_tip = "Порог здоровья для защитных нейтралок и отталкивания Psychic Headband.",
		ivp_fallen_sky_control_only = "Fallen Sky только под контроль",
		ivp_fallen_sky_control_only_tip = "Применять Fallen Sky только под ветра, стан, хекс, рут или стенку.",
		ivp_neutral_off = "Атакующие нейтралки",
		ivp_neutral_off_tip = "Активные нейтральные предметы для урона и контроля в комбо (перетаскивайте для приоритета).",
		ivp_neutral_def = "Сейв и защитные нейтралки",
		ivp_neutral_def_tip = "Активные нейтралки для выживания, регена, маны и отталкивания врагов.",
		ivp_act_fallen_sky = "Fallen Sky",
		ivp_act_jidi_pollen_bag = "Jidi Pollen Bag",
		ivp_act_crippling_crossbow = "Crippling Crossbow",
		ivp_act_brick = "Кирпич",
		ivp_act_heavy_blade = "Heavy Blade",
		ivp_act_demonicon = "Book of the Dead",
		ivp_act_riftshadow_prism = "Riftshadow Prism",
		ivp_act_kobold_cup = "Kobold Cup",
		ivp_act_minotaur_horn = "Minotaur Horn",
		ivp_act_psychic_headband = "Psychic Headband",
		ivp_act_idol_of_screeauk = "Idol of Scree'Auk",
		ivp_act_ash_legion_shield = "Ash Legion Shield",
		ivp_act_metamorphic_mandible = "Metamorphic Mandible",
		ivp_act_seeds_of_serenity = "Seeds of Serenity",
		ivp_act_polliwog_charm = "Polliwog Charm",
		ivp_act_mana_draught = "Mana Draught",
		ivp_act_flicker = "Flicker",
		ivp_combo_end_ghost = "Ghost Walk в конце комбо",
		ivp_combo_end_ghost_tip = "Автоматически уходить в Ghost Walk после завершения или отпускания комбо.",
		ivp_gear_ceg = "Условия Ghost Walk после комбо",
		ivp_ceg_off = "Выкл",
		ivp_ceg_done = "После завершения комбо",
		ivp_ceg_lowhp = "При лоу ХП после комбо",
		ivp_ceg_always = "Всегда после прокаста",
		ivp_combo_end_ghost_hp = "Срабатывать ниже ХП",
		ivp_combo_end_ghost_wex = "Включать три Wex после инвиза",
		ivp_forge_spread = "Разводить Форжей по сторонам",
		ivp_forge_spread_tip = "Расставляет Форжей под разными углами вокруг цели, чтобы их было сложнее убить одним AoE.",
		ivp_ss_in_invis = "Кастовать в инвизе",
		ivp_ss_in_invis_tip = "Разрешает авто Sun Strike и Cataclysm кастоваться даже в невидимости (сбивает инвиз).",
		ivp_ss_cam_move = "Перенос камеры",
		ivp_ss_cam_move_tip = "Переносит камеру к точке Auto Sun Strike за пределами экрана перед кастом.",
		ivp_gear_ss_cam = "Настройки камеры",
		ivp_ss_cam_only = "SS только в пределах камеры",
		ivp_ss_cam_only_tip = "Кастовать авто SS только если цель в области камеры; с переносом сначала сдвигает камеру.",
		ivp_ss_cam_return = "Вернуть камеру после SS",
		ivp_ss_cam_return_tip = "Возвращает камеру обратно после приземления Sun Strike; ручной сдвиг камеры отменяет возврат.",
		ivp_ss_cam_return_delay = "Задержка возврата",
		ivp_ss_cam_return_delay_tip = "Сколько секунд после приземления Sun Strike ждать перед возвратом камеры.",
		ivp_ss_cam_cd = "КД переноса камеры",
		ivp_ss_cam_cd_tip = "Минимальная пауза в секундах между автопереносами камеры за экран.",
		ivp_group_configs = "Конфиги комбо",
		ivp_cfg_preset = "Сохранённые конфиги",
		ivp_cfg_preset_tip = "Список ваших сохранённых конфигов слотов комбо.",
		ivp_cfg_empty = "Нет сохранённых",
		ivp_cfg_load = "Загрузить выбранный",
		ivp_cfg_name = "Название конфига",
		ivp_cfg_name_tip = "Имя конфига для сохранения и передачи друзьям.",
		ivp_cfg_save = "Сохранить конфиг и код",
		ivp_cfg_delete = "Удалить выбранный",
		ivp_cfg_code = "Код конфига (Ctrl+C / Ctrl+V)",
		ivp_cfg_code_tip = "Сохранение или экспорт заполняют поле (Ctrl+A, Ctrl+C скопировать). Вставьте код IVP1 и нажмите Импортировать.",
		ivp_cfg_export = "Получить код текущих слотов",
		ivp_cfg_import = "Импортировать по коду",
		ivp_cfg_status = "Статус: готов",
		ivp_cfg_st_saved = "Сохранено",
		ivp_cfg_st_loaded = "Загружено",
		ivp_cfg_st_deleted = "Удалено",
		ivp_cfg_st_exported = "Код готов (Ctrl+A, Ctrl+C)",
		ivp_cfg_st_imported = "Импортировано",
		ivp_cfg_st_invalid = "Неверный или битый код",
		ivp_cfg_st_empty = "Нет выбранного конфига",
		ivp_cfg_st_trunc = "Поле ввода обрезало код",
		ivp_slots_backup = "Резерв слотов",
		ivp_presets_backup = "Резерв конфигов",
		ivp_group_full_configs = "Полные конфиги",
		ivp_fcfg_preset = "Профили и конфиги",
		ivp_fcfg_preset_tip = "Встроенные профили (Standard, Legit, Rage) и ваши полные конфиги. Бинды клавиш и режим автообновления никогда не перезаписываются.",
		ivp_fcfg_empty = "Нет сохранённых",
		ivp_fcfg_load = "Применить выбранный",
		ivp_fcfg_name = "Название профиля",
		ivp_fcfg_name_tip = "Имя для сохранения полного конфига и отправки кода IVP2.",
		ivp_fcfg_save = "Сохранить и создать код",
		ivp_fcfg_delete = "Удалить выбранный",
		ivp_fcfg_include_slots = "Включать слоты комбо (1-12)",
		ivp_fcfg_include_slots_tip = "При включении код IVP2 также переносит все 12 слотов комбо-билдера. Встроенные профили не трогают ваши слоты.",
		ivp_fcfg_code = "Полный код IVP2 (Ctrl+C / Ctrl+V)",
		ivp_fcfg_code_tip = "Сохранение и экспорт заполняют поле (Ctrl+A, Ctrl+C). Вставьте код IVP2 и нажмите Импортировать. Длинный код также пишется в invoker_pro_full_export.txt.",
		ivp_fcfg_export = "Экспортировать (IVP2)",
		ivp_fcfg_import = "Импортировать конфиг",
		ivp_fcfg_status = "Статус: готов",
		ivp_fcfg_st_saved = "Сохранено",
		ivp_fcfg_st_loaded = "Применено",
		ivp_fcfg_st_deleted = "Удалено",
		ivp_fcfg_st_builtin_del = "Встроенный профиль нельзя удалить",
		ivp_fcfg_st_exported = "Код готов (Ctrl+A, Ctrl+C)",
		ivp_fcfg_st_file_export = "Длинный код: сохранён в invoker_pro_full_export.txt",
		ivp_fcfg_st_imported = "Импортировано",
		ivp_fcfg_st_invalid = "Неверный или битый код IVP2",
		ivp_fcfg_st_empty = "Нет выбранного профиля",
		ivp_fpresets_backup = "Резерв полных конфигов",
		ivp_cfg_rename = "Переименовать выбранный",
		ivp_cfg_st_renamed = "Переименовано",
		ivp_cfg_st_name_empty = "Сначала введите новое имя",
		ivp_cfg_st_builtin_ren = "Стандартный конфиг нельзя переименовать",
		ivp_cfg_st_name_exists = "Конфиг с таким именем уже существует",
		ivp_fcfg_rename = "Переименовать выбранный",
		ivp_fcfg_st_renamed = "Переименовано",
		ivp_fcfg_st_name_empty = "Сначала введите новое имя",
		ivp_fcfg_st_builtin_ren = "Встроенный профиль нельзя переименовать",
		ivp_fcfg_st_name_exists = "Профиль с таким именем уже существует",
		ivp_hud_dyn_crafted_on = "Кидать D/F: ВКЛ",
		ivp_hud_dyn_crafted_off = "Кидать D/F: ВЫКЛ",
		ivp_group_update = "Автообновление",
		ivp_upd_mode = "Режим",
		ivp_upd_mode_tip = "Спрашивать: показывает компактную карточку с изменениями и выбором. Авто: ставит сам в главном меню. Выкл: только вручную.",
		ivp_upd_m_ask = "Спрашивать",
		ivp_upd_m_auto = "Авто",
		ivp_upd_m_off = "Выкл",
		ivp_upd_status_lbl = "v3.0.0",
		ivp_upd_check = "Проверить / Обновить",
		ivp_upd_check_tip = "Проверить новую версию на GitHub и открыть карточку обновления.",
		ivp_upd_changelog = "Что нового",
		ivp_upd_changelog_tip = "Открыть краткий список изменений текущей или новой версии.",
		ivp_upd_reload = "Перезагрузить скрипты",
		ivp_upd_reload_tip = "Сразу перезагрузить скрипты Umbrella для применения обновления.",
		ivp_upd_st_idle = "%s (последняя)",
		ivp_upd_st_checking = "%s (проверка...)",
		ivp_upd_st_downloading = "Скачивание %s...",
		ivp_upd_st_avail = "Доступна %s",
		ivp_upd_st_ready = "Готова %s (релоад)",
		ivp_upd_st_err = "%s (нет ответа)",
		ivp_upd_st_nowrite = "%s (ошибка записи)",
		ivp_upd_st_off = "%s (авто выкл)",
		ivp_upd_st_dup = "%s (дубликаты: %d)",
		ivp_upd_card_title = "Better Invoker",
		ivp_upd_card_sub_avail = "Доступно обновление",
		ivp_upd_card_sub_done = "Установлено",
		ivp_upd_card_sub_cur = "Что нового",
		ivp_upd_card_dl = "Скачиваем обновление...",
		ivp_upd_card_ready = "Обновление готово. Перезагрузите скрипты.",
		ivp_upd_card_fallback = "Улучшения стабильности и мелкие исправления.",
		ivp_upd_btn_update = "Обновить",
		ivp_upd_btn_later = "Позже",
		ivp_upd_btn_skip = "Пропустить",
		ivp_upd_btn_reload = "Перезагрузить",
		ivp_upd_btn_ok = "Понятно",
		ivp_upd_toast_ready = "[Better Invoker] Обновлён до %s! Перезагрузка...",
		ivp_upd_toast_avail = "[Better Invoker] Доступна новая версия %s",
		ivp_upd_toast_latest = "[Better Invoker] У вас уже последняя версия (%s)",
		ivp_upd_toast_dedup = "[Better Invoker] Удалены дубликаты скрипта (%d шт.), оставлен invoker_pro.lua. Если вернутся, очистите C:\\Umbrella\\scripts",
		ivp_upd_toast_dedup_lock = "[Better Invoker] Найдены дубликаты скрипта (%d шт.) в папке scripts/, не удалось удалить автоматически. Удалите лишние invoker_pro*.lua вручную.",
		ivp_items_before_tornado = "Юзать до Tornado",
		ivp_items_before_tornado_tip = "Всегда применять отмеченные предметы до Tornado, не придерживая их под приземление или за Торнадо.",
		ivp_root_in_hex = "Рут поверх Hex",
		ivp_root_in_hex_tip = "Разрешить накидывать Rod of Atos / Gleipnir прямо в активный Hex, не дожидаясь его окончания.",
		ivp_icon_style = "Стиль иконок скиллов",
		ivp_icon_style_tip = "Выбор между классическими и Immortal иконками (Sun Strike, Cataclysm, Tornado, Deafening Blast, Alacrity) в панелях и индикаторах.",
		ivp_icon_classic = "Классический",
		ivp_icon_immortal = "Immortal",
		ivp_ss_time_offset = "Сдвиг тайминга SS",
		ivp_ss_time_offset_tip = "Точная подстройка момента удара Авто Sun Strike (отрицательное = кидать раньше, положительное = чуть позже).",
		ivp_cata_time_offset = "Сдвиг тайминга Cataclysm",
		ivp_cata_time_offset_tip = "Точная подстройка момента удара Авто Cataclysm (отрицательное = кидать раньше, положительное = чуть позже).",
		ivp_gear_ss_vis = "Визуалы и летал-алерты SS",
		ivp_ss_lethal_hp = "Индикатор летала / HP над врагом",
		ivp_ss_lethal_hp_tip = "Показывать бейдж LETHAL или остаток HP после Sun Strike над полоской здоровья врага (работает даже с выключенным Авто-SS).",
		ivp_ss_hp_only_lethal = "Только при летале",
		ivp_ss_hp_only_lethal_tip = "Показывать бейдж на HP-баре только когда Sun Strike убивает цель (или с таймером КД, если SS в перезарядке).",
		ivp_ss_hp_scale = "Размер бейджа на HP",
		ivp_ss_hp_off_y = "Смещение бейджа по Y",
		ivp_ss_predict_ring = "Круг предикта приземления",
		ivp_ss_predict_ring_tip = "Рисовать предполагаемую зону удара Sun Strike на земле под движущимися или законтроленными врагами.",
		ivp_ss_predict_style = "Стиль круга",
		ivp_ss_ring_solid = "Сплошной",
		ivp_ss_ring_glow = "Свечение",
		ivp_ss_ring_dotted = "Пунктир",
		ivp_ss_predict_only_lethal = "Круг только при летале",
		ivp_ss_predict_only_lethal_tip = "Показывать круг предикта только если Sun Strike убивает эту цель.",
		ivp_ss_predict_color = "Цвет круга",
		ivp_ss_notif_enable = "Уведомления о летале SS",
		ivp_ss_notif_enable_tip = "Оповещать, когда видимого вражеского героя можно добить с готового Sun Strike (удобно для легитной игры).",
		ivp_ss_notif_side = "Боковое кликабельное уведомление",
		ivp_ss_notif_side_tip = "Показывать системный тост сбоку (клик переносит камеру на цель).",
		ivp_ss_notif_chat = "Писать в локальный чат",
		ivp_ss_notif_chat_tip = "Выводить уведомление о летале локально в чат (видите только вы).",
		ivp_ss_notif_dur = "Длительность уведомления",
		ivp_ss_notif_until_min = "Отключать после (мин)",
		ivp_ss_notif_until_min_tip = "Автоматически отключать уведомления после указанной минуты матча (0 = без ограничения).",
		ivp_ss_notif_tag = "ЛЕТАЛ SS",
		ivp_ss_notif_chat_fmt = "[Better Invoker] Sun Strike убивает %s (%d HP)",
	},
})

local UI = localization.WrapLibrary(Menu)
local L = localization.Get

local K = {
	HERO_NAME = "npc_dota_hero_invoker",
	DB_KEY = "invoker_pro",
	VERSION = "v3.1.20",
	CHANGELOG = {
		ru = {
			"Исправлен сброс Фиксированной цели в файте при касте Tornado или Blink: полет Tornado теперь регистрируется сразу в момент каста, а радиус удержания зафиксированной цели больше не схлопывается при уходе ветров/блинка на КД и не перескакивает на стоячего рядом врага",
			"Исправлено подвисание комбо после смерти цели: при переключении на следующего врага с зажатой кнопкой комбо волна слота и старые флаги (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) сразу сбрасываются, и комбо мгновенно стартует по новой цели без отпускания клавиши",
			"Исправлен предварительный каст по клавише: добавлен фоллбек для слотов (1-5) при КД спеллов, удержание клавиши прекаста теперь очищает постороннюю очередь инвока и протухшую цель и не стопается об паузу чужих кастов",
		},
		en = {
			"Fixed Locked target dropping onto a nearby enemy right after casting Tornado or Blink: Tornado flight is now recorded immediately on cast and locked-target retention range no longer collapses when Tornado/Blink goes on cooldown",
			"Fixed combo stalling after killing a target while holding the combo key: switching to the next target now resets slot wave state and stale flags (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) immediately so the combo starts cleanly on the new enemy",
			"Fixed Prepare Spells (By Key) occasionally not firing: added cooldown fallback for custom slots (1-5), holding the prepare key now clears unrelated invoke queues and stale targets, and manual prepare is no longer blocked by external cast yield or humanizer throttling",
		},
	},
	CHANGELOG_HISTORY = {
		{
			ver = "v3.1.20",
			ru = {
				"Исправлен сброс Фиксированной цели в файте при касте Tornado или Blink: полет Tornado теперь регистрируется сразу в момент каста, а радиус удержания зафиксированной цели больше не схлопывается при уходе ветров/блинка на КД и не перескакивает на стоячего рядом врага",
				"Исправлено подвисание комбо после смерти цели: при переключении на следующего врага с зажатой кнопкой комбо волна слота и старые флаги (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) сразу сбрасываются, и комбо мгновенно стартует по новой цели без отпускания клавиши",
				"Исправлен предварительный каст по клавише: добавлен фоллбек для слотов (1-5) при КД спеллов, удержание клавиши прекаста теперь очищает постороннюю очередь инвока и протухшую цель и не стопается об паузу чужих кастов",
			},
			en = {
				"Fixed Locked target dropping onto a nearby enemy right after casting Tornado or Blink: Tornado flight is now recorded immediately on cast and locked-target retention range no longer collapses when Tornado/Blink goes on cooldown",
				"Fixed combo stalling after killing a target while holding the combo key: switching to the next target now resets slot wave state and stale flags (pending_cast, tornado_missed, wall_turn, combo_ghost_fired) immediately so the combo starts cleanly on the new enemy",
				"Fixed Prepare Spells (By Key) occasionally not firing: added cooldown fallback for custom slots (1-5), holding the prepare key now clears unrelated invoke queues and stale targets, and manual prepare is no longer blocked by external cast yield or humanizer throttling",
			},
		},
		{
			ver = "v3.1.19",
			ru = {
				"Исправлены бейджи Вкл/Выкл в инвентаре: индикаторы и их клики теперь показываются только когда выбран сам Invoker, и больше не висят поверх инвентаря врагов, союзников, курьера или саммонов",
				"Исправлено открытие билдера и переключение слотов на мертвом герое (и на паузе): бинд панели билдера и хоткеи смены слотов теперь работают и во время смерти/паузы",
				"Исправлен каст Авто-Алакрити и авто-функций из инвиза: скрипт учитывает сам инвиз, окно ухода в Ghost Walk / Shadow Blade / Silver Edge / Glimmer / Shadow Amulet и отменяет отложенный авто-инвок (Алакрити, авто-прекаст, авто-сбив и диспел), чтобы не сбивать невидимость",
			},
			en = {
				"Fixed HUD inventory On/Off badges lingering on other units: badges and their click hitboxes now render only while your own Invoker is selected, never over enemy, ally, courier, or summon inventories",
				"Fixed Combo Builder hotkey and slot-switch hotkeys while dead or paused: UI hotkeys now run before alive/pause checks so you can open the Builder and switch slots while dead or paused",
				"Fixed Auto-Alacrity and auto-utilities casting out of invisibility: added full invis/fade detection (Ghost Walk, Shadow Blade, Silver Edge, Glimmer Cape, Shadow Amulet, Rune) and abort-on-invis for queued auto-invokes (Auto-Alacrity, Auto-Precast, Auto-Interrupt, Auto-Dispel) so invisibility is never broken",
			},
		},
		{
			ver = "v3.1.18",
			ru = {
				"Защита комбо от каскадных промахов после промаха или пропуска Tornado: в Динамическом комбо и слотах с таймингом ветров скрипт больше не сливает вслепую Chaos Meteor, Sun Strike, Cataclysm и EMP в бегущую или ушедшую в туман цель без контроля сразу после промаха/пропуска ветров, а сначала добирает контроль (Cold Snap, Ice Wall, предметы) или переключается с ушедшей в туман цели на видимого врага",
				"Точнее предикт Tornado и защита от срыва траектории: скорость врага сразу обнуляется при остановке/атаке/касте вместо фантомной инерции, ограничен максимальный вынос перехвата (включая Charge of Darkness и резкие развороты), а смещение Multi-Target AoE для Tornado уменьшено с 48% до 30% радиуса, чтобы не стаскивать ветра с основной цели",
				"Каст Meteor Hammer и Starforge по краю радиуса взрыва (400 + бонус AoE): если цель в ветрах или контроле стоит дальше дальности каста (600), но достает краем круга до ~910 юнитов, предмет ставится мгновенно на максимальной дистанции каста без лишней пробежки в упор",
			},
			en = {
				"Anti-whiff guard after Tornado miss or Smart-Tornado skip: Dynamic combo and timed custom slots no longer blindly dump Chaos Meteor, Sun Strike, Cataclysm, or EMP onto an uncontrolled moving/fogged target right after Tornado misses or gets skipped; instead they re-establish control (Cold Snap, Ice Wall, items) or unlock off a missed fogged target onto visible enemies",
				"Cleaner Tornado prediction & AoE aim: enemy velocity zeroes immediately on stop/attack/channel instead of carrying stale inertia, intercept lead distance is capped (including against high-speed charges and sudden stops), and Tornado Multi-Target AoE shift is tightened from 48% to 30% so it never pulls Tornado off the primary target",
				"Meteor Hammer & Starforge edge-casting: uses the 400 impact radius (+ AoE bonuses) to cast immediately at max cast range toward a lifted/controlled target up to ~910 range instead of walking into 600 range first",
			},
		},
		{
			ver = "v3.1.17",
			ru = {
				"Исправлен Авто Sun Strike по TP в тумане без вижена без урезания Rage: убран слепой нелетальный спам по фулл-ХП врагам с базы на вышки без вижена (включая пресет Rage и выключенную галку летального урона), при этом сохранены летальные рейдж-снайпы по свежему треку лоу-ХП врага в тумане (при включенной опции SS в старт TP), летальные снайпы фонтана и нелетальные удары по видимым TP",
			},
			en = {
				"Fixed blind Auto Sun Strike spam on unseen base-to-tower TPs without nerfing Rage: blocked non-lethal/blind casts on fogged lane towers and TPs from the enemy base (even with Lethal Only off or in Rage preset), while preserving lethal fog-TP snipes on recently tracked low-HP targets (when Fog TP is enabled), lethal fountain snipes, and non-lethal casts on visible TPs",
			},
		},
		{
			ver = "v3.1.16",
			ru = {
				"Исправлен Авто Sun Strike по телепортам без вижена: скрипт больше никогда не кидает Sun Strike в прилеты TP на вышки в тумане войны (в том числе при выключенной опции летального урона или в пресете Rage) и всегда игнорирует TP врагов с базы/фонтана",
			},
			en = {
				"Fixed Auto Sun Strike firing on unseen lane TPs: the script now never casts Sun Strike onto fogged lane/tower TP landings without vision (even with Lethal Only off or in the Rage preset), always skips TPs originating from the enemy base/fountain, and requires lethal damage for fountain TP snipes",
			},
		},
		{
			ver = "v3.1.15",
			ru = {
				"Учтен Mana Shield Медузы в расчете эффективного HP: Авто Sun Strike, HUD-индикатор летальности, трекер TP в тумане и Динамическое комбо больше не считают Медузу с маной ваншотной целью по ее низкому HP",
			},
			en = {
				"Accounted for Medusa's Mana Shield in effective HP calculations: Auto Sun Strike, lethality HUD, fog TP tracking, and Dynamic combo no longer treat a Medusa with mana as lethal based on her raw low HP",
			},
		},
		{
			ver = "v3.1.14",
			ru = {
				"Уточнена логика EMP против Хускара и целей без маны: в слотовых комбо EMP всегда кастуется как задано в слоте, а в Динамическом комбо при тимфайте рядом с врагами с маной EMP кастуется и наводится прямо на врагов с маной в радиусе взрыва (в соло-Хускара в динамике по-прежнему не тратится)",
			},
			en = {
				"Refined EMP vs Huskar / manaless targets: Custom combo slots now always cast EMP as configured, while Dynamic combo casts EMP during teamfights when mana-using enemies are nearby and aims EMP directly onto those mana targets/clusters (still never wastes EMP on solo Huskar in Dynamic)",
			},
		},
		{
			ver = "v3.1.13",
			ru = {
				"Исправлен каст EMP в Хускара и цели без маны: Динамическое комбо, слотовые комбо, Smart Precast, оценка урона и каст готовых спеллов из D/F больше не тратят EMP на Хускара и цели с нулевой маной (даже с высоким Wex или Shard), если рядом в радиусе EMP нет других врагов с маной",
			},
			en = {
				"Fixed casting EMP on Huskar and manaless/zero-mana targets: Dynamic combo, custom slots, Smart Precast, damage estimation, and cast-crafted fallback no longer waste EMP on Huskar or 0-mana targets (even with high Wex or Aghanim's Shard) unless another nearby enemy hero in EMP AoE has mana",
			},
		},
		{
			ver = "v3.1.12",
			ru = {
				"Исправлен пропуск Авто Sun Strike после перевода камеры и самоинвока: убрана ошибочная отмена каста по целям в циклоне, астрале, Disruption, Аегисе, TP в тумане войны и под BKB (чистый урон пробивает невосприимчивость к эффектам), убран сброс выстрела при занятом серверном тике авто-ордеров и улучшено ожидание синхронизации серверной камеры перед кастом",
				"Исправлена ошибка записи при автообновлении (в том числе на Windows с кириллицей в имени пользователя и при блокировке .tmp/.backup/переименования): добавлен автоматический переход на относительный путь scripts/ и резервная прямая запись файла с побайтовой проверкой и откатом",
			},
			en = {
				"Fixed Auto Sun Strike cancelling after camera movement or self-invoke: removed false target invalidation on cyclones, Astral/Disruption, Aegis, fog TPs, and Debuff/Magic Immunity (Sun Strike Pure damage pierces BKB), stopped same-tick auto-order throttling from aborting a pending camera shot, and improved server camera bounds waiting before firing",
				"Fixed Auto-Update write error (including Cyrillic Windows usernames and restricted .tmp/.backup/rename environments): added automatic relative scripts/ path fallback, best-effort backups, and direct write fallback with byte-for-byte verification and rollback",
			},
		},
		{
			ver = "v3.1.11",
			ru = {
				"Исправлена просадка FPS при открытом окне обновления и списка изменений (Что нового): перенос строк и замеры текста всей истории версий теперь кэшируются 1 раз при открытии окна вместо пересчета на каждом кадре, не сбрасывают общий кэш размеров текста HUD, а рендер переведен на легкую отрисовку без тяжелого GPU Blur/Shadow и с мгновенным отсечением невидимых строк при прокрутке",
			},
			en = {
				"Fixed FPS drop while the Update / What's New panel is open: word wrapping and text layout across the full version history are now cached once on open instead of running thousands of Render.TextSize calls per frame and thrashing the shared HUD text-size cache; replaced heavy per-frame Render.Blur/Shadow passes with lightweight rendering and early viewport culling while scrolling",
			},
		},
		{
			ver = "v3.1.10",
			ru = {
				"Защита от дубликатов скрипта при загрузке: если в папке scripts лежат несколько копий invoker_pro*.lua (например после ручной загрузки с GitHub или синхронизации нового лаунчера Umbrella), запускается только одна самая свежая версия без дублирования меню и потери FPS",
				"Автоматическая очистка копий и умный апдейтер: скрипт безопасно сводит дубликаты в единый invoker_pro.lua после проверки целостности файла (другие скрипты не затрагиваются), а автообновление корректно обновляет переименованные копии и чистит старые дубликаты перед перезагрузкой",
				"Статус автообновления и сохранение состояния: в режиме Выкл больше не показывается ложная подпись (последняя) без проверки GitHub, а флаги окна Что нового и пропуска версии переведены на надежное хранилище db",
			},
			en = {
				"Duplicate script load guard: when multiple invoker_pro*.lua copies exist in scripts/ (e.g. from manual browser downloads or Umbrella launcher sync), only the single newest version runs with zero menu duplication or FPS loss",
				"Safe duplicate consolidation & smarter auto-updater: automatically consolidates verified Better Invoker copies into invoker_pro.lua after byte-for-byte validation (never touching unrelated scripts), and auto-update now handles renamed/numbered files and cleans old copies before reload",
				"Accurate updater status & persistence: stops displaying a misleading (latest) label when Auto Update is Off or unchecked, and migrates updater state (post-update card and skipped version) to Umbrella's persistent db store",
			},
		},
		{
			ver = "v3.1.9",
			ru = {
				"Синхронизация фонового OnUpdate с тиком сервера Dota 2 (30 Гц): тяжелые проверки врагов, Авто-SS и фоновых помощников больше не гоняются вхолостую по 3-8 раз на один и тот же серверный тик, при этом бинды, активное комбо, Invoke и Cast Guard остаются на полной частоте кадров без задержек",
				"Ускорение авто-прерывания, нейтральных сейвов и трекера врагов: в Auto Interrupt проверка союзных ульт теперь идет только при реальном TP/ченнеле врага, в нейтральных сейвах кэшируется наличие активной защитной нейтралки до скана героев, убраны лишние аллокации таблиц в enemy_hp_mem и расширен запас радиуса ss_split_count (195 -> 240) для перепадов высот",
				"Облегчение OnDraw и HUD-панелей: вдвое меньше треугольников и проекций WorldToScreen в визуализаторе двойных кемпов, O(1) поиск способностей и кэш смещения HP-бара над головой, кэш кулдаунов панели спеллов (0.05с) и бейджей инвентаря (0.08с с мгновенным обновлением по клику/смене слота)",
			},
			en = {
				"Synced background OnUpdate loops with Dota 2's 30 Hz server tick: enemy tracking, Auto-SS, and background assists no longer run redundantly 3-8x on the same server tick, while keybinds, active combos, Invoke, and Cast Guard remain at full frame rate with zero added latency",
				"Faster Auto-Interrupt, neutral saves & enemy tracker: Auto-Interrupt now checks ally teamfight locks only when an enemy is actually channeling/TPing, neutral saves cache owned defensive neutrals before scanning heroes, enemy_hp_mem updates in place with less GC churn, and ss_split_count widens its InRadius pre-filter (195 -> 240) for cliff elevation safety",
				"Lighter OnDraw & HUD panels: halved WorldToScreen projections and triangles in the Double-Camp Visualizer, O(1) ability-to-spell lookup and cached overhead HP-bar offset, 0.05s spell bar cooldown cache, and 0.08s inventory badge cache with instant invalidation on click or inventory change",
			},
		},
		{
			ver = "v3.1.8",
			ru = {
				"Оптимизация FPS в Авто Sun Strike: кэширование позиций фонтанов 1 раз за матч, перевод подсчета сплита урона (ss_split_count) с полного NPCs.GetAll() на локальный NPCs.InRadius, ранний выход по контролю и летальному урону до тяжелых проверок сетки и союзников, фильтрация Рошана/Торментора по флагам",
				"Оптимизация FPS в визуалах и рендере: кэширование расчетов ассистента Sun Strike (индикатор HP и круг предикта) на 0.08с с отключением тяжелого поиска пути GridNav.BuildPath в OnDraw, отсечение внеэкранных колец и кемпов до проекции WorldToScreen, кэширование всех Render.TextSize и редкий опрос Panorama HUD",
				"Оптимизация OnUpdate и частиц: ленивый разбор модификаторов врагов без лишних вызовов API на пассивных баффах, пропуск скана Spirit Bear при отсутствии вражеского Lone Druid, кэш способностей врагов, перевод проверки блинка PA/Riki/Marci на NPCs.InRadius, ускорение кэша строений/саммонов и мгновенный выход колбэков частиц без FFI",
			},
			en = {
				"Auto Sun Strike FPS optimization: caches fountain coordinates once per match, replaces full-map NPCs.GetAll() in ss_split_count with local NPCs.InRadius, short-circuits control and moving lethal branches before split/overkill/pathing work, and filters Roshan/Tormentor via native unit flags",
				"Visuals & render FPS optimization: caches Sun Strike visual assistant math (HP badge & prediction ring) at 0.08s and disables heavy GridNav.BuildPath detours during OnDraw, culls off-screen rings and farm spots before WorldToScreen projection, caches all Render.TextSize calls, and relaxes Panorama HUD rect polling",
				"OnUpdate & particle callback optimization: lazy modifier ability/caster resolution skipping passive buffs, skips Spirit Bear map scans when no enemy Lone Druid is present, caches enemy Counterspell/Teleportation ability lookups, switches PA/Riki/Marci blink target scan to NPCs.InRadius, speeds up structure/summon scans, and adds zero-FFI fast exits to particle callbacks",
			},
		},
		{
			ver = "v3.1.7",
			ru = {
				"Авто-SS при своем телепорте: усилена проверка канала/TP (modifier_teleporting), сбрасываются отложенный и камерный авто Sun Strike при запуске TP и отменена стрельба по устаревшей точке после окончания телепорта",
				"Атос/Глейпнир и комбо-слоты: в фиксированных слотах Tornado больше не поднимает цель в полете или под рутом Атоса/Глейпнира, а в умных предметах Атос не перебивает Tornado только из-за диспела у врага",
				"Слот 9 (Tornado -> EMP -> SS -> Meteor): ускорен вылет EMP под приземление Tornado в таймингах и убран пропуск Chaos Meteor на длинном КД Invoke посреди уже запущенного комбо",
				"Автофарм и инвиз: расширен допуск позиции при блоке крипами перед стенкой (без вечной дергатни), а также убрана лишняя блокировка предкаста и задержка комбо сразу после ручного Ghost Walk",
			},
			en = {
				"Auto-SS during Teleport: detects modifier_teleporting in channel checks, aborts queued/camera Auto Sun Strike on manual TP cast, and drops stale shots after teleporting",
				"Atos/Gleipnir & combo slots: fixed combo slots no longer lift targets already rooted or during Atos flight, and smart items no longer pre-cast Atos before Tornado solely for enemy dispels",
				"Slot 9 (Tornado -> EMP -> SS -> Meteor): allows EMP to pre-cast cleanly at the end of Tornado flight without stalling and stops skipping Chaos Meteor mid-combo on long Invoke cooldown",
				"Auto-Farm & invisibility: relaxes stand arrival tolerance when creeps block the farm spot (stopping move jitter), drops obsolete non-Ghost-Walk precast lock, and clears manual cast yield immediately on combo press",
			},
		},
		{
			ver = "v3.1.6",
			ru = {
				"Авто-сферы (Ghost Walk / инвиз): убрана устаревшая настройка 'Не сбивать Ghost Walk' (еще с патча 7.37b смена сфер и Invoke не снимают невидимость), теперь авто-сферы спокойно переключают Wex/Quas/Exort прямо в Ghost Walk",
				"Тайминги Sun Strike и TP (M06, M07): задержка взрыва берется напрямую из способности через ss_impact_delay вместо разрозненных констант, а при срабатывании телепорта глушится только совпадающий по герою или ближайшему окну маркер",
				"Предметы, импорт и автообновление (C16, D03, A06, A07): исправлен учет подменного парного предмета (resolved_id) в радиусе и трекере комбо, строгий разбор пресетов IVP1/IVP2 и валидация булевых значений, перенос upd_tick только в OnUpdateEx и защита матча от принудительной перезагрузки скриптов",
				"Очистка состояния: удалены неиспользуемые поля таймеров state (last_forge_spread_at, last_orb_switch_at, last_farm_wall_at)",
			},
			en = {
				"Auto Orbs (Ghost Walk / Invisibility): removed the obsolete 'Keep Ghost Walk Safe' toggle (since patch 7.37b changing orbs and invoking no longer breaks invisibility), allowing Auto Orbs to switch Wex/Quas/Exort freely during Ghost Walk",
				"Sun Strike & TP timing (M06, M07): unified Sun Strike impact delay lookup via ss_impact_delay across Auto-SS/Cataclysm/TP branches and tightened paired TP suppression to match hero or tight creation window",
				"Paired items, presets & updater (C16, D03, A06, A07): preserves resolved paired item IDs in combo range/tracking, enforces full-string IVP1/IVP2 matching and boolean validation on import, runs upd_tick strictly in OnUpdateEx, and avoids interrupting live matches on update reload",
				"State cleanup: removed write-only dead state fields (last_forge_spread_at, last_orb_switch_at, last_farm_wall_at)",
			},
		},
		{
			ver = "v3.1.5",
			ru = {
				"Динамик (уровень 13+, Tornado + Meteor): скрипт больше не заинвокивает EMP на длинном КД Invoke (> 2.2с) во время полета/подъема Tornado, не проваливается в наземный фоллбек и не тратит Invoke на EMP перед Deafening Blast после Chaos Meteor",
				"Очередь Invoke и трекеры комбо: защита от дублирующего инвока и перехвата авто-SS во время комбо/ручного инвока, проверка слота D при отказе по КД (C04), обработка отказа очереди (on_fail), точная оценка числа орбов в авто-прерывании (C03), подтверждение канала Meteor Hammer/Starforge и реальной позиции Tornado",
				"Блинк, состояние и интерфейс: проверка проходимости/дистанции блинка и защита от прыжка в толпу на низком HP; в режиме 'Умный в комбо' Tornado и слотовые касты в радиусе не вызывают лишний Blink; чистый сброс состояний при смерти/выключении (C15), ревизии хранилища слотов и проверка записи (D02/D05), защита драга и перехвата стрелок (D06/D07)",
				"Авто Sun Strike, Катаклизм и автообновление: для авто-SS корректный возврат камеры при отмене каста; для Катаклизма повторная проверка живых целей перед Refresher и учет КД Invoke перед ожиданием волны (Катаклизм камеру не двигает); запрет отката обновлений на ветку main",
			},
			en = {
				"Dynamic (Level 13+ Tornado + Meteor): stopped invoking uninvoked EMP on long Invoke cooldown (> 2.2s) during Tornado flight/lift, blocked fallthrough into ground combos, and saved Invoke for Deafening Blast after Chaos Meteor",
				"Invoke queue & cast tracking: coalesces duplicate invokes, prevents auto-SS from hijacking active combo/manual invokes, checks strict D-slot requirement on cooldown (C04), adds on_fail handling, aligns Auto-Interrupt invoke estimate with actual orb presses (C03), and verifies Hammer channel + sent Tornado pos",
				"Blink, state cleanup & UI: validates Blink destination traversability/range and guards low-HP dives; 'Smart in Combo' Blink mode skips unnecessary Blink for in-range Tornado/slot spells; cleans queued/cast states on death/disable (C15), orders slot storage by revision with write checks (D02/D05), and guards builder drag/key capture (D06/D07)",
				"Auto Sun Strike, Cataclysm & auto-updater: cleans up and restores Auto-SS camera on aborted casts; re-verifies live targets before Refresher Cataclysm and gates future wave wait by Invoke readiness (Cataclysm never moves camera); removes main branch fallback from updates",
			},
		},
		{
			ver = "v3.1.4",
			ru = {
				"Сбитие Линки: убраны предметы, которые не сбивают Linken's Sphere в Dota 2 (Urn of Shadows, Spirit Vessel, Essence Distiller, Psychic Headband, Crippling Crossbow, Brick)",
				"Стабильность между матчами и точность трекеров: добавлен сброс manual_cast_yield_until при новом матче, исправлено засчитывание попаданий Sun Strike в OnEntityHurt (проверка способности и окна удара), сохранение цели в pending_cast, возврат статуса cast_ss_or_cata, обновление фильтров SS после импорта и быстрый каст Ice Wall с Аганимом",
				"Автообновление: улучшена безопасная запись файла с проверкой бэкапа и содержимого, защита от наложения сетевых запросов и строгое сравнение версий",
				"Динамик (Tornado + Sun Strike): заинвоканное Tornado после Cold Snap больше не пропускается при включённом касте созданных спеллов; исправлено упреждение Sun Strike под Deafening Blast с Shard EMP и Scepter Ice Wall",
				"Позиционка, сферы и переходы: Инвокер больше не подбегает вплотную в центр Tornado (в том числе при выключенном Hit & Run) и не заходит на 200u при постановке Ice Wall; в Авто-переключение сфер добавлен ползунок 'Задержка после ордера пользователя' с надёжным распознаванием ручных Q/W/E/Invoke и предметов; улучшен переход со слотов комбо в Динамик при длинном КД Invoke",
				"Автофарм двойных кемпов Ice Wall: герой больше не заходит в упор (160u) к нижним и закрытым деревьями кемпам при аггре; Meteor Hammer/Starforge дожидается схода обоих сагренных кемпов и точнее подбирает точку удара; убрана зацикленная перебежка turn_wall при подталкивании крипами, добавлено подтверждение старта канала Hammer (M09), учёт step_wall_wait_mh (M11) и перенос пересчёта точек из OnDraw в OnUpdate (M10)",
			},
			en = {
				"Break Linken's Sphere: removed items that do not trigger Linken's Sphere in Dota 2 (Urn of Shadows, Spirit Vessel, Essence Distiller, Psychic Headband, Crippling Crossbow, Brick)",
				"Match reset & tracker fixes: reset manual_cast_yield_until between matches, fixed Sun Strike hit detection in OnEntityHurt (ability check + impact window), preserved cast target in pending_cast, accurate cast_ss_or_cata return value, SS filter refresh after import, and Scepter quick Ice Wall targeting",
				"Auto-updater: safer file write with verified backup and content checks, request generation guard against overlapping callbacks, and strict tuple version comparison",
				"Dynamic (Tornado + Sun Strike): crafted Tornado after Cold Snap is no longer skipped when casting ready/crafted spells; fixed Sun Strike prediction under Deafening Blast with Shard EMP and Quas Scepter Ice Wall",
				"Positioning, Orbs & Transitions: Invoker no longer walks into Tornado center (including with Hit & Run off) or steps to 200u during Ice Wall alignment; added 'Delay After User Order' slider inside Auto Orbs with reliable manual Q/W/E/Invoke/item detection; smoother fixed-slot to Dynamic handoff when Invoke is on long cooldown",
				"Double-Camp Ice Wall Auto-Farm: stopped walking point-blank (160u) into foggy or tree-occluded camps when aggroing; Meteor Hammer/Starforge waits for both pulled camps to converge with improved two-camp aim; fixed turn_wall creep-push bounce loop, added Hammer channel start confirmation (M09), honored step_wall_wait_mh (M11), and moved spot rebuild out of OnDraw into OnUpdate (M10)",
			},
		},
		{
			ver = "v3.1.3",
			ru = {
				"Быстрые слоты (Cataclysm / Meteor / Blast / Refresher): убраны искусственные ожидания взрыва Sun Strike/Cataclysm перед Deafening Blast и конца отталкивания Blast перед Cataclysm, чтобы 11-12 слоты и Refresher-прокаст вылетали с максимальной скоростью",
				"Динамик: возвращён приоритет анти-блинк Cold Snap против героев с мобильностью/Блинком и добавлен мгновенный добор Sun Strike с упреждением прямо под отталкивание от Deafening Blast (включая связку через Refresher)",
			},
			en = {
				"Fast combo slots (Cataclysm / Meteor / Blast / Refresher): removed artificial delays holding Deafening Blast for Sun Strike/Cataclysm or holding Cataclysm after Blast knockback, restoring full-speed Slot 11/12 and Refresher burst",
				"Dynamic: restored anti-blink Cold Snap priority against mobility/blink heroes and added instant predicted Sun Strike follow-up during Deafening Blast knockback (including after Refresher)",
			},
		},
		{
			ver = "v3.1.2",
			ru = {
				"Исправлен конфликт Sun Strike / Cataclysm и Deafening Blast: Blast больше не выталкивает врага из активного луча СС/Катаклизма (выжидает взрыв и отталкивает сразу после урона, в том числе по героям с блинком вроде Anti-Mage)",
				"Исправлена работа настройки 'Кастовать, если создано' в Динамике: уже заинвоканный Tornado больше не игнорируется против героев с мобильностью (Anti-Mage, QoP и др.), если Cold Snap не находится в слотах",
			},
			en = {
				"Fixed Sun Strike / Cataclysm + Deafening Blast conflict: Blast now waits for an active Sun Strike or Cataclysm beam to detonate before knocking the target back (even against blink heroes like Anti-Mage)",
				"Fixed 'Use Ready Spells First' in Dynamic: an already-invoked Tornado is no longer skipped against mobility heroes (Anti-Mage, QoP, etc.) when Cold Snap is not already in D/F",
			},
		},
		{
			ver = "v3.1.1",
			ru = {
				"Динамик и пинг (60мс+): исправлена синхронизация свапа слотов D/F, защита готовых спеллов в D, уважение ручных кастов во время комбо и стабильный набор сфер без случайного прожатия Ghost Walk посреди боя",
				"Tornado + EMP + Sun Strike: убран конфликт автокаста наземного SS вместо подъёма в Tornado, и скрипт теперь корректно успевает вставлять EMP перед Sun Strike при достаточном времени полёта/подъёма",
				"Защита от прыжка в упор (PA / Riki / Marci): учитывается наличие цели для блинка при проверке эскейпа; при нападении вплотную в приоритете Tornado/Blast вместо Ice Wall, а анти-инициация в первую очередь жмёт уже готовые спеллы",
				"Meteor Hammer в комбо: убран пропуск в Динамике, предмет кастуется строго по приоритету в Tornado, контроль и Cold Snap (включая ранние уровни Quas)",
				"Плавность комбо и визуал: убрано двойное упреждение Sun Strike по пингу, мгновенный Cold Snap после Tornado без лишней паузы, отложена авто-Shiva до приземления, добавлен значок '2x' и двойной луч для Cataclysm в стиле Immortal, а также расширена кнопка умных предметов в конструкторе",
			},
			en = {
				"Dynamic Invoke & 60ms+ Ping Sync: fixed slot-swap loops, protected already-ready spells in slot D, yields to manual casts during combo, and invokes exact orb recipes to eliminate accidental mid-fight Ghost Walk invokes",
				"Tornado + EMP + Sun Strike Flow: prevented raw ground Sun Strike from overriding a Tornado opener and reliably weaves EMP before Sun Strike when lift timing allows",
				"Isolated Melee Blink Defense (PA / Riki / Marci): checks for valid blink targets before treating unit-target blinks as escapes, prioritizes Tornado/Blast over close-range Ice Wall, and fires ready invoked spells first in Anti-Initiation",
				"Meteor Hammer Priority: removed the accidental skip filter in Dynamic so Meteor Hammer follows item priority and channels cleanly into Tornado, hard control, or Cold Snap",
				"Combo Polish & Visuals: removed ping double-lead on Sun Strike, instant Cold Snap on Tornado landing, deferred auto-Shiva past Tornado lift, added dual-beam '2x' Immortal badge for Cataclysm, and widened Smart Items button in Builder",
			},
		},
		{
			ver = "v3.1.0",
			ru = {
				"Умная защита 2-го слота (F) и 2-шаговый подъём в Динамике: скрипт больше не перезаписывает готовый Метеор, SS, Cataclysm или EMP при вызове сетапа - либо сразу даёт готовый спелл, либо перекладывает его в D с нулевым КД Invoke и поднимает цель в Tornado",
				"Визуальный ассистент Sun Strike и летал-уведомления (шестерёнка у визуалов SS): бейдж летала / остатка HP над врагом, круг предикта на земле (Сплошной / Свечение / Пунктир) и кликабельные уведомления о летале с лимитом по минуте матча - работают даже с выключенным Авто-SS для легитной игры",
				"Защита от лишнего перепризыва Forged Spirit в Динамике: учитывает реальный максимум духов от Q/E (1/2/3) и не тратит Invoke, если все духи уже живы рядом с боем (в пределах 1000)",
				"Тонкий порядок предметов в Условиях: настройка 'Юзать до Tornado' и опция 'Рут поверх Hex' для накидывания Atos/Gleipnir в хекс",
				"Раздельная подстройка тайминга для Авто Sun Strike и Авто Cataclysm (-0.35s .. +0.15s) и переключатель классических / Immortal иконок в панелях",
			},
			en = {
				"Dynamic Slot-2 (F) Protection & 2-Step Tornado Lift Plan: stops overwriting a ready Meteor, SS, Cataclysm, or EMP when invoking setup - either casts the ready slot first or free-swaps it to D (0s Invoke CD) before lifting into Tornado",
				"Sun Strike Visual Assistant & Lethal Alerts (gear on SS Visuals): enemy HP-bar lethal/remaining-HP badge, ground prediction ring (Solid / Glow / Dotted), and clickable lethal alerts with local chat option and match-minute cutoff - works even with Auto-SS off for Legit play",
				"Smart Forged Spirit respawn guard in Dynamic: checks live Q/E spirit cap (1/2/3) and skips wasting Invoke when max spirits are already alive within 1000u of the fight",
				"Granular Item Ordering in Item Conditions: added 'Use Before Tornado' item list and 'Use Root in Hex' toggle",
				"Separate Timing Offset sliders for Auto Sun Strike and Auto Cataclysm (-0.35s .. +0.15s), plus a Classic / Immortal spell icon style switch for HUD panels",
			},
		},
		{
			ver = "v3.0.11",
			ru = {
				"Исправлен Hit & Run в комбо: скрипт больше не спамит приказом атаки каждые 0.16с прямо посреди замаха (особенно заметно на ранних уровнях и под замедлением скорости атаки вроде Dual Breath Джакиро) и не сбивает замах сменой цели или шагом, плюс корректно двигается при обезоруживании",
			},
			en = {
				"Fixed Hit & Run in combos: stops re-sending attack orders every 0.16s mid-windup (especially noticeable at low Attack Speed or under slows like Jakiro's Dual Breath), prevents movement/target switches from canceling an active swing before projectile launch, and moves cleanly while disarmed",
			},
		},
		{
			ver = "v3.0.10",
			ru = {
				"Улучшен Chaos Meteor в Динамике и расчёт его траектории: скрипт больше не сливает Метеор в спину убегающему без контроля врагу, если тот по скорости выйдет из зоны падения, а при достижимой цели кидает без лишней оттяжки назад",
				"Исправлен ранний геймплей без Wex (W = 0): улучшен захват цели под дальность Cold Snap и Sun Strike, в Динамике на дистанции больше не навязывается подход вплотную ради Ice Wall раньше Cold Snap/Sun Strike, а Sun Strike теперь корректно летит под Cold Snap при активных тычках или Форжах",
			},
			en = {
				"Improved Chaos Meteor in Dynamic mode and landing prediction: stops wasting Meteor on uncontrolled enemies running away faster than it can catch, and removes backwards pull-back when a fleeing target is still reachable",
				"Fixed early gameplay without Wex (W = 0): improved target acquisition range for Cold Snap and Sun Strike, stopped Dynamic from forcing melee Ice Wall before ranged Cold Snap/Sun Strike, and allowed Sun Strike on Cold-Snapped targets under active right-click or Forged Spirit pressure",
			},
		},
		{
			ver = "v3.0.9",
			ru = {
				"Во вкладке Configs добавлена кнопка «Переименовать выбранный» для обоих списков: переименовывает любой ваш конфиг слотов (IVP1) и полный конфиг (IVP2, включая My Backup) без перезаписи текущих настроек",
			},
			en = {
				"Added a Rename selected button to both columns in the Configs tab: rename any saved Combo Slots config (IVP1) or Full Script config (IVP2, including My Backup) directly in the list without applying it",
			},
		},
		{
			ver = "v3.0.8",
			ru = {
				"Добавлена отдельная вкладка Configs: слева конфиги слотов комбо (IVP1), справа полные конфиги всего скрипта (IVP2) с переносом всех настроек и опцией включения слотов 1-12",
				"Добавлены три встроенных профиля: Standard, Legit (плавный человечный каст и Sun Strike только в пределах камеры без резких снапов) и Rage (максимальный автокаст, стил Рошана/Торментора и автозащита)",
				"Настройки текущих пользователей при обновлении не сбрасываются; при наличии кастомных настроек автоматически создаётся профиль My Backup, а бинды клавиш и автообновление никогда не перезаписываются",
			},
			en = {
				"Added a dedicated Configs tab: Combo Slots (IVP1) on the left and Full Script Configs (IVP2) on the right to export and import all script settings with an optional Include Combo Slots (1-12) toggle",
				"Added three built-in profiles: Standard, Legit (smooth cadence and camera-gated Sun Strike without sudden camera jumps), and Rage (maximum automation, objective steals, and auto defense)",
				"Existing user settings stay untouched on update; if custom settings are detected, a My Backup profile is auto-saved, and keybinds plus auto-update mode are never overwritten",
			},
		},
		{
			ver = "v3.0.7",
			ru = {
				"В Auto Usage появился живой Фильтр скиллов для Авто Sun Strike и Cataclysm: отдельные списки союзных сетапов и вражеских ченнелингов с иконками скиллов из текущего матча (настройки сохраняются между играми)",
				"Сетка Шамана, Телекинез Рубика и Ремнант Войд Спирита больше не тратят Sun Strike по фулл-ХП в обход режима Условие по контролю",
			},
			en = {
				"Added a live Skill Filter in Auto Usage for Auto Sun Strike and Cataclysm: separate lists of ally setups and enemy channelings showing only abilities in your current match (saved across games)",
				"Shaman Shackles, Rubick Telekinesis, and Void Spirit Remnant no longer bypass Control Condition to fire Sun Strike on full-HP targets",
			},
		},
		{
			ver = "v3.0.6",
			ru = {
				"В Комбо по курсору теперь работает Cataclysm: если он стоит в выбранном слоте, кастуется по очереди (с таймингом под падение из Tornado), а в Динамике включается сам при 2+ врагах рядом с курсором или тимфайте на карте",
			},
			en = {
				"Cataclysm now works in Combo-to-Cursor mode: casts on schedule when placed in your combo slot (timed to Tornado landing), and triggers smartly in Dynamic when 2+ enemies are near the cursor or a teamfight is happening",
			},
		},
		{
			ver = "v3.0.5",
			ru = {
				"В Комбо по курсору теперь работает Cold Snap: автоматически кидается в ближайшего к курсору врага в радиусе каста",
			},
			en = {
				"Cold Snap now works in Combo-to-Cursor mode by automatically targeting the nearest enemy to your cursor within cast range",
			},
		},
		{
			ver = "v3.0.4",
			ru = {
				"Усилена защита Tornado от союзной Дуэли Легиона, Хроно, Блэкхола и других ульт (включая замах союзника, траекторию ветров, отмену каста и авто-помощники)",
				"В режиме Комбо по курсору герой больше не бежит в точку курсора и спокойно кидает дальние прокасты с безопасной дистанции",
				"При подходе к дальним спеллам герой останавливается ровно на границе радиуса каста",
			},
			en = {
				"Hardened Tornado protection around ally Legion Duel, Chronosphere, Black Hole, and teamfight ultimates (windup, path, Cast Guard cancel, and auto-assists)",
				"Combo-to-Cursor no longer walks into the cursor spot when idle, allowing safe long-range casts",
				"When stepping in for long-range spells, Invoker now stops right at max cast range instead of walking closer",
			},
		},
		{
			ver = "v3.0.3",
			ru = {
				"Окно Что нового теперь нормально листается колёсиком, ползунком и стрелками",
				"Авто-диспел Tornado теперь снимает с врагов ещё и Руну Щита",
			},
			en = {
				"Fixed scrolling in the What's New window (mouse wheel, scrollbar drag, and arrows)",
				"Auto-Dispel Tornado now strips Shield Rune from enemies as well",
			},
		},
		{
			ver = "v3.0.2",
			ru = {
				"Авто Sun Strike и Cataclysm теперь летят под ульту Аппарата (с учётом добивания) и подкоп Никса",
				"Умная проверка на короткие станы: скрипт не тратит Sun Strike впустую, если враг успеет убежать",
				"Клавиша предкаста больше не залипает после автофарма леса стенкой",
			},
			en = {
				"Auto Sun Strike and Cataclysm now combo with AA Ice Blast (with shatter math) and Nyx Impale",
				"Short-stun safety check avoids wasting Sun Strike when a fast enemy can walk out",
				"Fixed the Preparation key getting stuck after auto-farming jungle camps with Ice Wall",
			},
		},
		{
			ver = "v3.0.1",
			ru = {
				"Tornado больше не улетает в сторону на ступеньках, резких разворотах и в тумане войны",
				"Авто Sun Strike учитывает живые вышки и бараки и не пытается кидать сквозь них",
				"Настройка Сохранять дистанцию теперь работает правильно: герой не лезет в упор к врагу",
				"Динамик стал точнее кидать Tornado, Метеор, Starforge и Meteor Hammer",
				"Герой больше не гонится за убегающим врагом ради тычки, когда можно добить Бластом",
			},
			en = {
				"Tornado no longer veers off on ramps, sharp turns, or when enemies enter fog",
				"Auto Sun Strike accounts for living towers and barracks instead of aiming through them",
				"Keep Distance now stops Invoker at proper range even with Kiting turned off",
				"Dynamic combo casts Tornado, Chaos Meteor, Starforge, and Meteor Hammer much more reliably",
				"Stopped chasing fleeing low-HP enemies for right-clicks when Deafening Blast finishes them",
			},
		},
		{
			ver = "v3.0.0",
			ru = {
				"Появилось автообновление прямо в чите с удобным окном списка изменений",
				"Убрано редкое зависание комбо после Alacrity и улучшен прокаст после Tornado",
				"Заметно вырос FPS с включёнными панелями без потери внешнего вида",
				"Добавлено добивание на 1-2 тычки и работающий Кайтинг в режиме движения к курсору",
				"Добавлен лёгкий трейсер к цели и готовый пресет Standard на 12 комбо-слотов",
				"Исправлено лишнее авто-Alacrity на крипах и лишний Cataclysm в одиночную цель",
			},
			en = {
				"Added built-in auto-updater with version checks and an in-game What's New card",
				"Fixed rare combo stall after Alacrity and tightened follow-ups after Tornado",
				"Major FPS optimization for visual HUD panels with the same clean look",
				"Added 1-2 hit right-click finishers and Kiting support in Move-to-Cursor mode",
				"Added subtle locked-target tracer and built-in Standard preset (12 combo slots)",
				"Fixed false Auto-Alacrity on creeps and unnecessary solo Cataclysm casts",
			},
		},
	},
	UPD_MIRRORS = {
		{ name = "GitHub Raw", base = "https://raw.githubusercontent.com/Paradox-IQ/better-invoker/", bust = true },
		{ name = "jsDelivr GCore", base = "https://gcore.jsdelivr.net/gh/Paradox-IQ/better-invoker@", bust = false },
		{ name = "jsDelivr Fastly", base = "https://fastly.jsdelivr.net/gh/Paradox-IQ/better-invoker@", bust = false },
		{ name = "jsDelivr CDN", base = "https://cdn.jsdelivr.net/gh/Paradox-IQ/better-invoker@", bust = false },
	},
	UPD_FILE = "invoker_pro.lua",
	DUP_GUARD_MIN_VER = { 3, 1, 10 },
	UPD_MIN_BYTES = 200000,
	UPD_CHECK_SEC = 1800,
	SLOTS_VER = 7,
	MAX_SLOTS = 12,
	MAX_ACTIONS = 16,
	ORB_INTERVAL = 0.03,
	INVOKE_TIMEOUT = 0.45,
	CAST_TIMEOUT = 0.34,
	DEFAULT_CMD_DELAY = 0.14,
	SPELL_ORDER = {
		"cold_snap", "ghost_walk", "ice_wall", "emp", "tornado",
		"alacrity", "sun_strike", "cataclysm", "forge_spirit", "chaos_meteor", "deafening_blast",
	},
	BAR_SPELLS = {
		"cold_snap", "ghost_walk", "ice_wall", "emp", "tornado",
		"alacrity", "sun_strike", "forge_spirit", "chaos_meteor", "deafening_blast",
	},
	BIND_SPELLS = {
		"cold_snap", "ice_wall", "emp", "tornado", "alacrity",
		"deafening_blast", "sun_strike", "cataclysm", "chaos_meteor", "forge_spirit",
	},
	DYN_SPELLS = {
		{ id = "tornado", label = "Tornado" },
		{ id = "emp", label = "EMP" },
		{ id = "chaos_meteor", label = "Chaos Meteor" },
		{ id = "deafening_blast", label = "Deafening Blast" },
		{ id = "cold_snap", label = "Cold Snap" },
		{ id = "ice_wall", label = "Ice Wall" },
		{ id = "sun_strike", label = "Sun Strike" },
		{ id = "cataclysm", label = "Cataclysm" },
		{ id = "alacrity", label = "Alacrity" },
		{ id = "forge_spirit", label = "Forge Spirit" },
	},
	ORBS = { Q = "invoker_quas", W = "invoker_wex", E = "invoker_exort" },
	ORB_MODS = {
		Q = "modifier_invoker_quas_instance",
		W = "modifier_invoker_wex_instance",
		E = "modifier_invoker_exort_instance",
	},
	SPELLS = {
		cold_snap = {
			ability = "invoker_cold_snap",
			recipe = { "Q", "Q", "Q" },
			target = "enemy",
			range = 1000,
			delay = 0.05,
			icon = "panorama/images/spellicons/invoker_cold_snap_png.vtex_c",
		},
		ghost_walk = {
			ability = "invoker_ghost_walk",
			recipe = { "Q", "Q", "W" },
			target = "none",
			range = 0,
			delay = 0.05,
			icon = "panorama/images/spellicons/invoker_ghost_walk_png.vtex_c",
		},
		ice_wall = {
			ability = "invoker_ice_wall",
			recipe = { "Q", "Q", "E" },
			target = "wall",
			range = 240,
			delay = 0.12,
			icon = "panorama/images/spellicons/invoker_ice_wall_png.vtex_c",
		},
		emp = {
			ability = "invoker_emp",
			recipe = { "W", "W", "W" },
			target = "point",
			range = 950,
			delay = 2.9,
			icon = "panorama/images/spellicons/invoker_emp_png.vtex_c",
		},
		tornado = {
			ability = "invoker_tornado",
			recipe = { "W", "W", "Q" },
			target = "point",
			range = 2000,
			speed = 1000,
			delay = 0.05,
			lift = { 1.2, 1.4, 1.6, 1.8, 2.0, 2.2, 2.4, 2.6, 2.8 },
			icon = "panorama/images/spellicons/invoker_tornado_png.vtex_c",
		},
		alacrity = {
			ability = "invoker_alacrity",
			recipe = { "W", "W", "E" },
			target = "self",
			range = 700,
			delay = 0.05,
			icon = "panorama/images/spellicons/invoker_alacrity_png.vtex_c",
		},
		sun_strike = {
			ability = "invoker_sun_strike",
			recipe = { "E", "E", "E" },
			target = "point",
			range = 99999,
			delay = 1.7,
			icon = "panorama/images/spellicons/invoker_sun_strike_png.vtex_c",
		},
		cataclysm = {
			ability = "invoker_sun_strike",
			recipe = { "E", "E", "E" },
			target = "cataclysm",
			range = 99999,
			delay = 1.7,
			icon = "panorama/images/spellicons/invoker/magus_apex/invoker_sun_strike_png.vtex_c",
		},
		forge_spirit = {
			ability = "invoker_forge_spirit",
			recipe = { "E", "E", "Q" },
			target = "none",
			range = 0,
			delay = 0.05,
			icon = "panorama/images/spellicons/invoker_forge_spirit_png.vtex_c",
		},
		chaos_meteor = {
			ability = "invoker_chaos_meteor",
			recipe = { "E", "E", "W" },
			target = "point",
			range = 700,
			delay = 1.3,
			speed = 300,
			icon = "panorama/images/spellicons/invoker_chaos_meteor_png.vtex_c",
		},
		deafening_blast = {
			ability = "invoker_deafening_blast",
			recipe = { "Q", "W", "E" },
			target = "point",
			range = 1000,
			speed = 1100,
			delay = 0.05,
			icon = "panorama/images/spellicons/invoker_deafening_blast_png.vtex_c",
		},
	},
	IMMORTAL_ICONS = {
		sun_strike = "panorama/images/spellicons/invoker/magus_apex/invoker_sun_strike_png.vtex_c",
		cataclysm = "panorama/images/spellicons/invoker/magus_apex/invoker_sun_strike_png.vtex_c",
		tornado = "panorama/images/spellicons/invoker/dark_artistry/invoker_tornado_png.vtex_c",
		deafening_blast = "panorama/images/spellicons/invoker/dark_artistry/invoker_deafening_blast_png.vtex_c",
		alacrity = "panorama/images/spellicons/invoker/immortal/invoker_alacrity_png.vtex_c",
	},
	ITEMS = {
		hex = { menu = "Hex", names = { "item_sheepstick" }, target = "enemy", range = 800, delay = 0.02, icon = "panorama/images/items/sheepstick_png.vtex_c" },
		abyssal = { menu = "Abyssal Blade", names = { "item_abyssal_blade" }, target = "enemy", range = 160, delay = 0.02, pierce = true, icon = "panorama/images/items/abyssal_blade_png.vtex_c" },
		bloodthorn = { menu = "Bloodthorn", names = { "item_bloodthorn" }, target = "enemy", range = 900, delay = 0.02, icon = "panorama/images/items/bloodthorn_png.vtex_c" },
		orchid = { menu = "Orchid", names = { "item_orchid" }, target = "enemy", range = 900, delay = 0.02, icon = "panorama/images/items/orchid_png.vtex_c" },
		nullifier = { menu = "Nullifier", names = { "item_nullifier" }, target = "enemy", range = 900, delay = 0.15, pierce = true, icon = "panorama/images/items/nullifier_png.vtex_c" },
		ethereal = { menu = "Ethereal Blade", names = { "item_ethereal_blade" }, target = "enemy", range = 800, delay = 0.18, icon = "panorama/images/items/ethereal_blade_png.vtex_c" },
		crellas_crozier = { menu = "Crella's Crozier", names = { "item_crellas_crozier" }, target = "none", range = 850, delay = 0.02, icon = "panorama/images/items/crellas_crozier_png.vtex_c" },
		dagon = { menu = "Dagon", names = { "item_dagon_5", "item_dagon_4", "item_dagon_3", "item_dagon_2", "item_dagon" }, target = "enemy", range = 640, delay = 0.02, icon = "panorama/images/items/dagon_5_png.vtex_c" },
		shiva = { menu = "Shiva's Guard", names = { "item_shivas_guard" }, target = "none", range = 840, delay = 0.05, icon = "panorama/images/items/shivas_guard_png.vtex_c" },
		veil = { menu = "Veil of Discord", names = { "item_veil_of_discord" }, target = "none", range = 900, delay = 0.02, icon = "panorama/images/items/veil_of_discord_png.vtex_c" },
		gleipnir = { menu = "Gleipnir", names = { "item_gungir" }, target = "point", range = 1100, delay = 0.20, icon = "panorama/images/items/gungir_png.vtex_c" },
		atos = { menu = "Rod of Atos", names = { "item_rod_of_atos" }, target = "enemy", range = 1100, delay = 0.20, icon = "panorama/images/items/rod_of_atos_png.vtex_c" },
		eul = { menu = "Eul's Scepter", names = { "item_cyclone" }, target = "enemy", range = 550, delay = 0.02, cyclone = 2.5, icon = "panorama/images/items/cyclone_png.vtex_c" },
		wind_waker = { menu = "Wind Waker", names = { "item_wind_waker" }, target = "enemy", range = 550, delay = 0.02, cyclone = 2.5, icon = "panorama/images/items/wind_waker_png.vtex_c" },
		vessel = { menu = "Spirit Vessel", names = { "item_spirit_vessel" }, target = "enemy", range = 750, delay = 0.02, icon = "panorama/images/items/spirit_vessel_png.vtex_c" },
		urn = { menu = "Urn of Shadows", names = { "item_urn_of_shadows" }, target = "enemy", range = 750, delay = 0.02, icon = "panorama/images/items/urn_of_shadows_png.vtex_c" },
		essence_distiller = { menu = "Essence Distiller", names = { "item_essence_distiller" }, target = "enemy", range = 850, delay = 0.02, icon = "panorama/images/items/essence_distiller_png.vtex_c" },
		bloodslinger = { menu = "Bloodslinger", names = { "item_bloodslinger" }, target = "point", range = 1200, delay = 0.20, speed = 1400, icon = "panorama/images/items/bloodslinger_png.vtex_c" },
		starforge = { menu = "Starforge", names = { "item_starforge" }, target = "point", range = 600, delay = 2.50, icon = "panorama/images/items/starforge_png.vtex_c" },
		meteor_hammer = { menu = "Meteor Hammer", names = { "item_meteor_hammer" }, target = "point", range = 600, delay = 2.50, icon = "panorama/images/items/meteor_hammer_png.vtex_c" },
		skypiercer = { menu = "Skypiercer", names = { "item_skypiercer" }, target = "enemy", range = 500, delay = 0.02, icon = "panorama/images/items/skypiercer_png.vtex_c" },
		caduceus = { menu = "Caduceus", names = { "item_caduceus" }, target = "enemy", range = 850, delay = 0.02, icon = "panorama/images/items/caduceus_png.vtex_c" },
		diffusal = { menu = "Diffusal Blade", names = { "item_diffusal_blade" }, target = "enemy", range = 600, delay = 0.02, icon = "panorama/images/items/diffusal_blade_png.vtex_c" },
		disperser = { menu = "Disperser", names = { "item_disperser" }, target = "enemy", range = 600, delay = 0.02, icon = "panorama/images/items/disperser_png.vtex_c" },
		halberd = { menu = "Heaven's Halberd", names = { "item_heavens_halberd" }, target = "enemy", range = 500, delay = 0.02, icon = "panorama/images/items/heavens_halberd_png.vtex_c" },
		harpoon = { menu = "Harpoon", names = { "item_harpoon" }, target = "enemy", range = 700, delay = 0.20, icon = "panorama/images/items/harpoon_png.vtex_c" },
		force_staff = { menu = "Force Staff", names = { "item_force_staff" }, target = "enemy", range = 550, delay = 0.02, icon = "panorama/images/items/force_staff_png.vtex_c" },
		hurricane_pike = { menu = "Hurricane Pike", names = { "item_hurricane_pike" }, target = "enemy", range = 650, delay = 0.02, icon = "panorama/images/items/hurricane_pike_png.vtex_c" },
		refresher = { menu = "Refresher Orb", names = { "item_refresher", "item_refresher_shard" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/refresher_png.vtex_c" },
		bkb = { menu = "Black King Bar", names = { "item_black_king_bar" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/black_king_bar_png.vtex_c" },
		lotus = { menu = "Lotus Orb", names = { "item_lotus_orb" }, target = "self", range = 900, delay = 0.02, icon = "panorama/images/items/lotus_orb_png.vtex_c" },
		glimmer = { menu = "Glimmer Cape", names = { "item_glimmer_cape" }, target = "self", range = 600, delay = 0.02, icon = "panorama/images/items/glimmer_cape_png.vtex_c" },
		ghost = { menu = "Ghost Scepter", names = { "item_ghost" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/ghost_png.vtex_c" },
		bloodstone = { menu = "Bloodstone", names = { "item_bloodstone" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/bloodstone_png.vtex_c" },
		blade_mail = { menu = "Blade Mail", names = { "item_blade_mail" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/blade_mail_png.vtex_c" },
		manta = { menu = "Manta Style", names = { "item_manta" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/manta_png.vtex_c" },
		pipe = { menu = "Pipe of Insight", names = { "item_pipe" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/pipe_png.vtex_c" },
		crimson = { menu = "Crimson Guard", names = { "item_crimson_guard" }, target = "none", range = 0, delay = 0.02, icon = "panorama/images/items/crimson_guard_png.vtex_c" },
		solar = { menu = "Solar Crest", names = { "item_solar_crest" }, target = "self", range = 900, delay = 0.02, icon = "panorama/images/items/solar_crest_png.vtex_c" },
		mjollnir = { menu = "Mjollnir", names = { "item_mjollnir" }, target = "self", range = 900, delay = 0.02, icon = "panorama/images/items/mjollnir_png.vtex_c" },
		blink = { menu = "Blink Dagger", names = { "item_arcane_blink", "item_swift_blink", "item_overwhelming_blink", "item_blink" }, target = "point", range = 1200, delay = 0.02, icon = "panorama/images/items/blink_png.vtex_c" },
		fallen_sky = { menu = "Fallen Sky", names = { "item_fallen_sky" }, target = "point", range = 1200, delay = 1.00, neutral = true, icon = "panorama/images/items/fallen_sky_png.vtex_c" },
		jidi_pollen_bag = { menu = "Jidi Pollen Bag", names = { "item_jidi_pollen_bag" }, target = "none", range = 850, delay = 0.02, neutral = true, icon = "panorama/images/items/jidi_pollen_bag_png.vtex_c" },
		crippling_crossbow = { menu = "Crippling Crossbow", names = { "item_crippling_crossbow" }, target = "enemy", range = 700, delay = 0.15, neutral = true, icon = "panorama/images/items/crippling_crossbow_png.vtex_c" },
		brick = { menu = "Brick", names = { "item_brick" }, target = "enemy", range = 600, delay = 0.15, neutral = true, icon = "panorama/images/items/brick_png.vtex_c" },
		heavy_blade = { menu = "Heavy Blade", names = { "item_heavy_blade" }, target = "point", range = 700, delay = 0.15, neutral = true, icon = "panorama/images/items/heavy_blade_png.vtex_c" },
		demonicon = { menu = "Book of the Dead", names = { "item_demonicon" }, target = "none", range = 900, delay = 0.02, neutral = true, icon = "panorama/images/items/demonicon_png.vtex_c" },
		riftshadow_prism = { menu = "Riftshadow Prism", names = { "item_riftshadow_prism" }, target = "none", range = 900, delay = 0.02, neutral = true, icon = "panorama/images/items/riftshadow_prism_png.vtex_c" },
		kobold_cup = { menu = "Kobold Cup", names = { "item_kobold_cup" }, target = "none", range = 1000, delay = 0.02, neutral = true, icon = "panorama/images/items/kobold_cup_png.vtex_c" },
		minotaur_horn = { menu = "Minotaur Horn", names = { "item_minotaur_horn" }, target = "none", range = 0, delay = 0.02, neutral = true, icon = "panorama/images/items/minotaur_horn_png.vtex_c" },
		psychic_headband = { menu = "Psychic Headband", names = { "item_psychic_headband" }, target = "enemy", range = 650, delay = 0.02, neutral = true, icon = "panorama/images/items/psychic_headband_png.vtex_c" },
		idol_of_screeauk = { menu = "Idol of Scree'Auk", names = { "item_idol_of_screeauk" }, target = "none", range = 0, delay = 0.02, neutral = true, icon = "panorama/images/items/idol_of_screeauk_png.vtex_c" },
		ash_legion_shield = { menu = "Ash Legion Shield", names = { "item_ash_legion_shield" }, target = "none", range = 0, delay = 0.02, neutral = true, icon = "panorama/images/items/ash_legion_shield_png.vtex_c" },
		metamorphic_mandible = { menu = "Metamorphic Mandible", names = { "item_metamorphic_mandible" }, target = "none", range = 0, delay = 0.02, neutral = true, icon = "panorama/images/items/metamorphic_mandible_png.vtex_c" },
		seeds_of_serenity = { menu = "Seeds of Serenity", names = { "item_seeds_of_serenity" }, target = "point", range = 350, delay = 0.02, neutral = true, icon = "panorama/images/items/seeds_of_serenity_png.vtex_c" },
		polliwog_charm = { menu = "Polliwog Charm", names = { "item_polliwog_charm" }, target = "self", range = 1000, delay = 0.02, neutral = true, icon = "panorama/images/items/polliwog_charm_png.vtex_c" },
		mana_draught = { menu = "Mana Draught", names = { "item_mana_draught" }, target = "none", range = 0, delay = 0.02, neutral = true, icon = "panorama/images/items/mana_draught_png.vtex_c" },
		flicker = { menu = "Flicker", names = { "item_flicker" }, target = "none", range = 0, delay = 0.02, neutral = true, icon = "panorama/images/items/flicker_png.vtex_c" },
	},
	OFF_ORDER = {
		"hex", "abyssal", "bloodthorn", "orchid", "nullifier", "ethereal", "crellas_crozier",
		"dagon", "shiva", "veil", "gleipnir", "atos", "eul", "wind_waker",
		"vessel", "urn", "essence_distiller", "bloodslinger", "starforge", "meteor_hammer",
		"skypiercer", "caduceus", "diffusal", "disperser", "halberd", "harpoon", "refresher",
	},
	DEF_ORDER = { "bkb", "lotus", "glimmer", "ghost", "bloodstone", "blade_mail", "manta", "pipe", "crimson", "solar", "mjollnir" },
	NEUTRAL_OFF_ORDER = { "fallen_sky", "jidi_pollen_bag", "crippling_crossbow", "brick", "heavy_blade", "demonicon", "riftshadow_prism", "kobold_cup" },
	NEUTRAL_DEF_ORDER = { "minotaur_horn", "psychic_headband", "idol_of_screeauk", "ash_legion_shield", "metamorphic_mandible", "seeds_of_serenity", "polliwog_charm", "mana_draught", "flicker" },
	LINK_ORDER = {
		"force_staff", "caduceus", "hurricane_pike", "atos", "eul", "wind_waker",
		"nullifier", "diffusal", "disperser", "halberd", "skypiercer",
		"orchid", "bloodthorn", "ethereal", "dagon", "hex",
	},
	PALETTE_ITEMS = {
		"hex", "eul", "orchid", "atos", "meteor_hammer", "vessel",
		"nullifier", "ethereal", "crellas_crozier", "dagon", "shiva", "veil",
		"essence_distiller", "bloodslinger", "refresher", "bkb", "blink", "fallen_sky",
	},
	ACT_TO_CODE = {
		cold_snap = "a", ghost_walk = "b", ice_wall = "c", emp = "d", tornado = "e",
		alacrity = "f", sun_strike = "g", cataclysm = "h", forge_spirit = "i",
		chaos_meteor = "j", deafening_blast = "k",
		hex = "A", eul = "B", wind_waker = "C", orchid = "D", bloodthorn = "E",
		atos = "F", gleipnir = "G", meteor_hammer = "H", starforge = "I",
		vessel = "J", urn = "K", nullifier = "L", ethereal = "M", crellas_crozier = "N",
		dagon = "O", shiva = "P", veil = "Q", essence_distiller = "R",
		refresher = "S", bkb = "T", blink = "U", fallen_sky = "V", bloodslinger = "W",
	},
	CODE_TO_ACT = {
		a = "cold_snap", b = "ghost_walk", c = "ice_wall", d = "emp", e = "tornado",
		f = "alacrity", g = "sun_strike", h = "cataclysm", i = "forge_spirit",
		j = "chaos_meteor", k = "deafening_blast",
		A = "hex", B = "eul", C = "wind_waker", D = "orchid", E = "bloodthorn",
		F = "atos", G = "gleipnir", H = "meteor_hammer", I = "starforge",
		J = "vessel", K = "urn", L = "nullifier", M = "ethereal", N = "crellas_crozier",
		O = "dagon", P = "shiva", Q = "veil", R = "essence_distiller",
		S = "refresher", T = "bkb", U = "blink", V = "fallen_sky", W = "bloodslinger",
	},
	PAIRED_ITEMS = {
		meteor_hammer = {
			family = "hammer",
			left_icon = "panorama/images/items/meteor_hammer_png.vtex_c",
			right_icon = "panorama/images/items/starforge_png.vtex_c",
			priority = { "starforge", "meteor_hammer" },
		},
		starforge = {
			family = "hammer",
			left_icon = "panorama/images/items/meteor_hammer_png.vtex_c",
			right_icon = "panorama/images/items/starforge_png.vtex_c",
			priority = { "starforge", "meteor_hammer" },
		},
		orchid = {
			family = "orchid",
			left_icon = "panorama/images/items/orchid_png.vtex_c",
			right_icon = "panorama/images/items/bloodthorn_png.vtex_c",
			priority = { "bloodthorn", "orchid" },
		},
		bloodthorn = {
			family = "orchid",
			left_icon = "panorama/images/items/orchid_png.vtex_c",
			right_icon = "panorama/images/items/bloodthorn_png.vtex_c",
			priority = { "bloodthorn", "orchid" },
		},
		atos = {
			family = "atos",
			left_icon = "panorama/images/items/rod_of_atos_png.vtex_c",
			right_icon = "panorama/images/items/gungir_png.vtex_c",
			priority = { "gleipnir", "atos" },
		},
		gleipnir = {
			family = "atos",
			left_icon = "panorama/images/items/rod_of_atos_png.vtex_c",
			right_icon = "panorama/images/items/gungir_png.vtex_c",
			priority = { "gleipnir", "atos" },
		},
		eul = {
			family = "eul",
			left_icon = "panorama/images/items/cyclone_png.vtex_c",
			right_icon = "panorama/images/items/wind_waker_png.vtex_c",
			priority = { "wind_waker", "eul" },
		},
		wind_waker = {
			family = "eul",
			left_icon = "panorama/images/items/cyclone_png.vtex_c",
			right_icon = "panorama/images/items/wind_waker_png.vtex_c",
			priority = { "wind_waker", "eul" },
		},
		vessel = {
			family = "vessel",
			left_icon = "panorama/images/items/urn_of_shadows_png.vtex_c",
			right_icon = "panorama/images/items/spirit_vessel_png.vtex_c",
			priority = { "vessel", "urn" },
		},
		urn = {
			family = "vessel",
			left_icon = "panorama/images/items/urn_of_shadows_png.vtex_c",
			right_icon = "panorama/images/items/spirit_vessel_png.vtex_c",
			priority = { "vessel", "urn" },
		},
	},
	CYCLONE_MODS = {
		modifier_invoker_tornado = true,
		modifier_invoker_tornado_cyclone = true,
		modifier_eul_cyclone = true,
		modifier_wind_waker = true,
		modifier_windwaker = true,
		modifier_windwaker_cyclone = true,
		modifier_eul_wind_waker_thinker = true,
		modifier_brewmaster_storm_cyclone = true,
	},
	ESCAPE_ABILITIES = {
		antimage_blink = true,
		queenofpain_blink = true,
		faceless_void_time_walk = true,
		puck_phase_shift = true,
		puck_illusory_orb = true,
		puck_ethereal_jaunt = true,
		puck_waning_rift = true,
		storm_spirit_ball_lightning = true,
		ember_spirit_activate_fire_remnant = true,
		ember_spirit_sleight_of_fist = true,
		morphling_waveform = true,
		slark_pounce = true,
		slark_dark_pact = true,
		slark_shadow_dance = true,
		slark_depth_shroud = true,
		juggernaut_blade_fury = true,
		juggernaut_omni_slash = true,
		life_stealer_rage = true,
		phantom_assassin_phantom_strike = true,
		riki_blink_strike = true,
		riki_tricks_of_the_trade = true,
		mirana_leap = true,
		mirana_invis = true,
		pangolier_swashbuckle = true,
		pangolier_shield_crash = true,
		pangolier_rollup = true,
		magnataur_skewer = true,
		sandking_burrowstrike = true,
		phoenix_icarus_dive = true,
		phoenix_supernova = true,
		void_spirit_astral_step = true,
		void_spirit_dissimilate = true,
		weaver_shukuchi = true,
		weaver_time_lapse = true,
		abaddon_borrowed_time = true,
		ursa_enrage = true,
		tusk_snowball = true,
		obsidian_destroyer_astral_imprisonment = true,
		shadow_demon_disruption = true,
		omniknight_repel = true,
		phantom_lancer_doppelwalk = true,
		oracle_false_promise = true,
		troll_warlord_battle_trance = true,
		kez_grappling_claw = true,
		kez_falcon_rush = true,
		kez_ravens_veil = true,
		kez_raptor_dance = true,
		dark_willow_shadow_realm = true,
		shredder_timber_chain = true,
		monkey_king_tree_dance = true,
		monkey_king_mischief = true,
		earth_spirit_rolling_boulder = true,
		marci_companion_run = true,
		dawnbreaker_celestial_hammer = true,
		dawnbreaker_converge = true,
		dawnbreaker_solar_guardian = true,
		hoodwink_scurry = true,
		hoodwink_decoy = true,
		primal_beast_onslaught = true,
		snapfire_firesnap_cookie = true,
		windrunner_windrun = true,
		templar_assassin_meld = true,
		clinkz_wind_walk = true,
		bounty_hunter_wind_walk = true,
		nyx_assassin_spiked_carapace = true,
		nyx_assassin_vendetta = true,
		ringmaster_the_box = true,
		ringmaster_whoopee_cushion = true,
		spectre_reality = true,
		spectre_shadow_step = true,
		meepo_poof = true,
		meepo_petrify = true,
		meepo_megameepo = true,
		naga_siren_song_of_the_siren = true,
		dazzle_shallow_grave = true,
		dazzle_nothl_projection = true,
		necrolyte_ghost_shroud = true,
		winter_wyvern_cold_embrace = true,
		terrorblade_sunder = true,
		tinker_warp_grenade = true,
		muerta_pierce_the_veil = true,
		brewmaster_primal_split = true,
	},
	BKB_IMMUNE_ABILITIES = {
		juggernaut_blade_fury = true,
		juggernaut_omni_slash = true,
		life_stealer_rage = true,
		omniknight_repel = true,
		abaddon_borrowed_time = true,
		ursa_enrage = true,
		troll_warlord_battle_trance = true,
		dazzle_shallow_grave = true,
		oracle_false_promise = true,
		obsidian_destroyer_astral_imprisonment = true,
		shadow_demon_disruption = true,
		tusk_snowball = true,
		puck_phase_shift = true,
		void_spirit_dissimilate = true,
		phoenix_supernova = true,
		naga_siren_song_of_the_siren = true,
		brewmaster_primal_split = true,
		ringmaster_the_box = true,
		muerta_pierce_the_veil = true,
	},
	PASSIVE_TRIGGERS = {
		abaddon_borrowed_time = true,
		tidehunter_kraken_shell = true,
	},
	ESCAPE_ITEMS = {
		item_black_king_bar = true,
		item_manta = true,
		item_cyclone = true,
		item_wind_waker = true,
		item_force_staff = true,
		item_hurricane_pike = true,
		item_blink = true,
		item_arcane_blink = true,
		item_swift_blink = true,
		item_overwhelming_blink = true,
		item_satanic = true,
		item_minotaur_horn = true,
		item_flicker = true,
		item_force_boots = true,
		item_outworld_staff = true,
		item_book_of_shadows = true,
		item_trickster_cloak = true,
		item_glimmer_cape = true,
		item_invis_sword = true,
		item_silver_edge = true,
	},
	BKB_IMMUNE_ITEMS = {
		item_black_king_bar = true,
		item_minotaur_horn = true,
		item_outworld_staff = true,
		item_book_of_shadows = true,
	},
	DISPEL_ABILITIES = {
		life_stealer_rage = true,
		life_stealer_unfettered = true,
		juggernaut_blade_fury = true,
		slark_dark_pact = true,
		abaddon_aphotic_shield = true,
		abaddon_borrowed_time = true,
		oracle_fortunes_end = true,
		oracle_false_promise = true,
		legion_commander_press_the_attack = true,
		omniknight_repel = true,
		tidehunter_kraken_shell = true,
		brewmaster_primal_split = true,
		weaver_time_lapse = true,
		phantom_lancer_doppelwalk = true,
		troll_warlord_battle_trance = true,
		naga_siren_mirror_image = true,
		kez_raptor_dance = true,
		ursa_enrage = true,
		shadow_demon_demonic_cleanse = true,
	},
	DISPEL_ITEMS = {
		item_black_king_bar = true,
		item_manta = true,
		item_lotus_orb = true,
		item_cyclone = true,
		item_wind_waker = true,
		item_disperser = true,
		item_guardian_greaves = true,
		item_satanic = true,
		item_minotaur_horn = true,
		item_flicker = true,
		item_force_boots = true,
	},
	REFLECT_ABILITIES = {
		antimage_counterspell = true,
	},
	REFLECT_ITEMS = {
		item_lotus_orb = true,
		item_mirror_shield = true,
	},
	CHANNELS = {
		enigma_black_hole = true,
		bane_fiends_grip = true,
		crystal_maiden_freezing_field = true,
		witch_doctor_death_ward = true,
		pudge_dismember = true,
		shadow_shaman_shackles = true,
		pugna_life_drain = true,
		sandking_epicenter = true,
		warlock_upheaval = true,
		oracle_fortunes_end = true,
		tinker_rearm = true,
		tinker_keen_teleport = true,
		lion_mana_drain = true,
		keeper_of_the_light_illuminate = true,
		snapfire_mortimer_kisses = true,
		ringmaster_impalement = true,
		elder_titan_echo_stomp = true,
		dawnbreaker_solar_guardian = true,
		lich_sinister_gaze = true,
		monkey_king_primal_spring = true,
		windrunner_powershot = true,
		item_meteor_hammer = true,
		item_starforge = true,
	},
	HARD_LOCK_MODS = {
		modifier_faceless_void_chronosphere_freeze = true,
		modifier_enigma_black_hole_pull = true,
		modifier_enigma_black_hole_pull_scepter = true,
		modifier_legion_commander_duel = true,
		modifier_bane_fiends_grip = true,
		modifier_bane_fiends_grip_illusion = true,
		modifier_pudge_dismember = true,
		modifier_pudge_dismember_pull = true,
		modifier_shadow_shaman_shackles = true,
		modifier_beastmaster_primal_roar = true,
		modifier_magnataur_reverse_polarity = true,
		modifier_axe_berserkers_call = true,
		modifier_rubick_telekinesis = true,
		modifier_treant_overgrowth = true,
		modifier_primal_beast_pulverize = true,
		modifier_primal_beast_pulverize_self = true,
		modifier_void_spirit_aether_remnant_pull = true,
	},
	SS_NON_ULT_LOCK_MODS = {
		modifier_shadow_shaman_shackles = true,
		modifier_rubick_telekinesis = true,
		modifier_void_spirit_aether_remnant_pull = true,
	},
	SS_ALLY_SKILL_SET = {
		legion_commander_duel = true,
		faceless_void_chronosphere = true,
		faceless_void_time_zone = true,
		enigma_black_hole = true,
		enigma_malefice = true,
		magnataur_reverse_polarity = true,
		bane_fiends_grip = true,
		bane_nightmare = true,
		pudge_dismember = true,
		shadow_shaman_shackles = true,
		shadow_shaman_voodoo = true,
		beastmaster_primal_roar = true,
		axe_berserkers_call = true,
		treant_overgrowth = true,
		primal_beast_pulverize = true,
		batrider_flaming_lasso = true,
		winter_wyvern_winters_curse = true,
		rubick_telekinesis = true,
		void_spirit_aether_remnant = true,
		obsidian_destroyer_astral_imprisonment = true,
		shadow_demon_disruption = true,
		brewmaster_primal_split = true,
		ancient_apparition_cold_feet = true,
		ancient_apparition_ice_blast = true,
		nyx_assassin_impale = true,
		nyx_assassin_spiked_carapace = true,
		lion_impale = true,
		lion_voodoo = true,
		earthshaker_fissure = true,
		earthshaker_enchant_totem = true,
		earthshaker_echo_slam = true,
		tidehunter_ravage = true,
		sven_storm_bolt = true,
		chaos_knight_chaos_bolt = true,
		mirana_arrow = true,
		kunkka_torrent = true,
		kunkka_ghostship = true,
		sandking_burrowstrike = true,
		centaur_hoof_stomp = true,
		slardar_slithereen_crush = true,
		vengefulspirit_magic_missile = true,
		witch_doctor_paralyzing_cask = true,
		ogre_magi_fireblast = true,
		lina_light_strike_array = true,
		leshrac_split_earth = true,
		jakiro_ice_path = true,
		crystal_maiden_frostbite = true,
		hoodwink_bushwhack = true,
		dark_willow_cursed_crown = true,
		dark_willow_bramble_maze = true,
		naga_siren_ensnare = true,
		naga_siren_song_of_the_siren = true,
		meepo_earthbind = true,
		abyssal_underlord_pit_of_malice = true,
		spirit_breaker_charge_of_darkness = true,
		spirit_breaker_nether_strike = true,
		mars_spear = true,
		mars_arena_of_blood = true,
		tiny_avalanche = true,
		dragon_knight_dragon_tail = true,
		skeleton_king_hellfire_blast = true,
		alchemist_unstable_concoction = true,
		rattletrap_hookshot = true,
		earth_spirit_rolling_boulder = true,
		elder_titan_echo_stomp = true,
		gyrocopter_homing_missile = true,
		medusa_stone_gaze = true,
		monkey_king_boundless_strike = true,
		puck_dream_coil = true,
		ringmaster_wheel = true,
		ringmaster_tame_the_beasts = true,
		snapfire_firesnap_cookie = true,
		tusk_walrus_punch = true,
		warlock_rain_of_chaos = true,
		windrunner_shackleshot = true,
		ember_spirit_searing_chains = true,
		oracle_fortunes_end = true,
		storm_spirit_electric_vortex = true,
		grimstroke_soul_chain = true,
		phoenix_supernova = true,
		keeper_of_the_light_will_o_wisp = true,
		disruptor_kinetic_field = true,
		muerta_dead_shot = true,
	},
	SS_ALLY_ALIAS = {
		alchemist_unstable_concoction_throw = "alchemist_unstable_concoction",
		earthshaker_aftershock = "earthshaker_fissure",
		brewmaster_primal_split = "brewmaster_storm_cyclone",
	},
	SS_ALLY_ITEMS = {
		item_cyclone = "panorama/images/items/cyclone_png.vtex_c",
		item_wind_waker = "panorama/images/items/wind_waker_png.vtex_c",
		item_sheepstick = "panorama/images/items/sheepstick_png.vtex_c",
		item_rod_of_atos = "panorama/images/items/rod_of_atos_png.vtex_c",
		item_gungir = "panorama/images/items/gungir_png.vtex_c",
		item_abyssal_blade = "panorama/images/items/abyssal_blade_png.vtex_c",
		item_meteor_hammer = "panorama/images/items/meteor_hammer_png.vtex_c",
		item_starforge = "panorama/images/items/starforge_png.vtex_c",
	},
	SS_ENEMY_ITEMS = {
		item_meteor_hammer = "panorama/images/items/meteor_hammer_png.vtex_c",
		item_starforge = "panorama/images/items/starforge_png.vtex_c",
	},
	SS_MOD_TO_AB = {
		modifier_faceless_void_chronosphere_freeze = "faceless_void_chronosphere",
		modifier_faceless_void_time_zone_effect = "faceless_void_time_zone",
		modifier_enigma_black_hole_pull = "enigma_black_hole",
		modifier_enigma_black_hole_pull_scepter = "enigma_black_hole",
		modifier_legion_commander_duel = "legion_commander_duel",
		modifier_bane_fiends_grip = "bane_fiends_grip",
		modifier_bane_fiends_grip_illusion = "bane_fiends_grip",
		modifier_bane_nightmare = "bane_nightmare",
		modifier_pudge_dismember = "pudge_dismember",
		modifier_pudge_dismember_pull = "pudge_dismember",
		modifier_shadow_shaman_shackles = "shadow_shaman_shackles",
		modifier_shadow_shaman_voodoo = "shadow_shaman_voodoo",
		modifier_beastmaster_primal_roar = "beastmaster_primal_roar",
		modifier_beastmaster_primal_roar_stun = "beastmaster_primal_roar",
		modifier_magnataur_reverse_polarity = "magnataur_reverse_polarity",
		modifier_axe_berserkers_call = "axe_berserkers_call",
		modifier_treant_overgrowth = "treant_overgrowth",
		modifier_primal_beast_pulverize = "primal_beast_pulverize",
		modifier_primal_beast_pulverize_self = "primal_beast_pulverize",
		modifier_batrider_flaming_lasso = "batrider_flaming_lasso",
		modifier_winter_wyvern_winters_curse_aura = "winter_wyvern_winters_curse",
		modifier_winter_wyvern_winters_curse = "winter_wyvern_winters_curse",
		modifier_rubick_telekinesis = "rubick_telekinesis",
		modifier_void_spirit_aether_remnant_pull = "void_spirit_aether_remnant",
		modifier_obsidian_destroyer_astral_imprisonment_prison = "obsidian_destroyer_astral_imprisonment",
		modifier_shadow_demon_disruption = "shadow_demon_disruption",
		modifier_brewmaster_storm_cyclone = "brewmaster_storm_cyclone",
		modifier_ancientapparition_coldfeet_freeze = "ancient_apparition_cold_feet",
		modifier_nyx_assassin_impale = "nyx_assassin_impale",
		modifier_eul_cyclone = "item_cyclone",
		modifier_wind_waker = "item_wind_waker",
		modifier_windwaker = "item_wind_waker",
		modifier_windwaker_cyclone = "item_wind_waker",
		modifier_sheepstick_debuff = "item_sheepstick",
		modifier_rod_of_atos_debuff = "item_rod_of_atos",
		modifier_gungnir_debuff = "item_gungir",
		modifier_abyssal_blade_debuff = "item_abyssal_blade",
		modifier_meteor_hammer_stun = "item_meteor_hammer",
		modifier_starforge_stun = "item_starforge",
	},
	FORCED_MOVE_MODS = {
		modifier_batrider_flaming_lasso = true,
		modifier_magnataur_skewer_movement = true,
		modifier_pudge_meat_hook = true,
		modifier_mars_spear_impale = true,
		modifier_tiny_toss = true,
		modifier_tusk_walrus_kick_air_time = true,
		modifier_marci_grapple_victim_motion = true,
		modifier_magnataur_horn_toss = true,
		modifier_invoker_deafening_blast_knockback = true,
	},
	LANDING_MODS = {
		modifier_invoker_tornado = "cyclone",
		modifier_invoker_tornado_cyclone = "cyclone",
		modifier_eul_cyclone = "cyclone",
		modifier_wind_waker = "cyclone",
		modifier_windwaker = "cyclone",
		modifier_windwaker_cyclone = "cyclone",
		modifier_eul_wind_waker_thinker = "cyclone",
		modifier_brewmaster_storm_cyclone = "cyclone",
		modifier_obsidian_destroyer_astral_imprisonment_prison = "astral",
		modifier_shadow_demon_disruption = "astral",
		modifier_aegis_reincarnation_debuff = "aegis",
	},
	UNKILLABLE_MODS = {
		modifier_dazzle_shallow_grave = true,
		modifier_dazzle_nothl_projection_physical_body_debuff = true,
		modifier_oracle_false_promise = true,
		modifier_oracle_false_promise_timer = true,
		modifier_abaddon_borrowed_time = true,
		modifier_item_aeon_disk_buff = true,
		modifier_nyx_assassin_spiked_carapace = true,
		modifier_troll_warlord_battle_trance = true,
		modifier_skeleton_king_reincarnation_scepter_active = true,
		modifier_skeleton_king_vampiric_spirit_wraith = true,
		modifier_skeleton_king_wraith_form = true,
		modifier_templar_assassin_refraction_absorb = true,
	},
	IMMUNE_STATE_MAP = {
		[Enum.ModifierState.MODIFIER_STATE_DEBUFF_IMMUNE] = true,
		[Enum.ModifierState.MODIFIER_STATE_MAGIC_IMMUNE] = true,
	},
	BLINK_ITEMS = {
		item_blink = true,
		item_overwhelming_blink = true,
		item_swift_blink = true,
		item_arcane_blink = true,
		item_fallen_sky = true,
	},
	JUMP_ABILITIES = {
		antimage_blink = true,
		queenofpain_blink = true,
		faceless_void_time_walk = true,
		void_spirit_astral_step = true,
		phantom_assassin_phantom_strike = true,
		riki_blink_strike = true,
		storm_spirit_ball_lightning = true,
		morphling_waveform = true,
		puck_ethereal_jaunt = true,
		mirana_leap = true,
		slark_pounce = true,
		sandking_burrowstrike = true,
		magnataur_skewer = true,
		pangolier_swashbuckle = true,
		primal_beast_onslaught = true,
		earth_spirit_rolling_boulder = true,
		ember_spirit_activate_fire_remnant = true,
		axe_berserkers_call = true,
		enigma_black_hole = true,
		magnataur_reverse_polarity = true,
	},
	AOE_CANCEL_RAD = {
		sun_strike = 340,
		chaos_meteor = 560,
		emp = 680,
		deafening_blast = 560,
		tornado = 580,
		gleipnir = 480,
		bloodslinger = 440,
	},
	DISPEL_TARGETS = {
		modifier_item_aeon_disk_buff = true,
		modifier_necrolyte_sadist_active = true,
		modifier_ghost_state = true,
		modifier_windrunner_windrun = true,
		modifier_pugna_decrepify = true,
		modifier_dark_seer_surge = true,
		modifier_ursa_overpower = true,
		modifier_abaddon_aphotic_shield = true,
		modifier_monkey_king_quadruple_tap_bonuses = true,
		modifier_item_glimmer_cape_fade = true,
		modifier_rune_doubledamage = true,
		modifier_rune_haste = true,
		modifier_rune_regen = true,
		modifier_rune_arcane = true,
		modifier_rune_shield = true,
	},
	BKB_MODS = {
		modifier_black_king_bar_immune = true,
		modifier_life_stealer_rage = true,
		modifier_juggernaut_blade_fury = true,
		modifier_omniknight_repel = true,
	},
	DUST_MODS = {
		modifier_item_dustofappearance = true,
		modifier_item_dustofappearance_thinker = true,
	},
	DEFAULT_SLOTS = {
		[1] = { timed = true, smart_items = true, actions = { "cold_snap", "forge_spirit", "alacrity", "sun_strike" } },
		[2] = { timed = true, smart_items = true, actions = { "cold_snap", "ice_wall", "sun_strike" } },
		[3] = { timed = true, smart_items = true, actions = { "tornado", "emp", "sun_strike" } },
		[4] = { timed = true, smart_items = true, actions = { "tornado", "sun_strike", "chaos_meteor", "deafening_blast" } },
		[5] = { timed = true, smart_items = true, actions = { "tornado", "chaos_meteor", "deafening_blast", "cold_snap" } },
		[6] = { timed = true, smart_items = true, actions = { "cold_snap", "chaos_meteor", "deafening_blast", "sun_strike" } },
		[7] = { timed = true, smart_items = true, actions = { "tornado", "ice_wall", "chaos_meteor", "cold_snap" } },
		[8] = { timed = true, smart_items = true, actions = { "tornado", "emp", "chaos_meteor", "deafening_blast" } },
		[9] = { timed = true, smart_items = true, actions = { "tornado", "emp", "sun_strike", "chaos_meteor", "deafening_blast", "ice_wall" } },
		[10] = { timed = true, smart_items = true, actions = { "tornado", "emp", "cataclysm", "chaos_meteor", "deafening_blast" } },
		[11] = { timed = true, smart_items = true, actions = { "tornado", "emp", "cataclysm", "chaos_meteor", "deafening_blast", "refresher", "cataclysm", "chaos_meteor", "deafening_blast", "emp" } },
		[12] = { timed = true, smart_items = true, actions = { "cataclysm", "chaos_meteor", "deafening_blast", "ice_wall", "refresher", "cataclysm", "chaos_meteor", "deafening_blast", "emp" } },
	},
}

K.HUD_ITEM_MAP = {}
for _, id in ipairs(K.OFF_ORDER) do
	for _, nm in ipairs(K.ITEMS[id].names) do
		K.HUD_ITEM_MAP[nm] = { id = id, def = K.ITEMS[id], kind = "off" }
	end
end
for _, id in ipairs(K.DEF_ORDER) do
	for _, nm in ipairs(K.ITEMS[id].names) do
		K.HUD_ITEM_MAP[nm] = { id = id, def = K.ITEMS[id], kind = "def" }
	end
end
for _, nm in ipairs(K.ITEMS.blink.names) do
	K.HUD_ITEM_MAP[nm] = { id = "blink", def = K.ITEMS.blink, kind = "blink" }
end
for _, id in ipairs(K.NEUTRAL_OFF_ORDER) do
	for _, nm in ipairs(K.ITEMS[id].names) do
		K.HUD_ITEM_MAP[nm] = { id = id, def = K.ITEMS[id], kind = "neu_off" }
	end
end
for _, id in ipairs(K.NEUTRAL_DEF_ORDER) do
	for _, nm in ipairs(K.ITEMS[id].names) do
		K.HUD_ITEM_MAP[nm] = { id = id, def = K.ITEMS[id], kind = "neu_def" }
	end
end

K.RECIPE_STR = {}
for id, def in pairs(K.SPELLS) do
	if def.recipe then
		K.RECIPE_STR[id] = table.concat(def.recipe)
	end
end

local H = {}

function H.upd_parse_ver(s)
	local t = tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local a, b, c = t:match("^v?(%d+)%.(%d+)%.(%d+)$")
	if not a then
		return nil
	end
	return { tonumber(a), tonumber(b), tonumber(c) }
end

function H.upd_ver_cmp(va, vb)
	if not va or not vb then return nil end
	for i = 1, 3 do
		if va[i] < vb[i] then return -1 end
		if va[i] > vb[i] then return 1 end
	end
	return 0
end

function H.upd_read_file(path)
	if not path or not io or type(io.open) ~= "function" then
		return nil
	end
	local f = io.open(path, "rb")
	if not f then
		return nil
	end
	local data = f:read("*a")
	f:close()
	return data
end

function H.upd_write_file(path, content)
	if not path or type(content) ~= "string" or not io or type(io.open) ~= "function" then
		return false
	end
	local orig = H.upd_read_file(path)
	local bak = path .. ".backup"
	local tmp = path .. ".tmp"
	local bak_ok = false
	if orig and #orig > 0 then
		local fb = io.open(bak, "wb")
		if fb then
			local ok_bw = fb:write(orig)
			local ok_bf = fb:flush()
			local ok_bc = fb:close()
			if ok_bw and ok_bf ~= false and ok_bc ~= false and H.upd_read_file(bak) == orig then
				bak_ok = true
			end
		end
	end
	local has_rm = os and type(os.remove) == "function"
	local has_rn = os and type(os.rename) == "function"
	local ft = io.open(tmp, "wb")
	if ft then
		local ok_tw = ft:write(content)
		local ok_tf = ft:flush()
		local ok_tc = ft:close()
		local verify = H.upd_read_file(tmp)
		if ok_tw and ok_tf ~= false and ok_tc ~= false and verify == content then
			if has_rm and has_rn then
				local ok_ren = os.rename(tmp, path)
				if not ok_ren then
					os.remove(path)
					ok_ren = os.rename(tmp, path)
				end
				if ok_ren and H.upd_read_file(path) == content then
					return true
				end
			end
		end
		if has_rm then
			os.remove(tmp)
		end
	end
	local fw = io.open(path, "wb")
	if fw then
		local ok_fw = fw:write(content)
		local ok_ff = fw:flush()
		local ok_fc = fw:close()
		if ok_fw and ok_ff ~= false and ok_fc ~= false and H.upd_read_file(path) == content then
			return true
		end
	end
	if orig and #orig > 0 and H.upd_read_file(path) ~= orig then
		local restored = false
		if bak_ok and has_rn then
			restored = os.rename(bak, path) == true and H.upd_read_file(path) == orig
		end
		if not restored then
			local fr = io.open(path, "wb")
			if fr then
				fr:write(orig)
				fr:flush()
				fr:close()
			end
		end
	end
	return false
end

function H.upd_validate_script(body, target_ver)
	if type(body) ~= "string" or #body < K.UPD_MIN_BYTES then
		return false
	end
	if body:sub(1, 3) == "\239\187\191" then
		body = body:sub(4)
	end
	if body:find("^%s*<") then
		return false
	end
	local rv = body:match('^%s*VERSION%s*=%s*"([^"]+)"') or body:match('\r?\n%s*VERSION%s*=%s*"([^"]+)"')
	local rv_t = H.upd_parse_ver(rv)
	local tv_t = H.upd_parse_ver(target_ver)
	if not rv_t or not tv_t or H.upd_ver_cmp(rv_t, tv_t) ~= 0 then
		return false
	end
	if not body:find("return%s+script%s*$") then
		return false
	end
	if type(load) == "function" then
		local chunk = load(body, "invoker_pro_upd", "t")
		if not chunk then
			return false
		end
	end
	return true
end

function H.upd_kv_get(key, def)
	if type(db) == "userdata" or type(db) == "table" then
		local v = db[K.DB_KEY .. "_" .. key]
		if v ~= nil and v ~= "" then
			return v
		end
	end
	if Config and type(Config.ReadString) == "function" then
		local cv = Config.ReadString("invoker_pro", key, "")
		if cv ~= nil and cv ~= "" then
			return cv
		end
	end
	return def
end

function H.upd_kv_set(key, val)
	if type(db) == "userdata" or type(db) == "table" then
		if val == nil or val == "" then
			db[K.DB_KEY .. "_" .. key] = nil
		else
			db[K.DB_KEY .. "_" .. key] = val
		end
	end
	if Config and type(Config.WriteString) == "function" then
		Config.WriteString("invoker_pro", key, val == nil and "" or tostring(val))
	end
end

function H.upd_can_open(path)
	if not path or not io or type(io.open) ~= "function" then
		return false
	end
	local f = io.open(path, "rb")
	if not f then
		return false
	end
	f:close()
	return true
end

function H.upd_scripts_dir()
	local dir = ""
	if Engine and type(Engine.GetCheatDirectory) == "function" then
		dir = tostring(Engine.GetCheatDirectory() or ""):gsub("\\", "/"):gsub("/+$", "")
	end
	if dir ~= "" and (H.upd_can_open(dir .. "/scripts/" .. K.UPD_FILE) or H.upd_can_open(dir .. "/debug.log") or H.upd_can_open(dir .. "/gui.json")) then
		return dir .. "/scripts", dir
	end
	if H.upd_can_open("scripts/" .. K.UPD_FILE) or H.upd_can_open("debug.log") or H.upd_can_open("gui.json") then
		return "scripts", "."
	end
	if dir ~= "" then
		return dir .. "/scripts", dir
	end
	return nil, nil
end

function H.upd_is_browser_dup_name(fname)
	local low = tostring(fname or ""):lower()
	if low == "" or low == K.UPD_FILE:lower() then
		return false
	end
	if low:match("^invoker_pro%s*%(%d+%)") then
		return true
	end
	if low:match("^invoker_pro[_%-]%d+%.lua$") then
		return true
	end
	if low:match("^invoker_pro%s*%-") then
		return true
	end
	return false
end

function H.upd_read_log_scripts(cheat_dir)
	local out = {}
	if not cheat_dir or not io or type(io.open) ~= "function" then
		return out
	end
	local log_path = (cheat_dir == "." or cheat_dir == "") and "debug.log" or (cheat_dir .. "/debug.log")
	local f = io.open(log_path, "rb")
	if not f then
		return out
	end
	local txt = nil
	if type(f.seek) == "function" then
		local sz = f:seek("end")
		if type(sz) == "number" then
			f:seek("set", math.max(0, sz - 65536))
			txt = f:read(65536)
		end
	end
	if not txt then
		txt = f:read("*a")
	end
	f:close()
	if type(txt) ~= "string" or #txt == 0 then
		return out
	end
	local last_pos = nil
	local from = 1
	while true do
		local p = txt:find("loaded userscripts:", from, true)
		if not p then
			break
		end
		last_pos = p + 19
		from = last_pos
	end
	if not last_pos then
		return out
	end
	local chunk = txt:sub(last_pos)
	local started = false
	for raw in chunk:gmatch("([^\r\n]*)[\r\n]?") do
		local line = raw:gsub("^%s+", ""):gsub("%s+$", "")
		if line == "" then
			if started then
				break
			end
		else
			local valid = line:find("%.lua$") and (not line:find('[/\\:%*%?"<>|]')) and (not line:find("..", 1, true))
			if not valid then
				if started then
					break
				end
			else
				started = true
				out[#out + 1] = line
			end
		end
	end
	return out
end

function H.upd_inspect_file(path, fname)
	if not path or not io or type(io.open) ~= "function" then
		return nil
	end
	local f = io.open(path, "rb")
	if not f then
		return nil
	end
	local sz = nil
	local head_txt, tail_txt = nil, nil
	if type(f.seek) == "function" then
		sz = f:seek("end")
		if type(sz) == "number" then
			if sz < K.UPD_MIN_BYTES then
				f:close()
				return nil
			end
			f:seek("set", 0)
			head_txt = f:read(math.min(sz, 393216))
			f:seek("set", math.max(0, sz - 128))
			tail_txt = f:read(128)
		end
	end
	if not head_txt then
		head_txt = f:read("*a")
		tail_txt = head_txt and head_txt:sub(-128) or ""
		sz = head_txt and #head_txt or 0
	end
	f:close()
	if type(head_txt) ~= "string" or #head_txt < K.UPD_MIN_BYTES or type(tail_txt) ~= "string" then
		return nil
	end
	if not head_txt:find("ivp_group_hero", 1, true) then
		return nil
	end
	if not head_txt:find('HERO_NAME%s*=%s*"npc_dota_hero_invoker"') then
		return nil
	end
	if not head_txt:find('DB_KEY%s*=%s*"invoker_pro"') then
		return nil
	end
	if not tail_txt:find("return%s+script%s*$") then
		return nil
	end
	local ver = head_txt:match('\r?\n%s*VERSION%s*=%s*"(v?%d+%.%d+%.%d+)"') or head_txt:match('^%s*VERSION%s*=%s*"(v?%d+%.%d+%.%d+)"')
	local ver_t = H.upd_parse_ver(ver) or { 0, 0, 0 }
	return {
		name = fname,
		path = path,
		size = sz,
		ver = ver or "v0.0.0",
		ver_t = ver_t,
		is_canon = (fname:lower() == K.UPD_FILE:lower()),
	}
end

function H.upd_scan_files(include_log)
	local sdir, cdir = H.upd_scripts_dir()
	if not sdir then
		return {}
	end
	local cands = {}
	local seen = {}
	local function add_cand(nm)
		if type(nm) ~= "string" or nm == "" then
			return
		end
		local low = nm:lower()
		if not seen[low] then
			seen[low] = true
			cands[#cands + 1] = nm
		end
	end
	if include_log and cdir then
		local logged = H.upd_read_log_scripts(cdir)
		for i = 1, #logged do
			add_cand(logged[i])
		end
	end
	add_cand(K.UPD_FILE)
	for i = 1, 25 do
		add_cand("invoker_pro (" .. tostring(i) .. ").lua")
	end
	for i = 1, 15 do
		add_cand("invoker_pro(" .. tostring(i) .. ").lua")
		add_cand("invoker_pro_" .. tostring(i) .. ".lua")
		add_cand("invoker_pro-" .. tostring(i) .. ".lua")
	end
	add_cand("invoker_pro (1) (1).lua")
	add_cand("invoker_pro (2) (1).lua")
	add_cand("invoker_pro - Copy.lua")
	add_cand("invoker_pro - копия.lua")
	local found = {}
	for i = 1, #cands do
		local nm = cands[i]
		local rec = H.upd_inspect_file(sdir .. "/" .. nm, nm)
		if rec then
			found[#found + 1] = rec
		end
	end
	return found
end

function H.upd_consolidate_files()
	local sdir = H.upd_scripts_dir()
	if not sdir then
		return 0, 0, false
	end
	local files = H.upd_scan_files(true)
	if #files <= 1 then
		return 0, 0, false
	end
	local best = nil
	local canon = nil
	local had_prefix_old = false
	for i = 1, #files do
		local f = files[i]
		if f.is_canon then
			canon = f
		end
		if H.upd_ver_cmp(f.ver_t, K.DUP_GUARD_MIN_VER) < 0 then
			had_prefix_old = true
		end
		if not best then
			best = f
		else
			local cmp = H.upd_ver_cmp(f.ver_t, best.ver_t)
			if cmp > 0 or (cmp == 0 and f.is_canon and not best.is_canon) then
				best = f
			end
		end
	end
	local my_ver_t = H.upd_parse_ver(K.VERSION)
	if not best or (my_ver_t and H.upd_ver_cmp(best.ver_t, my_ver_t) < 0) then
		return 0, #files, false
	end
	local canon_path = sdir .. "/" .. K.UPD_FILE
	local canon_ok = false
	if canon and H.upd_ver_cmp(canon.ver_t, best.ver_t) == 0 then
		local cb = H.upd_read_file(canon.path)
		if cb and H.upd_validate_script(cb, canon.ver) then
			canon_ok = true
			canon_path = canon.path
		end
	end
	if not canon_ok then
		local src_bytes = H.upd_read_file(best.path)
		if src_bytes and H.upd_validate_script(src_bytes, best.ver) then
			if src_bytes:sub(1, 3) == "\239\187\191" then
				src_bytes = src_bytes:sub(4)
			end
			if H.upd_write_file(canon_path, src_bytes) and H.upd_read_file(canon_path) == src_bytes then
				canon_ok = true
			end
		end
	end
	if not canon_ok then
		return 0, #files - 1, false
	end
	local canon_low = canon_path:lower()
	local removed = 0
	local locked = 0
	for i = 1, #files do
		local f = files[i]
		if f.path:lower() ~= canon_low and not f.is_canon then
			if os and type(os.remove) == "function" then
				os.remove(f.path)
			end
			if H.upd_read_file(f.path) == nil then
				removed = removed + 1
				if Log and type(Log.Write) == "function" then
					Log.Write("[Better Invoker] Removed duplicate script: " .. f.name .. " (" .. f.ver .. ")")
				end
			else
				locked = locked + 1
				if Log and type(Log.Write) == "function" then
					Log.Write("[Better Invoker] Failed to remove duplicate script: " .. f.name)
				end
			end
		end
	end
	local need_reload = had_prefix_old or (my_ver_t ~= nil and H.upd_ver_cmp(best.ver_t, my_ver_t) > 0)
	return removed, locked, need_reload
end

do
	local cb_mgr = _G and _G["CallbacksManager"]
	local load_gen = (type(cb_mgr) == "table" and tonumber(cb_mgr.load_count)) or 0
	local now_clk = (os and type(os.clock) == "function") and os.clock() or 0
	local prev = _G and _G["__ivp_inst"] or nil
	local same_pass = type(prev) == "table" and prev.loaded == false and prev.gen == load_gen and math.abs(now_clk - (prev.at or 0)) < 15.0
	if same_pass then
		prev.blocked = (prev.blocked or 0) + 1
		if Log and type(Log.Write) == "function" then
			Log.Write("[Better Invoker] Skipped duplicate instance (" .. K.VERSION .. "), primary " .. tostring(prev.ver or "") .. " is already active")
		end
		return {}
	end
	local scan = _G and _G["__ivp_scan"] or nil
	local disk_files = nil
	if type(scan) == "table" and scan.gen == load_gen and math.abs(now_clk - (scan.at or 0)) < 15.0 and type(scan.files) == "table" then
		disk_files = scan.files
	else
		disk_files = H.upd_scan_files(true)
		if _G then
			_G["__ivp_scan"] = { gen = load_gen, at = now_clk, files = disk_files }
		end
	end
	local my_ver_t = H.upd_parse_ver(K.VERSION)
	if my_ver_t and #disk_files >= 2 then
		for i = 1, #disk_files do
			local f = disk_files[i]
			if H.upd_ver_cmp(f.ver_t, my_ver_t) > 0 then
				if Log and type(Log.Write) == "function" then
					Log.Write("[Better Invoker] Yielding " .. K.VERSION .. " to newer file " .. f.name .. " (" .. f.ver .. ")")
				end
				return {}
			end
		end
	end
	local prev_menu = Menu and type(Menu.Find) == "function" and Menu.Find("Heroes", "Hero List", "Invoker Pro", "Main Settings", "ivp_group_hero", "ivp_enable") ~= nil
	if prev_menu and #disk_files >= 2 then
		local shim_inst = { gen = load_gen, loaded = false, ver = K.VERSION, at = now_clk, cleanup_only = true }
		if _G then
			_G["__ivp_inst"] = shim_inst
		end
		local shim_done = false
		local shim_reload_at = nil
		return {
			OnScriptsLoaded = function()
				shim_inst.loaded = true
				if shim_done then
					return
				end
				shim_done = true
				if _G then
					_G["__ivp_scan"] = nil
				end
				local removed, locked = H.upd_consolidate_files()
				if removed > 0 then
					H.upd_kv_set("dup_cleaned", tostring(removed))
					local now_ts = (os and type(os.time) == "function") and os.time() or 0
					local last_ts = tonumber(H.upd_kv_get("dup_reload_at", 0)) or 0
					if now_ts == 0 or (now_ts - last_ts) >= 60 then
						shim_reload_at = ((os and type(os.clock) == "function") and os.clock() or 0) + 1.0
					elseif Render and type(Render.CenteredNotification) == "function" then
						Render.CenteredNotification(string.format(L("ivp_upd_toast_dedup"), removed), 7.0)
					end
				elseif locked > 0 and Render and type(Render.CenteredNotification) == "function" then
					Render.CenteredNotification(string.format(L("ivp_upd_toast_dedup_lock"), locked), 9.0)
				end
			end,
			OnUpdateEx = function()
				if not shim_reload_at then
					return
				end
				local in_game = Engine and type(Engine.IsInGame) == "function" and Engine.IsInGame()
				if in_game then
					return
				end
				local clk = (os and type(os.clock) == "function") and os.clock() or 0
				if clk >= shim_reload_at then
					shim_reload_at = nil
					local now_ts = (os and type(os.time) == "function") and os.time() or 0
					if now_ts > 0 then
						H.upd_kv_set("dup_reload_at", now_ts)
					end
					if Engine and type(Engine.ReloadScriptSystem) == "function" then
						Engine.ReloadScriptSystem()
					end
				end
			end,
		}
	end
	if _G then
		_G["__ivp_inst"] = { gen = load_gen, loaded = false, ver = K.VERSION, at = now_clk, cleanup_only = false }
	end
end

local ui = {}

do
	local tab = UI.Create("Heroes", "Hero List", "Invoker Pro")
	tab:Image("panorama/images/heroes/icons/npc_dota_hero_invoker_png.vtex_c")

	local p_main = tab:Create("Main Settings")
	local g_hero = p_main:Create("ivp_group_hero", Enum.GroupSide.Left)
	local g_items = p_main:Create("ivp_group_items", Enum.GroupSide.Right)
	local g_orbs = p_main:Create("ivp_group_orbs", Enum.GroupSide.Right)

	ui.enable = g_hero:Switch("ivp_enable", true, "\u{f011}")
	ui.enable:ToolTip("ivp_enable_tip")
	local g_extra = ui.enable:Gear("ivp_gear_extra")
	ui.debug = g_extra:Switch("ivp_debug", false, "\u{f188}")
	ui.debug:ToolTip("ivp_debug_tip")
	ui.manual_pause = g_extra:Slider("ivp_manual_pause", 0.0, 10.0, 1.5, "%.1f s")
	ui.manual_pause:Icon("\u{f017}")
	ui.manual_pause:ToolTip("ivp_manual_pause_tip")
	ui.timing_offset = g_extra:Slider("ivp_timing_offset", -150, 150, 0, "%d ms")
	ui.timing_offset:Icon("\u{f017}")
	ui.timing_offset:ToolTip("ivp_timing_offset_tip")
	ui.combo_speed = g_extra:Combo("ivp_combo_speed", { "ivp_spd_fast", "ivp_spd_normal", "ivp_spd_smooth" }, 0)
	ui.combo_speed:Icon("\u{f0e7}")
	ui.combo_speed:ToolTip("ivp_combo_speed_tip")
	ui.smart_tornado = g_extra:Switch("ivp_smart_tornado", true, "\u{f72e}")
	ui.smart_tornado:ToolTip("ivp_smart_tornado_tip")
	ui.tornado_escape_check = g_extra:Switch("ivp_tornado_escape_check", true, "\u{f3ed}")
	ui.tornado_escape_check:ToolTip("ivp_tornado_escape_check_tip")
	ui.smart_dyn_ss = g_extra:Switch("ivp_smart_dyn_ss", true, "\u{f0e7}")
	ui.smart_dyn_ss:ToolTip("ivp_smart_dyn_ss_tip")
	local dyn_list = {}
	for _, entry in ipairs(K.DYN_SPELLS) do
		dyn_list[#dyn_list + 1] = { entry.label, K.SPELLS[entry.id].icon, true }
	end
	ui.dyn_spells = g_extra:MultiSelect("ivp_dyn_spells", dyn_list, false)
	ui.dyn_spells:Icon("\u{f0d0}")
	ui.dyn_spells:ToolTip("ivp_dyn_spells_tip")
	ui.fog_combo_time = g_extra:Slider("ivp_fog_combo_time", 0.0, 2.5, 1.5, "%.1f s")
	ui.fog_combo_time:Icon("\u{f06e}")
	ui.fog_combo_time:ToolTip("ivp_fog_combo_time_tip")
	ui.fog_chase = g_extra:Switch("ivp_fog_chase", false, "\u{f70c}")
	ui.fog_chase:ToolTip("ivp_fog_chase_tip")

	ui.combo_key = g_hero:Bind("ivp_combo_key", Enum.ButtonCode.KEY_MOUSE5, "\u{f11c}")
	ui.combo_key:ToolTip("ivp_combo_key_tip")
	ui.combo_key:Properties(L("ivp_bind_combo_name"))

	ui.cursor_key = g_hero:Bind("ivp_cursor_key", Enum.ButtonCode.KEY_NONE, "\u{f05b}")
	ui.cursor_key:ToolTip("ivp_cursor_key_tip")
	ui.cursor_key:Properties(L("ivp_bind_cursor_name"))
	local g_cur = ui.cursor_key:Gear("ivp_gear_cursor")
	ui.cursor_follow = g_cur:Switch("ivp_cursor_follow", false, "\u{f245}")
	ui.cursor_follow:ToolTip("ivp_cursor_follow_tip")

	ui.precast_mode = g_hero:Combo("ivp_precast_mode", { "ivp_precast_off", "ivp_precast_key_mode", "ivp_precast_auto", "ivp_precast_smart" }, 1)
	ui.precast_mode:Icon("\u{f0d0}")
	ui.precast_mode:ToolTip("ivp_precast_mode_tip")

	ui.precast_key = g_hero:Bind("ivp_precast_key", Enum.ButtonCode.KEY_NONE, "\u{f192}")
	ui.precast_key:ToolTip("ivp_precast_key_tip")
	ui.precast_key:Properties(L("ivp_bind_precast_name"))

	ui.precast_d = g_hero:Switch("ivp_precast_d", true, "\u{f12e}")
	ui.precast_d:ToolTip("ivp_precast_d_tip")
	ui.cast_crafted = g_hero:Switch("ivp_cast_crafted", true, "\u{f0e7}")
	ui.cast_crafted:ToolTip("ivp_cast_crafted_tip")
	ui.cast_crafted_disabled = g_hero:Switch("ivp_cast_crafted_disabled", false, "\u{f021}")
	ui.cast_crafted_disabled:ToolTip("ivp_cast_crafted_disabled_tip")
	ui.continue_dynamic = g_hero:Switch("ivp_continue_dynamic", true, "\u{f0ec}")
	ui.continue_dynamic:ToolTip("ivp_continue_dynamic_tip")
	ui.aoe_cluster = g_hero:Switch("ivp_aoe_cluster", true, "\u{f0c0}")
	ui.aoe_cluster:ToolTip("ivp_aoe_cluster_tip")

	ui.cast_guard = g_hero:Switch("ivp_cast_guard", true, "\u{f05e}")
	ui.cast_guard:ToolTip("ivp_cast_guard_tip")
	local g_cg = ui.cast_guard:Gear("ivp_gear_cast_guard")
	ui.cast_guard_aoe = g_cg:Switch("ivp_cast_guard_aoe", true, "\u{f05b}")
	ui.cast_guard_aoe:ToolTip("ivp_cast_guard_aoe_tip")
	ui.cast_guard_manual = g_cg:Switch("ivp_cast_guard_manual", false, "\u{f256}")
	ui.cast_guard_manual:ToolTip("ivp_cast_guard_manual_tip")

	ui.shield_smart = g_hero:Switch("ivp_shield_smart", true, "\u{f3ed}")
	ui.shield_smart:ToolTip("ivp_shield_smart_tip")

	ui.umbrella_synergy = g_hero:Switch("ivp_umbrella_synergy", true, "\u{f0e8}")
	ui.umbrella_synergy:ToolTip("ivp_umbrella_synergy_tip")

	ui.items_enable = g_items:Switch("ivp_items_enable", true, "\u{f1de}")
	ui.items_enable:ToolTip("ivp_items_enable_tip")
	local g_cond = ui.items_enable:Gear("ivp_gear_item_cond")
	ui.bkb_enemies = g_cond:Slider("ivp_bkb_enemies", 1, 5, 2, "%d")
	ui.bkb_enemies:Icon("\u{f0c0}")
	ui.bkb_enemies:ToolTip("ivp_bkb_enemies_tip")
	ui.bkb_hp = g_cond:Slider("ivp_bkb_hp", 10, 90, 45, "%d%%")
	ui.bkb_hp:Icon("\u{f004}")
	ui.bkb_hp:ToolTip("ivp_bkb_hp_tip")
	ui.hex_no_overlap = g_cond:Switch("ivp_hex_no_overlap", true, "\u{f017}")
	ui.hex_no_overlap:ToolTip("ivp_hex_no_overlap_tip")
	ui.root_in_hex = g_cond:Switch("ivp_root_in_hex", false, K.ITEMS.atos.icon)
	ui.root_in_hex:ToolTip("ivp_root_in_hex_tip")
	ui.items_before_tornado = g_cond:MultiSelect("ivp_items_before_tornado", {
		{ "Hex", K.ITEMS.hex.icon, false },
		{ "Orchid", K.ITEMS.orchid.icon, false },
		{ "Bloodthorn", K.ITEMS.bloodthorn.icon, false },
		{ "Rod of Atos", K.ITEMS.atos.icon, false },
		{ "Gleipnir", K.ITEMS.gleipnir.icon, false },
		{ "Nullifier", K.ITEMS.nullifier.icon, false },
		{ "Ethereal Blade", K.ITEMS.ethereal.icon, false },
	}, false)
	ui.items_before_tornado:Icon("\u{f72e}")
	ui.items_before_tornado:ToolTip("ivp_items_before_tornado_tip")
	ui.mhammer_control_only = g_cond:Switch("ivp_mhammer_control_only", true, "\u{f0e7}")
	ui.mhammer_control_only:ToolTip("ivp_mhammer_control_only_tip")
	ui.refresher_min_cd = g_cond:Slider("ivp_refresher_min_cd", 1, 4, 2, "%d")
	ui.refresher_min_cd:Icon("\u{f021}")
	ui.refresher_min_cd:ToolTip("ivp_refresher_min_cd_tip")
	ui.blink_mode = g_cond:Combo("ivp_blink_mode", { "ivp_blink_off", "ivp_blink_init", "ivp_blink_smart" }, 0)
	ui.blink_mode:Icon("\u{f0e7}")
	ui.blink_mode:ToolTip("ivp_blink_mode_tip")
	ui.blink_safe_dist = g_cond:Slider("ivp_blink_safe_dist", 0, 350, 115, "%d")
	ui.blink_safe_dist:Icon("\u{f337}")
	ui.blink_safe_dist:ToolTip("ivp_blink_safe_dist_tip")

	local off_list = {}
	for _, id in ipairs(K.OFF_ORDER) do
		local d = K.ITEMS[id]
		off_list[#off_list + 1] = { d.menu, d.icon, true }
	end
	ui.items = g_items:MultiSelect("ivp_items", off_list, true)
	ui.items:Icon("\u{f009}")
	ui.items:ToolTip("ivp_items_tip")
	ui.items:DragAllowed(true)

	local def_list = {}
	for _, id in ipairs(K.DEF_ORDER) do
		local d = K.ITEMS[id]
		def_list[#def_list + 1] = { d.menu, d.icon, id == "bkb" }
	end
	ui.self_items = g_items:MultiSelect("ivp_self_items", def_list, false)
	ui.self_items:Icon("\u{f3ed}")
	ui.self_items:ToolTip("ivp_self_items_tip")
	ui.self_items:DragAllowed(true)

	local link_list = {
		{ "Cold Snap", K.SPELLS.cold_snap.icon, true },
	}
	for _, id in ipairs(K.LINK_ORDER) do
		local d = K.ITEMS[id]
		link_list[#link_list + 1] = { d.menu, d.icon, id == "force_staff" or id == "caduceus" or id == "atos" or id == "nullifier" or id == "orchid" }
	end
	ui.linkens = g_items:MultiSelect("ivp_linkens", link_list, false)
	ui.linkens:Image("panorama/images/items/sphere_png.vtex_c")
	ui.linkens:ToolTip("ivp_linkens_tip")
	ui.linkens:DragAllowed(true)

	ui.neutrals_enable = g_items:Switch("ivp_neutrals_enable", true, "\u{f005}")
	ui.neutrals_enable:ToolTip("ivp_neutrals_enable_tip")
	local g_neu = ui.neutrals_enable:Gear("ivp_gear_neutrals")
	ui.neutral_save_hp = g_neu:Slider("ivp_neutral_save_hp", 10, 85, 45, "%d%%")
	ui.neutral_save_hp:Icon("\u{f004}")
	ui.neutral_save_hp:ToolTip("ivp_neutral_save_hp_tip")
	ui.fallen_sky_control_only = g_neu:Switch("ivp_fallen_sky_control_only", true, K.ITEMS.fallen_sky.icon)
	ui.fallen_sky_control_only:ToolTip("ivp_fallen_sky_control_only_tip")
	local noff_list = {}
	for _, id in ipairs(K.NEUTRAL_OFF_ORDER) do
		local d = K.ITEMS[id]
		noff_list[#noff_list + 1] = { d.menu, d.icon, true }
	end
	ui.neutral_off = g_items:MultiSelect("ivp_neutral_off", noff_list, false)
	ui.neutral_off:Icon("\u{f0e7}")
	ui.neutral_off:ToolTip("ivp_neutral_off_tip")
	ui.neutral_off:DragAllowed(true)
	local ndef_list = {}
	for _, id in ipairs(K.NEUTRAL_DEF_ORDER) do
		local d = K.ITEMS[id]
		ndef_list[#ndef_list + 1] = { d.menu, d.icon, id ~= "flicker" }
	end
	ui.neutral_def = g_items:MultiSelect("ivp_neutral_def", ndef_list, false)
	ui.neutral_def:Icon("\u{f3ed}")
	ui.neutral_def:ToolTip("ivp_neutral_def_tip")
	ui.neutral_def:DragAllowed(true)

	ui.auto_orbs = g_orbs:Switch("ivp_auto_orbs", true, "\u{f021}")
	ui.auto_orbs:ToolTip("ivp_auto_orbs_tip")
	local g_orbs_cfg = ui.auto_orbs:Gear("ivp_gear_orbs")
	ui.default_orb = g_orbs_cfg:Combo("ivp_default_orb", { "ivp_orb_def_e", "ivp_orb_def_q", "ivp_orb_def_w", "ivp_orb_def_none" }, 0)
	ui.default_orb:Icon("\u{f192}")
	ui.default_orb:ToolTip("ivp_default_orb_tip")
	ui.default_orb_delay = g_orbs_cfg:Slider("ivp_default_orb_delay", 0.0, 10.0, 0.3, "%.1f s")
	ui.default_orb_delay:Icon("\u{f017}")
	ui.default_orb_delay:ToolTip("ivp_default_orb_delay_tip")
	ui.orb_user_delay = g_orbs_cfg:Slider("ivp_orb_user_delay", 0.0, 10.0, 1.5, "%.1f s")
	ui.orb_user_delay:Icon("\u{f254}")
	ui.orb_user_delay:ToolTip("ivp_orb_user_delay_tip")
	ui.quas_hp = g_orbs_cfg:Slider("ivp_quas_hp", 10, 95, 70, "%d%%")
	ui.quas_hp:Icon("\u{f004}")
	ui.quas_hp:ToolTip("ivp_quas_hp_tip")
	ui.wex_walk = g_orbs_cfg:Slider("ivp_wex_walk", 0.0, 2.0, 0.35, "%.2f s")
	ui.wex_walk:Icon("\u{f70c}")
	ui.wex_walk:ToolTip("ivp_wex_walk_tip")
	ui.exort_attack = g_orbs_cfg:Switch("ivp_exort_attack", true, "\u{f0e7}")
	ui.exort_attack:ToolTip("ivp_exort_attack_tip")

	ui.orb_mode = g_orbs:Combo("ivp_orb_mode", { "ivp_orb_outside", "ivp_orb_always", "ivp_orb_combo" }, 1)
	ui.orb_mode:Icon("\u{f1de}")
	ui.orb_mode:ToolTip("ivp_orb_mode_tip")

	ui.orb_allowed = g_orbs:MultiSelect("ivp_orb_allowed", {
		{ "Quas", "panorama/images/spellicons/invoker_quas_png.vtex_c", true },
		{ "Wex", "panorama/images/spellicons/invoker_wex_png.vtex_c", true },
		{ "Exort", "panorama/images/spellicons/invoker_exort_png.vtex_c", true },
	}, true)
	ui.orb_allowed:Icon("\u{f192}")
	ui.orb_allowed:ToolTip("ivp_orb_allowed_tip")

	local g_upd = p_main:Create("ivp_group_update", Enum.GroupSide.Right)
	ui.upd_mode = g_upd:Combo("ivp_upd_mode", { "ivp_upd_m_ask", "ivp_upd_m_auto", "ivp_upd_m_off" }, 0)
	ui.upd_mode:Icon("\u{f021}")
	ui.upd_mode:ToolTip("ivp_upd_mode_tip")
	ui.upd_status = g_upd:Label("ivp_upd_status_lbl", "\u{f05a}")
	ui.upd_check = g_upd:Button("ivp_upd_check", function() end)
	ui.upd_check:Icon("\u{f019}")
	ui.upd_check:ToolTip("ivp_upd_check_tip")
	ui.upd_changelog = g_upd:Button("ivp_upd_changelog", function() end)
	ui.upd_changelog:Icon("\u{f15c}")
	ui.upd_changelog:ToolTip("ivp_upd_changelog_tip")
	ui.upd_reload = g_upd:Button("ivp_upd_reload", function() end)
	ui.upd_reload:Icon("\u{f2f1}")
	ui.upd_reload:ToolTip("ivp_upd_reload_tip")
	ui.upd_reload:Visible(false)

	local p_panels = tab:Create("Panel Settings")
	local g_cd = p_panels:Create("ivp_group_cd_panel", Enum.GroupSide.Left)
	local g_bld = p_panels:Create("ivp_group_builder", Enum.GroupSide.Right)
	local g_cbar = p_panels:Create("ivp_group_combo_bar", Enum.GroupSide.Right)

	local p_cfg = tab:Create("Configs")
	local g_cfg = p_cfg:Create("ivp_group_configs", Enum.GroupSide.Left)
	local g_fcfg = p_cfg:Create("ivp_group_full_configs", Enum.GroupSide.Right)

	ui.cd_panel = g_cd:Switch("ivp_cd_panel", true, "\u{f009}")
	ui.cd_panel:ToolTip("ivp_cd_panel_tip")
	ui.cd_scale = g_cd:Slider("ivp_cd_scale", 70, 150, 100, "%d%%")
	ui.cd_scale:Icon("\u{f065}")
	ui.cd_style = g_cd:Combo("ivp_cd_style", { "ivp_style_classic", "ivp_style_rounded", "ivp_style_titan" }, 2)
	ui.cd_style:Icon("\u{f53f}")
	ui.icon_style = g_cd:Combo("ivp_icon_style", { "ivp_icon_classic", "ivp_icon_immortal" }, 0)
	ui.icon_style:Icon("\u{f03e}")
	ui.icon_style:ToolTip("ivp_icon_style_tip")
	ui.cd_click_invoke = g_cd:Switch("ivp_cd_click_invoke", true, "\u{f245}")
	ui.cd_click_invoke:ToolTip("ivp_cd_click_invoke_tip")
	ui.cd_orient = g_cd:Combo("ivp_cd_orient", { "ivp_cd_orient_h", "ivp_cd_orient_v", "ivp_cd_orient_g" }, 0)
	ui.cd_orient:Icon("\u{f03a}")
	ui.cd_format = g_cd:Combo("ivp_cd_format", { "ivp_cd_fmt_compact", "ivp_cd_fmt_extended" }, 0)
	ui.cd_format:Icon("\u{f036}")
	ui.cd_filter = g_cd:Combo("ivp_cd_filter", { "ivp_cd_flt_any", "ivp_cd_flt_cd" }, 0)
	ui.cd_filter:Icon("\u{f0b0}")
	ui.cd_show_cd = g_cd:Switch("ivp_cd_show_cd", true, "\u{f017}")
	ui.hide_under_menu = g_cd:Switch("ivp_hide_under_menu", false, "\u{f5fd}")
	ui.panels_ctrl_drag = g_cd:Switch("ivp_panels_ctrl_drag", false, "\u{f023}")
	ui.panels_ctrl_drag:ToolTip("ivp_panels_ctrl_drag_tip")

	ui.builder_key = g_bld:Bind("ivp_builder_key", Enum.ButtonCode.KEY_7, "\u{f11c}")
	ui.builder_key:ToolTip("ivp_builder_key_tip")
	ui.builder_key:Properties(L("ivp_bind_builder_name"))
	ui.builder_scale = g_bld:Slider("ivp_builder_scale", 75, 140, 100, "%d%%")
	ui.builder_scale:Icon("\u{f065}")
	ui.slot_count = g_bld:Slider("ivp_slot_count", 1, K.MAX_SLOTS, K.MAX_SLOTS, "%d")
	ui.slot_count:Icon("\u{f0cb}")
	ui.slot_count:ToolTip("ivp_slot_count_tip")
	ui.reset_combos = g_bld:Button("ivp_reset_combos", function() end)
	ui.reset_combos:Icon("\u{f0e2}")

	ui.combo_bar = g_cbar:Switch("ivp_combo_bar", true, "\u{f00a}")
	ui.combo_bar:ToolTip("ivp_combo_bar_tip")
	ui.combo_bar_scale = g_cbar:Slider("ivp_combo_bar_scale", 75, 140, 100, "%d%%")
	ui.combo_bar_scale:Icon("\u{f065}")
	ui.combo_bar_status = g_cbar:Switch("ivp_combo_bar_status", true, "\u{f05a}")
	ui.combo_bar_preview = g_cbar:Switch("ivp_combo_bar_preview", true, "\u{f03e}")

	ui.cfg_preset = g_cfg:Combo("ivp_cfg_preset", { "ivp_cfg_empty" }, 0)
	ui.cfg_preset:Icon("\u{f07c}")
	ui.cfg_preset:ToolTip("ivp_cfg_preset_tip")
	ui.cfg_load = g_cfg:Button("ivp_cfg_load", function() end)
	ui.cfg_load:Icon("\u{f07c}")
	ui.cfg_name = g_cfg:Input("ivp_cfg_name", "", "\u{f040}")
	ui.cfg_name:ToolTip("ivp_cfg_name_tip")
	ui.cfg_save = g_cfg:Button("ivp_cfg_save", function() end)
	ui.cfg_save:Icon("\u{f0c7}")
	ui.cfg_rename = g_cfg:Button("ivp_cfg_rename", function() end)
	ui.cfg_rename:Icon("\u{f304}")
	ui.cfg_delete = g_cfg:Button("ivp_cfg_delete", function() end)
	ui.cfg_delete:Icon("\u{f2ed}")
	ui.cfg_code = g_cfg:Input("ivp_cfg_code", "", "\u{f121}")
	ui.cfg_code:ToolTip("ivp_cfg_code_tip")
	ui.cfg_export = g_cfg:Button("ivp_cfg_export", function() end)
	ui.cfg_export:Icon("\u{f0c5}")
	ui.cfg_import = g_cfg:Button("ivp_cfg_import", function() end)
	ui.cfg_import:Icon("\u{f090}")
	ui.cfg_status = g_cfg:Label("ivp_cfg_status", "\u{f05a}")
	ui.slots_backup = g_cfg:Input("ivp_slots_backup", "")
	ui.slots_backup:Visible(false)
	ui.presets_backup = g_cfg:Input("ivp_presets_backup", "")
	ui.presets_backup:Visible(false)

	ui.fcfg_preset = g_fcfg:Combo("ivp_fcfg_preset", { "ivp_fcfg_empty" }, 0)
	ui.fcfg_preset:Icon("\u{f07c}")
	ui.fcfg_preset:ToolTip("ivp_fcfg_preset_tip")
	ui.fcfg_load = g_fcfg:Button("ivp_fcfg_load", function() end)
	ui.fcfg_load:Icon("\u{f07c}")
	ui.fcfg_name = g_fcfg:Input("ivp_fcfg_name", "", "\u{f040}")
	ui.fcfg_name:ToolTip("ivp_fcfg_name_tip")
	ui.fcfg_save = g_fcfg:Button("ivp_fcfg_save", function() end)
	ui.fcfg_save:Icon("\u{f0c7}")
	ui.fcfg_rename = g_fcfg:Button("ivp_fcfg_rename", function() end)
	ui.fcfg_rename:Icon("\u{f304}")
	ui.fcfg_delete = g_fcfg:Button("ivp_fcfg_delete", function() end)
	ui.fcfg_delete:Icon("\u{f2ed}")
	ui.fcfg_include_slots = g_fcfg:Switch("ivp_fcfg_include_slots", true, "\u{f00a}")
	ui.fcfg_include_slots:ToolTip("ivp_fcfg_include_slots_tip")
	ui.fcfg_code = g_fcfg:Input("ivp_fcfg_code", "", "\u{f121}")
	ui.fcfg_code:ToolTip("ivp_fcfg_code_tip")
	ui.fcfg_export = g_fcfg:Button("ivp_fcfg_export", function() end)
	ui.fcfg_export:Icon("\u{f0c5}")
	ui.fcfg_import = g_fcfg:Button("ivp_fcfg_import", function() end)
	ui.fcfg_import:Icon("\u{f090}")
	ui.fcfg_status = g_fcfg:Label("ivp_fcfg_status", "\u{f05a}")
	ui.fpresets_backup = g_fcfg:Input("ivp_fpresets_backup", "")
	ui.fpresets_backup:Visible(false)

	local p_auto = tab:Create("Auto Usage")
	local g_ss = p_auto:Create("ivp_group_ss", Enum.GroupSide.Left)
	local g_steal = p_auto:Create("ivp_group_steal", Enum.GroupSide.Left)
	local g_int = p_auto:Create("ivp_group_interrupt", Enum.GroupSide.Left)
	local g_cata = p_auto:Create("ivp_group_cata", Enum.GroupSide.Right)
	local g_ss_flt = p_auto:Create("ivp_group_ss_filter", Enum.GroupSide.Right)
	local g_ast = p_auto:Create("ivp_group_assist", Enum.GroupSide.Right)

	ui.ss_enable = g_ss:Switch("ivp_ss_enable", true, K.SPELLS.sun_strike.icon)
	ui.ss_enable:ToolTip("ivp_ss_enable_tip")
	ui.ss_min_mana = g_ss:Slider("ivp_ss_min_mana", 0, 80, 25, "%d%%")
	ui.ss_min_mana:Icon("\u{f295}")
	ui.ss_with_scepter = g_ss:Switch("ivp_ss_with_scepter", true, "\u{f0d0}")
	ui.ss_self_invoke = g_ss:Switch("ivp_ss_self_invoke", true, "\u{f021}")
	ui.ss_anti_overkill = g_ss:Switch("ivp_ss_anti_overkill", true, "\u{f3ed}")
	ui.ss_anti_overkill:ToolTip("ivp_ss_anti_overkill_tip")

	ui.ss_landing = g_ss:Switch("ivp_ss_landing", true, K.SPELLS.tornado.icon)
	local g_ssl = ui.ss_landing:Gear("ivp_gear_ss_landing")
	ui.ss_land_tp = g_ssl:Switch("ivp_ss_land_tp", true, "\u{f3c5}")
	ui.ss_tp_start = g_ssl:Switch("ivp_ss_tp_start", true, "\u{f06e}")
	ui.ss_tp_start:ToolTip("ivp_ss_tp_start_tip")
	ui.ss_land_cyclone = g_ssl:Switch("ivp_ss_land_cyclone", true, "\u{f72e}")
	ui.ss_land_lethal = g_ssl:Switch("ivp_ss_land_lethal", true, "\u{f0e7}")
	ui.ss_land_lethal:ToolTip("ivp_ss_land_lethal_tip")

	ui.ss_controlled = g_ss:Switch("ivp_ss_controlled", true, "\u{f05b}")
	local g_ssc = ui.ss_controlled:Gear("ivp_gear_ss_ctrl")
	ui.ss_ctrl_mode = g_ssc:Combo("ivp_ss_ctrl_mode", { "ivp_ss_mode_always", "ivp_ss_mode_lethal", "ivp_ss_mode_near" }, 1)
	ui.ss_ctrl_mode:Icon("\u{f0d0}")
	ui.ss_hard_always = g_ssc:Switch("ivp_ss_hard_always", true, "\u{f0e7}")
	ui.ss_channel = g_ssc:Switch("ivp_ss_channel", true, "\u{f017}")

	ui.ss_moving = g_ss:Switch("ivp_ss_moving", true, "\u{f70c}")
	local g_ssm = ui.ss_moving:Gear("ivp_gear_ss_moving")
	ui.ss_walk_time = g_ssm:Slider("ivp_ss_walk_time", 0.8, 3.5, 1.8, "%.1f s")
	ui.ss_walk_time:Icon("\u{f04e}")
	ui.ss_idle_time = g_ssm:Slider("ivp_ss_idle_time", 0.5, 3.0, 1.2, "%.1f s")
	ui.ss_idle_time:Icon("\u{f017}")
	ui.ss_dodge_pause = g_ssm:Switch("ivp_ss_dodge_pause", true, "\u{f04c}")
	ui.ss_steady_check = g_ssm:Switch("ivp_ss_steady_check", true, "\u{f140}")
	ui.ss_steady_check:ToolTip("ivp_ss_steady_check_tip")

	ui.ss_safety_rad = g_ss:Slider("ivp_ss_safety_rad", 0, 1500, 550, "%d")
	ui.ss_safety_rad:Icon("\u{f05b}")
	ui.ss_safety_rad:ToolTip("ivp_ss_safety_rad_tip")
	ui.ss_time_offset = g_ss:Slider("ivp_ss_time_offset", -0.35, 0.15, 0.00, "%.2f s")
	ui.ss_time_offset:Icon("\u{f017}")
	ui.ss_time_offset:ToolTip("ivp_ss_time_offset_tip")
	ui.ss_in_invis = g_ss:Switch("ivp_ss_in_invis", false, "\u{f06e}")
	ui.ss_in_invis:ToolTip("ivp_ss_in_invis_tip")
	ui.ss_cam_move = g_ss:Switch("ivp_ss_cam_move", false, "\u{f03d}")
	ui.ss_cam_move:ToolTip("ivp_ss_cam_move_tip")
	local g_sscam = ui.ss_cam_move:Gear("ivp_gear_ss_cam")
	ui.ss_cam_only = g_sscam:Switch("ivp_ss_cam_only", false, "\u{f06e}")
	ui.ss_cam_only:ToolTip("ivp_ss_cam_only_tip")
	ui.ss_cam_return = g_sscam:Switch("ivp_ss_cam_return", true, "\u{f0e2}")
	ui.ss_cam_return:ToolTip("ivp_ss_cam_return_tip")
	ui.ss_cam_return_delay = g_sscam:Slider("ivp_ss_cam_return_delay", 1.0, 5.0, 2.5, "%.1f s")
	ui.ss_cam_return_delay:Icon("\u{f017}")
	ui.ss_cam_return_delay:ToolTip("ivp_ss_cam_return_delay_tip")
	ui.ss_cam_cd = g_sscam:Slider("ivp_ss_cam_cd", 0.5, 10.0, 3.0, "%.1f s")
	ui.ss_cam_cd:Icon("\u{f017}")
	ui.ss_cam_cd:ToolTip("ivp_ss_cam_cd_tip")
	ui.ss_visual = g_ss:Switch("ivp_ss_visual", true, "\u{f06e}")
	local g_ssv = ui.ss_visual:Gear("ivp_gear_ss_vis")
	ui.ss_lethal_hp = g_ssv:Switch("ivp_ss_lethal_hp", false, "\u{f21e}")
	ui.ss_lethal_hp:ToolTip("ivp_ss_lethal_hp_tip")
	ui.ss_hp_only_lethal = g_ssv:Switch("ivp_ss_hp_only_lethal", false, "\u{f54c}")
	ui.ss_hp_only_lethal:ToolTip("ivp_ss_hp_only_lethal_tip")
	ui.ss_hp_scale = g_ssv:Slider("ivp_ss_hp_scale", 70, 160, 100, "%d%%")
	ui.ss_hp_scale:Icon("\u{f065}")
	ui.ss_hp_off_y = g_ssv:Slider("ivp_ss_hp_off_y", -120, 40, -38, "%d")
	ui.ss_hp_off_y:Icon("\u{f338}")
	ui.ss_predict_ring = g_ssv:Switch("ivp_ss_predict_ring", false, "\u{f140}")
	ui.ss_predict_ring:ToolTip("ivp_ss_predict_ring_tip")
	ui.ss_predict_style = g_ssv:Combo("ivp_ss_predict_style", { "ivp_ss_ring_solid", "ivp_ss_ring_glow", "ivp_ss_ring_dotted" }, 1)
	ui.ss_predict_style:Icon("\u{f53f}")
	ui.ss_predict_only_lethal = g_ssv:Switch("ivp_ss_predict_only_lethal", true, "\u{f54c}")
	ui.ss_predict_only_lethal:ToolTip("ivp_ss_predict_only_lethal_tip")
	ui.ss_predict_color = g_ssv:ColorPicker("ivp_ss_predict_color", Color(255, 112, 68, 215))
	ui.ss_notif_enable = g_ssv:Switch("ivp_ss_notif_enable", false, "\u{f0f3}")
	ui.ss_notif_enable:ToolTip("ivp_ss_notif_enable_tip")
	ui.ss_notif_side = g_ssv:Switch("ivp_ss_notif_side", true, "\u{f0a1}")
	ui.ss_notif_side:ToolTip("ivp_ss_notif_side_tip")
	ui.ss_notif_chat = g_ssv:Switch("ivp_ss_notif_chat", false, "\u{f075}")
	ui.ss_notif_chat:ToolTip("ivp_ss_notif_chat_tip")
	ui.ss_notif_dur = g_ssv:Slider("ivp_ss_notif_dur", 3.0, 10.0, 4.5, "%.1f s")
	ui.ss_notif_dur:Icon("\u{f017}")
	ui.ss_notif_until_min = g_ssv:Slider("ivp_ss_notif_until_min", 0, 60, 0, "%d min")
	ui.ss_notif_until_min:Icon("\u{f252}")
	ui.ss_notif_until_min:ToolTip("ivp_ss_notif_until_min_tip")
	ui.ss_quick_bar = g_ss:Switch("ivp_ss_quick_bar", true, "\u{f0c0}")
	ui.ss_quick_bar:ToolTip("ivp_ss_quick_bar_tip")
	local g_ssqb = ui.ss_quick_bar:Gear("ivp_gear_ss_quick_bar")
	ui.ss_quick_ctrl_rmb = g_ssqb:Switch("ivp_ss_quick_ctrl_rmb", true, "\u{f023}")
	ui.ss_quick_ctrl_rmb:ToolTip("ivp_ss_quick_ctrl_rmb_tip")
	ui.ss_quick_y_off = g_ssqb:Slider("ivp_ss_quick_y_off", -10, 80, 22, "%d px")
	ui.ss_quick_y_off:Icon("\u{f338}")
	ui.ss_quick_y_off:ToolTip("ivp_ss_quick_y_off_tip")
	ui.ss_quick_scale = g_ssqb:Slider("ivp_ss_quick_scale", 70, 150, 100, "%d%%")
	ui.ss_quick_scale:Icon("\u{f065}")
	ui.ss_quick_scale:ToolTip("ivp_ss_quick_scale_tip")

	ui.ss_roshan = g_steal:Switch("ivp_ss_roshan", false, "panorama/images/hud/icon_roshan_psd.vtex_c")
	ui.ss_tormentor = g_steal:Switch("ivp_ss_tormentor", false, "panorama/images/control_icons/24px/tormentor_png.vtex_c")

	ui.auto_interrupt = g_int:Switch("ivp_auto_interrupt", true, "\u{f0e7}")
	ui.auto_interrupt:ToolTip("ivp_auto_interrupt_tip")
	ui.interrupt_spells = g_int:MultiSelect("ivp_interrupt_spells", {
		{ "Cold Snap", K.SPELLS.cold_snap.icon, true },
		{ "Tornado", K.SPELLS.tornado.icon, true },
	}, true)
	ui.interrupt_spells:Icon("\u{f0d0}")
	ui.interrupt_spells:ToolTip("ivp_interrupt_spells_tip")
	ui.interrupt_spells:DragAllowed(true)
	ui.interrupt_tp = g_int:Switch("ivp_interrupt_tp", true, "\u{f3c5}")
	ui.interrupt_channels = g_int:Switch("ivp_interrupt_channels", true, "\u{f05e}")
	ui.interrupt_invoke = g_int:Switch("ivp_interrupt_invoke", true, "\u{f021}")
	ui.interrupt_invoke:ToolTip("ivp_interrupt_invoke_tip")

	ui.cata_enable = g_cata:Switch("ivp_cata_enable", true, K.SPELLS.cataclysm.icon)
	ui.cata_enable:ToolTip("ivp_cata_enable_tip")
	ui.cata_min_mana = g_cata:Slider("ivp_cata_min_mana", 0, 80, 25, "%d%%")
	ui.cata_min_mana:Icon("\u{f295}")
	ui.cata_mode = g_cata:Combo("ivp_cata_mode", { "ivp_ss_mode_always", "ivp_ss_mode_lethal", "ivp_ss_mode_near" }, 0)
	ui.cata_mode:Icon("\u{f0d0}")
	ui.cata_min_heroes = g_cata:Slider("ivp_cata_min_heroes", 1, 5, 2, "%d")
	ui.cata_min_heroes:Icon("\u{f0c0}")
	ui.cata_self_invoke = g_cata:Switch("ivp_cata_self_invoke", true, "\u{f021}")
	ui.cata_tornado = g_cata:Switch("ivp_cata_tornado", true, K.SPELLS.tornado.icon)
	ui.cata_refresher = g_cata:Switch("ivp_cata_refresher", false, K.ITEMS.refresher.icon)
	ui.cata_time_offset = g_cata:Slider("ivp_cata_time_offset", -0.35, 0.15, 0.00, "%.2f s")
	ui.cata_time_offset:Icon("\u{f017}")
	ui.cata_time_offset:ToolTip("ivp_cata_time_offset_tip")

	ui.ss_ally_skills = g_ss_flt:MultiSelect("ivp_ss_ally_skills", {}, true)
	ui.ss_ally_skills:Icon("\u{f0c0}")
	ui.ss_ally_skills:ToolTip("ivp_ss_ally_skills_tip")
	ui.ss_ally_skills:Visible(false)
	ui.ss_flt_empty_ally = g_ss_flt:Label("ivp_ss_flt_empty_ally", "\u{f0c0}")

	ui.ss_enemy_skills = g_ss_flt:MultiSelect("ivp_ss_enemy_skills", {}, true)
	ui.ss_enemy_skills:Icon("\u{f05b}")
	ui.ss_enemy_skills:ToolTip("ivp_ss_enemy_skills_tip")
	ui.ss_enemy_skills:Visible(false)
	ui.ss_flt_empty_enemy = g_ss_flt:Label("ivp_ss_flt_empty_enemy", "\u{f05b}")

	ui.cata_use_skill_filter = g_ss_flt:Switch("ivp_cata_use_skill_filter", true, K.SPELLS.cataclysm.icon)
	ui.cata_use_skill_filter:ToolTip("ivp_cata_use_skill_filter_tip")

	ui.auto_ghost_hp = g_ast:Switch("ivp_auto_ghost_hp", false, "\u{f06e}")
	ui.auto_ghost_hp:ToolTip("ivp_auto_ghost_hp_tip")
	local g_ghost = ui.auto_ghost_hp:Gear("ivp_gear_ghost")
	ui.ghost_hp_pct = g_ghost:Slider("ivp_ghost_hp_pct", 5, 50, 20, "%d%%")
	ui.ghost_hp_pct:Icon("\u{f004}")
	ui.ghost_wex_after = g_ghost:Switch("ivp_ghost_wex_after", true, "\u{f0e7}")

	ui.combo_end_ghost = g_ast:Combo("ivp_combo_end_ghost", { "ivp_ceg_off", "ivp_ceg_done", "ivp_ceg_lowhp", "ivp_ceg_always" }, 0)
	ui.combo_end_ghost:Icon("\u{f06e}")
	ui.combo_end_ghost:ToolTip("ivp_combo_end_ghost_tip")
	local g_ceg = ui.combo_end_ghost:Gear("ivp_gear_ceg")
	ui.combo_end_ghost_hp = g_ceg:Slider("ivp_combo_end_ghost_hp", 10, 80, 40, "%d%%")
	ui.combo_end_ghost_hp:Icon("\u{f004}")
	ui.combo_end_ghost_wex = g_ceg:Switch("ivp_combo_end_ghost_wex", true, "\u{f0e7}")

	ui.def_tornado = g_ast:Switch("ivp_def_tornado", false, "\u{f72e}")
	ui.def_tornado:ToolTip("ivp_def_tornado_tip")
	local g_dt = ui.def_tornado:Gear("ivp_gear_def_tornado")
	ui.def_tornado_hp = g_dt:Slider("ivp_def_tornado_hp", 10, 60, 30, "%d%%")
	ui.def_tornado_hp:Icon("\u{f004}")
	ui.def_tornado_range = g_dt:Slider("ivp_def_tornado_range", 250, 900, 500, "%d")
	ui.def_tornado_range:Icon("\u{f1ce}")

	ui.anti_init = g_ast:Switch("ivp_anti_init", false, "\u{f3ed}")
	ui.anti_init:ToolTip("ivp_anti_init_tip")
	local g_ai = ui.anti_init:Gear("ivp_gear_anti_init")
	ui.anti_init_spells = g_ai:MultiSelect("ivp_anti_init_spells", {
		{ "Hex", K.ITEMS.hex.icon, true },
		{ "Cold Snap", K.SPELLS.cold_snap.icon, true },
		{ "Tornado", K.SPELLS.tornado.icon, true },
		{ "Deafening Blast", K.SPELLS.deafening_blast.icon, true },
		{ "Eul's Scepter", K.ITEMS.eul.icon, false },
		{ "Ghost Walk", K.SPELLS.ghost_walk.icon, false },
	}, true)
	ui.anti_init_spells:Icon("\u{f0d0}")
	ui.anti_init_spells:ToolTip("ivp_anti_init_spells_tip")
	ui.anti_init_spells:DragAllowed(true)
	ui.anti_init_radius = g_ai:Slider("ivp_anti_init_radius", 300, 900, 550, "%d")
	ui.anti_init_radius:Icon("\u{f1ce}")
	ui.anti_init_allies = g_ai:Switch("ivp_anti_init_allies", false, "\u{f0c0}")
	ui.anti_init_allies:ToolTip("ivp_anti_init_allies_tip")
	ui.anti_init_charge = g_ai:Switch("ivp_anti_init_charge", true, "\u{f0e7}")
	ui.anti_init_charge:ToolTip("ivp_anti_init_charge_tip")
	ui.anti_init_invoke = g_ai:Switch("ivp_anti_init_invoke", true, "\u{f021}")
	ui.anti_init_invoke:ToolTip("ivp_anti_init_invoke_tip")

	ui.auto_dispel = g_ast:Switch("ivp_auto_dispel", false, K.SPELLS.tornado.icon)
	ui.auto_dispel:ToolTip("ivp_auto_dispel_tip")
	local g_disp = ui.auto_dispel:Gear("ivp_gear_dispel")
	ui.dispel_invoke = g_disp:Switch("ivp_dispel_invoke", false, "\u{f021}")
	ui.dispel_range = g_disp:Slider("ivp_dispel_range", 600, 1800, 1200, "%d")
	ui.dispel_range:Icon("\u{f1ce}")

	ui.auto_alacrity = g_ast:Switch("ivp_auto_alacrity", false, K.SPELLS.alacrity.icon)
	ui.auto_alacrity:ToolTip("ivp_auto_alacrity_tip")
	local g_alac = ui.auto_alacrity:Gear("ivp_gear_alacrity")
	ui.alacrity_ally = g_alac:Switch("ivp_alacrity_ally", true, "\u{f0c0}")
	ui.alacrity_priority = g_alac:Combo("ivp_alacrity_priority", { "ivp_alac_prio_list", "ivp_alac_prio_dmg" }, 0)
	ui.alacrity_priority:Icon("\u{f0cb}")
	ui.alacrity_priority:ToolTip("ivp_alacrity_priority_tip")
	ui.alacrity_targets = g_alac:MultiSelect("ivp_alacrity_targets", {
		{ "Forged Spirit", K.SPELLS.forge_spirit.icon, false },
	}, true)
	ui.alacrity_targets:Icon("\u{f0c0}")
	ui.alacrity_targets:DragAllowed(true)
	ui.alacrity_targets:ToolTip("ivp_alacrity_targets_tip")
	ui.alacrity_in_combo = g_alac:Switch("ivp_alacrity_in_combo", false, "\u{f0e7}")
	ui.alacrity_in_combo:ToolTip("ivp_alacrity_in_combo_tip")
	ui.alacrity_invoke = g_alac:Switch("ivp_alacrity_invoke", false, "\u{f021}")
	ui.alacrity_mana = g_alac:Slider("ivp_alacrity_mana", 10, 80, 35, "%d%%")
	ui.alacrity_mana:Icon("\u{f295}")
	ui.alacrity_min_start = g_alac:Slider("ivp_alacrity_min_start", 0, 60, 0, "%d min")
	ui.alacrity_min_start:Icon("\u{f017}")
	ui.alacrity_min_start:ToolTip("ivp_alacrity_min_start_tip")
	ui.alacrity_min_end = g_alac:Slider("ivp_alacrity_min_end", 0, 90, 0, "%d min")
	ui.alacrity_min_end:Icon("\u{f017}")
	ui.alacrity_min_end:ToolTip("ivp_alacrity_min_end_tip")

	local p_binds = tab:Create("Binds")
	local g_sbinds = p_binds:Create("ivp_group_slot_binds", Enum.GroupSide.Left)
	local g_self = p_binds:Create("ivp_group_self_binds", Enum.GroupSide.Right)
	local g_sbind = p_binds:Create("ivp_group_spell_binds", Enum.GroupSide.Right)

	ui.switch_enable = g_sbinds:Switch("ivp_switch_enable", false, "\u{f074}")
	ui.switch_enable:ToolTip("ivp_switch_enable_tip")
	local g_sw = ui.switch_enable:Gear("ivp_gear_switch")
	ui.switch_wrap = g_sw:Switch("ivp_switch_wrap", true, "\u{f021}")
	ui.switch_wrap:ToolTip("ivp_switch_wrap_tip")
	ui.switch_skip_empty = g_sw:Switch("ivp_switch_skip_empty", true, "\u{f0b0}")
	ui.switch_skip_empty:ToolTip("ivp_switch_skip_empty_tip")
	ui.switch_include_dyn = g_sw:Switch("ivp_switch_include_dyn", true, "\u{f0d0}")
	ui.switch_include_dyn:ToolTip("ivp_switch_include_dyn_tip")
	ui.switch_wheel = g_sw:Combo("ivp_switch_wheel", { "ivp_switch_wheel_off", "ivp_switch_wheel_ctrl", "ivp_switch_wheel_alt", "ivp_switch_wheel_bar" }, 0)
	ui.switch_wheel:Icon("\u{f245}")
	ui.switch_wheel:ToolTip("ivp_switch_wheel_tip")
	ui.switch_hold_delay = g_sw:Slider("ivp_switch_hold_delay", 100, 700, 250, "%d ms")
	ui.switch_hold_delay:Icon("\u{f252}")
	ui.switch_hold_delay:ToolTip("ivp_switch_hold_delay_tip")
	ui.switch_hold_speed = g_sw:Slider("ivp_switch_hold_speed", 60, 450, 160, "%d ms")
	ui.switch_hold_speed:Icon("\u{f3fd}")
	ui.switch_hold_speed:ToolTip("ivp_switch_hold_speed_tip")
	ui.switch_toast = g_sw:Switch("ivp_switch_toast", true, "\u{f075}")
	ui.switch_toast:ToolTip("ivp_switch_toast_tip")
	ui.switch_next = g_sbinds:Bind("ivp_switch_next", Enum.ButtonCode.KEY_RIGHT, "\u{f061}")
	ui.switch_next:ToolTip("ivp_switch_next_tip")
	ui.switch_next:Properties(L("ivp_bind_switch_next_name"))
	ui.switch_prev = g_sbinds:Bind("ivp_switch_prev", Enum.ButtonCode.KEY_LEFT, "\u{f060}")
	ui.switch_prev:ToolTip("ivp_switch_prev_tip")
	ui.switch_prev:Properties(L("ivp_bind_switch_prev_name"))

	ui.slot_bind_d = g_sbinds:Bind("ivp_slot_bind_d", Enum.ButtonCode.KEY_NONE, "\u{f0d0}")
	ui.slot_bind_d:Properties(L("ivp_bind_slot_name") .. " D")
	ui.slot_binds = {}
	for i = 1, K.MAX_SLOTS do
		local b = g_sbinds:Bind("ivp_slot_bind_" .. i, Enum.ButtonCode.KEY_NONE, "\u{f0cb}")
		b:Properties(L("ivp_bind_slot_name") .. " " .. i)
		ui.slot_binds[i] = b
	end

	ui.bind_self_ghost = g_self:Bind("ivp_bind_self_ghost", Enum.ButtonCode.KEY_NONE, "\u{f06e}")
	ui.bind_self_ghost:Properties(L("ivp_bind_self_name") .. " Ghost")
	local g_sgw = ui.bind_self_ghost:Gear("ivp_gear_self_ghost")
	ui.self_ghost_wex = g_sgw:Switch("ivp_self_ghost_wex", true, "\u{f0e7}")
	ui.ghost_purge_save = g_sgw:Switch("ivp_ghost_purge_save", true, "\u{f3ed}")
	ui.ghost_purge_save:ToolTip("ivp_ghost_purge_save_tip")
	ui.bind_self_alacrity = g_self:Bind("ivp_bind_self_alacrity", Enum.ButtonCode.KEY_NONE, "\u{f0e7}")
	ui.bind_self_alacrity:Properties(L("ivp_bind_self_name") .. " Alacrity")

	ui.spell_bind_quick = g_sbind:Switch("ivp_spell_bind_quick", false, "\u{f0e7}")
	ui.spell_bind_quick:ToolTip("ivp_spell_bind_quick_tip")
	ui.spell_binds = {}
	ui.spell_bind_modes = {}
	for _, id in ipairs(K.BIND_SPELLS) do
		local sb = g_sbind:Bind("ivp_sb_" .. id, Enum.ButtonCode.KEY_NONE, "\u{f0d0}")
		sb:Image(K.SPELLS[id].icon)
		sb:Properties(L("ivp_bind_spell_name") .. " " .. id)
		local g_sp = sb:Gear("ivp_sb_" .. id)
		local mc = g_sp:Combo("ivp_sb_mode_lbl", { "ivp_sb_mode_global", "ivp_sb_mode_cast", "ivp_sb_mode_inv" }, 0)
		mc:Icon("\u{f1de}")
		ui.spell_bind_modes[id] = mc
		if id == "ice_wall" then
			ui.sb_wall_angled = g_sp:Switch("ivp_sb_wall_angled", true, "\u{f05b}")
		end
		ui.spell_binds[id] = sb
	end

	local p_ind = tab:Create("Additional Settings")
	local g_tgt = p_ind:Create("ivp_group_target", Enum.GroupSide.Left)
	local g_hr = p_ind:Create("ivp_group_hitrun", Enum.GroupSide.Right)
	local g_unt = p_ind:Create("ivp_group_units", Enum.GroupSide.Left)
	local g_hud = p_ind:Create("ivp_group_hud_ind", Enum.GroupSide.Right)

	ui.target_style = g_tgt:Combo("ivp_target_style", { "ivp_target_locked", "ivp_target_free" }, 0)
	ui.target_style:Icon("\u{f05b}")
	ui.target_radius = g_tgt:Slider("ivp_target_radius", 500, 2200, 1200, "%d")
	ui.target_radius:Icon("\u{f1ce}")
	ui.target_indicator = g_tgt:Switch("ivp_target_indicator", true, "\u{f06e}")
	local g_tgt_ind = ui.target_indicator:Gear("ivp_gear_target_ind")
	ui.target_ind_size = g_tgt_ind:Slider("ivp_target_ind_size", 12, 44, 22, "%d")
	ui.target_ind_size:Icon("\u{f065}")
	ui.target_ind_alpha = g_tgt_ind:Slider("ivp_target_ind_alpha", 25, 100, 100, "%d%%")
	ui.target_ind_alpha:Icon("\u{f042}")
	ui.target_ind_color = g_tgt_ind:ColorPicker("ivp_target_ind_color", Color(232, 98, 90, 210), "\u{f53f}")
	ui.target_tracer = g_tgt:Switch("ivp_target_tracer", true, "\u{f124}")
	ui.target_tracer:ToolTip("ivp_target_tracer_tip")
	ui.target_works_on = g_tgt:MultiSelect("ivp_target_works_on", {
		{ "Illusions", "panorama/images/spellicons/naga_siren_mirror_image_png.vtex_c", false },
		{ "Clones", "panorama/images/spellicons/meepo_divided_we_stand_png.vtex_c", true },
		{ "Spirit Bear", "panorama/images/spellicons/lone_druid_spirit_bear_png.vtex_c", true },
	}, true)
	ui.target_works_on:Icon("\u{f0c0}")
	ui.target_works_on:ToolTip("ivp_target_works_on_tip")
	ui.target_unsafe = g_tgt:Switch("ivp_target_unsafe", false, "\u{f071}")
	ui.target_unsafe:ToolTip("ivp_target_unsafe_tip")

	ui.hitrun = g_hr:Switch("ivp_hitrun", true, "\u{f70c}")
	ui.hitrun:ToolTip("ivp_hitrun_tip")
	ui.attack_in_combo = g_hr:Switch("ivp_attack_in_combo", true, "\u{f0e7}")
	ui.move_style = g_hr:Combo("ivp_move_style", { "ivp_move_enemy", "ivp_move_cursor", "ivp_move_none" }, 0)
	ui.move_style:Icon("\u{f4d7}")
	ui.no_target_mode = g_hr:Combo("ivp_no_target_mode", { "ivp_no_target_move", "ivp_no_target_idle" }, 0)
	ui.no_target_mode:Icon("\u{f245}")
	ui.keep_distance = g_hr:Slider("ivp_keep_distance", 0, 100, 65, "%d%%")
	ui.keep_distance:Icon("\u{f337}")
	ui.kiting = g_hr:Switch("ivp_kiting", false, "\u{f70c}")
	ui.kiting:ToolTip("ivp_kiting_tip")

	ui.unit_control = g_unt:Switch("ivp_unit_control", true, "\u{f0c0}")
	ui.unit_control:ToolTip("ivp_unit_control_tip")
	ui.unit_types = g_unt:MultiSelect("ivp_unit_types", {
		{ "Forged Spirits", K.SPELLS.forge_spirit.icon, true },
		{ "Illusions", "panorama/images/items/manta_png.vtex_c", true },
	}, true)
	ui.unit_types:Icon("\u{f0c0}")
	ui.unit_attack = g_unt:Switch("ivp_unit_attack", true, "\u{f0e7}")
	ui.unit_utility = g_unt:Switch("ivp_unit_utility", true, "\u{f0d0}")
	ui.unit_utility:ToolTip("ivp_unit_utility_tip")
	local g_util = ui.unit_utility:Gear("ivp_gear_unit_util")
	ui.forge_wake_nightmare = g_util:Switch("ivp_forge_wake_nightmare", true, "\u{f186}")
	ui.forge_spread = g_util:Switch("ivp_forge_spread", true, "\u{f0b2}")
	ui.forge_spread:ToolTip("ivp_forge_spread_tip")

	ui.inv_item_badges = g_hud:Switch("ivp_inv_item_badges", true, "\u{f06e}")
	ui.inv_item_badges:ToolTip("ivp_inv_item_badges_tip")
	ui.hud_ability_ind = g_hud:Switch("ivp_hud_ability_ind", true, "\u{f0d0}")
	ui.hud_ability_ind:ToolTip("ivp_hud_ability_ind_tip")
	local g_hud_ind = ui.hud_ability_ind:Gear("ivp_gear_hud_ind")
	ui.hud_ind_scale = g_hud_ind:Slider("ivp_hud_ind_scale", 60, 160, 100, "%d%%")
	ui.hud_ind_scale:Icon("\u{f065}")
	ui.hud_ind_offset_y = g_hud_ind:Slider("ivp_hud_ind_offset_y", -160, 40, -72, "%d")
	ui.hud_ind_offset_y:Icon("\u{f338}")
	ui.hud_ind_alpha = g_hud_ind:Slider("ivp_hud_ind_alpha", 25, 100, 100, "%d%%")
	ui.hud_ind_alpha:Icon("\u{f042}")
	ui.hud_ind_show_queue = g_hud_ind:Switch("ivp_hud_ind_show_queue", true, "\u{f021}")
	ui.hud_ind_only_combo = g_hud_ind:Switch("ivp_hud_ind_only_combo", false, "\u{f0e7}")
	ui.inv_hotkey_toggle = g_hud:Switch("ivp_inv_hotkey_toggle", false, "\u{f11c}")
	ui.inv_hotkey_toggle:ToolTip("ivp_inv_hotkey_toggle_tip")
	ui.inv_ctrl_toggle = g_hud:Switch("ivp_inv_ctrl_toggle", false, "\u{f11c}")
	ui.inv_ctrl_toggle:ToolTip("ivp_inv_ctrl_toggle_tip")

	local g_farm = p_ind:Create("ivp_group_iw_farm", Enum.GroupSide.Right)
	ui.iw_farm_enable = g_farm:Switch("ivp_iw_farm_enable", true, "\u{f2dc}")
	ui.iw_farm_enable:ToolTip("ivp_iw_farm_enable_tip")
	local g_iwf = ui.iw_farm_enable:Gear("ivp_gear_iw_farm")
	ui.iw_farm_range = g_iwf:Slider("ivp_iw_farm_range", 600, 2600, 1400, "%d")
	ui.iw_farm_range:Icon("\u{f1ce}")
	ui.iw_farm_range:ToolTip("ivp_iw_farm_range_tip")
	ui.iw_farm_only_alive = g_iwf:Switch("ivp_iw_farm_only_alive", false, "\u{f06e}")
	ui.iw_farm_only_alive:ToolTip("ivp_iw_farm_only_alive_tip")
	ui.iw_farm_color = g_iwf:ColorPicker("ivp_iw_farm_color", Color(88, 214, 255, 220), "\u{f53f}")
	ui.iw_farm_alpha = g_iwf:Slider("ivp_iw_farm_alpha", 25, 100, 75, "%d%%")
	ui.iw_farm_alpha:Icon("\u{f042}")
	ui.iw_farm_key = g_farm:Bind("ivp_iw_farm_key", Enum.ButtonCode.KEY_NONE, "\u{f0e7}")
	ui.iw_farm_key:ToolTip("ivp_iw_farm_key_tip")
	ui.iw_farm_key:Properties(L("ivp_bind_farm_name"))
	local g_iwfa = ui.iw_farm_key:Gear("ivp_gear_iw_farm_auto")
	ui.iw_farm_key_mode = g_iwfa:Combo("ivp_iw_farm_key_mode", { "ivp_farm_key_hold", "ivp_farm_key_toggle" }, 0)
	ui.iw_farm_key_mode:Icon("\u{f205}")
	ui.iw_farm_key_mode:ToolTip("ivp_iw_farm_key_mode_tip")
	ui.iw_farm_auto_invoke = g_iwfa:Switch("ivp_iw_farm_auto_invoke", true, "\u{f021}")
	ui.iw_farm_auto_invoke:ToolTip("ivp_iw_farm_auto_invoke_tip")
	ui.iw_farm_auto_aggro = g_iwfa:Switch("ivp_iw_farm_auto_aggro", true, "\u{f05b}")
	ui.iw_farm_auto_aggro:ToolTip("ivp_iw_farm_auto_aggro_tip")
	ui.iw_farm_hammer = g_iwfa:Switch("ivp_iw_farm_hammer", false, K.ITEMS.meteor_hammer.icon)
	ui.iw_farm_hammer:ToolTip("ivp_iw_farm_hammer_tip")
	ui.iw_farm_hammer_order = g_iwfa:Combo("ivp_iw_farm_hammer_order", { "ivp_farm_ord_auto", "ivp_farm_ord_mh_first", "ivp_farm_ord_wall_first" }, 0)
	ui.iw_farm_hammer_order:Icon("\u{f0cb}")
	ui.iw_farm_hammer_order:ToolTip("ivp_iw_farm_hammer_order_tip")
	ui.iw_farm_finish_atk = g_iwfa:Switch("ivp_iw_farm_finish_atk", true, "\u{f0e7}")
	ui.iw_farm_finish_atk:ToolTip("ivp_iw_farm_finish_atk_tip")
end

local state = {
	store_loaded = false,
	active_slot = 0,
	upd = {
		st = "idle",
		latest = nil,
		err = nil,
		start_clock = os.clock(),
		busy_since = 0,
		next_tick = 0,
		last_tick = 0,
		first = true,
		reload_at = nil,
		pending_reload = false,
		force_reload = false,
		notified = nil,
		auto_shown = nil,
		path = nil,
		last_lang = nil,
		last_mode = nil,
		checked_latest = false,
		dup_warn = nil,
		dup_reload_at = nil,
		layout_cache = nil,
		card_open = false,
		card_mode = "whatsnew",
		card_opened_at = 0,
		card_rect = nil,
		btns = {},
		mouse_down = false,
		remote_notes = nil,
		post_checked = false,
		scroll = 0,
		max_scroll = 0,
		req_id = 0,
	},
	builder_slot = 1,
	builder_open = false,
	slots_customized = false,
	presets = {},
	presets_loaded = false,
	full_presets = {},
	full_presets_loaded = false,
	slots = {},
	cd_pos = nil,
	bar_pos = nil,
	builder_pos = nil,
	locked_target = nil,
	combo_last_target = nil,
	locked_cursor = nil,
	enemies = {},
	cached_bears = {},
	bears_at = 0,
	struct_cache = {},
	struct_cache_at = -1,
	atk_target_by_unit = {},
	my_summons = { forges = {}, illus = {}, at = 0 },
	orb_lv = { Q = 0, W = 0, E = 0 },
	d_name = nil,
	f_name = nil,
	invoke_q = nil,
	wave = nil,
	pending_cast = nil,
	pending_linken = nil,
	tornado_flight = nil,
	active_emp = nil,
	active_meteor = nil,
	active_ss = nil,
	active_blast = nil,
	active_hammer = nil,
	active_scepter_wall = nil,
	precast_req_until = 0,
	precast_target = nil,
	precast_manual_lock_until = 0,
	precast_auto_target = nil,
	precast_auto_at = 0,
	ss_turn_wait = nil,
	wall_turn = nil,
	scep_wall_q_wait = nil,
	wall_skip_until = 0,
	quick_wall = nil,
	last_order_at = 0,
	last_cast_at = 0,
	last_combo_cast_at = 0,
	last_attack_at = 0,
	last_atk_launch_at = 0,
	last_atk_target = nil,
	last_move_at = 0,
	last_move_pos = nil,
	last_turn_at = 0,
	last_blink_at = 0,
	last_self_item_at = 0,
	last_neutral_save_at = 0,
	forge_targets = {},
	forge_spread_at = {},
	forge_manual = {},
	atos_flight = nil,
	was_in_combo = false,
	combo_did_cast = false,
	combo_ghost_fired = false,
	last_orb_kind = nil,
	last_orb_kind_at = 0,
	last_orb_press_at = 0,
	orb_burst = nil,
	fog_escapes = {},
	tp_spots = {},
	tp_starts = {},
	enemy_hp_mem = {},
	manual_pause_until = 0,
	manual_cast_yield_until = 0,
	orb_manual_pause_until = 0,
	precast_pause_until = 0,
	ghost_cast_at = 0,
	moving_since = nil,
	last_unit_order_at = 0,
	last_util_at = 0,
	farm_spots = nil,
	farm_build_at = 0,
	farm_camp_count = 0,
	farm_creeps_cache = {},
	farm_run = nil,
	farm_toggle_on = false,
	ss_shots = {},
	ss_blocked = {},
	ss_last_cast_at = 0,
	ss_priority_until = 0,
	alac_roster_sig = nil,
	alac_roster_at = 0,
	alac_id_to_unit = {},
	ss_flt_sig = nil,
	ss_flt_at = 0,
	ss_flt_updating = false,
	ss_flt_loaded = false,
	ss_ally_id_to_ab = {},
	ss_ally_ab_to_id = {},
	ss_enemy_id_to_ab = {},
	ss_enemy_ab_to_id = {},
	ss_ally_off = {},
	ss_enemy_off = {},
	boss_dps = {},
	blink_migrated = false,
	tab_migrated_v2 = false,
	own_tornado_cast_at = 0,
	binds_hero_sig = nil,
	tornado_missed = nil,
	slot2_swap_cd = 0,
	lift_plan = nil,
	ss_notif_scan_at = 0,
	ss_notif_cd = {},
	ss_cam_last_at = -99,
	ss_cam_session = nil,
	ss_cam_pending_cast = nil,
	last_user_input_at = -99,
	ext_cast_yield_until = 0,
	ext_move_yield_until = 0,
	last_auto_tick = -1,
	last_game_time = nil,
	cast_guard = nil,
	switch_hold_dir = 0,
	switch_next_step_at = 0,
	switch_save_at = 0,
	switch_toast = nil,
	cast_guard_cd = {},
	anti_init_cd = {},
	auto_tornado_corridor = nil,
	is_invoker_active = false,
	fountain_cache = nil,
	farm_sig_at = -1,
	has_enemy_ld = false,
	last_sim_tick = nil,
	last_sim_now = nil,
	owned_neu_def_at = -1,
	owned_neu_def_list = nil,
	status_key = "ivp_st_idle",
	status_detail = "",
}

local R = {
	font_b = nil,
	font_n = nil,
	imgs = {},
	hitboxes = {},
	drag = nil,
	builder_queue = nil,
	builder_rect = nil,
	lmb_was_down = false,
	frame_id = 0,
	swallow = false,
	inv_rects = {},
	inv_rects_at = 0,
	inv_rects_w = 0,
	inv_panels = {},
	lower_hud_panel = nil,
	team_player_buf = nil,
	topbar_rects = {},
	topbar_rects_at = 0,
	topbar_rects_w = 0,
	tsz_cache = {},
	tsz_count = 0,
	bar_ab = {},
	ss_bar_cache = {},
	ss_bar_cache_at = -1,
	ss_assist_cache = {},
	ss_assist_cache_at = -1,
	ss_assist_ready = false,
	ss_assist_cd = 99,
	ss_ring_20 = nil,
	ss_ring_12 = nil,
	ab_to_spell = nil,
	me_hbo_ent = nil,
	me_hbo = 210,
	bar_cd_cache = {},
	bar_cd_cache_at = -1,
	inv_badge_cache = {},
	inv_badge_cache_at = -1,
}

local function refresh_disabled()
	local on = ui.enable:Get()
	ui.debug:Disabled(not on)
	ui.manual_pause:Disabled(not on)
	ui.timing_offset:Disabled(not on)
	ui.combo_speed:Disabled(not on)
	ui.smart_tornado:Disabled(not on)
	ui.tornado_escape_check:Disabled(not on)
	ui.smart_dyn_ss:Disabled(not on)
	ui.dyn_spells:Disabled(not on)
	ui.fog_combo_time:Disabled(not on)
	ui.fog_chase:Disabled(not on)
	ui.combo_key:Disabled(not on)
	ui.cursor_key:Disabled(not on)
	ui.cursor_follow:Disabled(not on)
	ui.precast_mode:Disabled(not on)
	ui.precast_key:Disabled(not on)
	ui.precast_key:Visible(true)
	ui.precast_d:Disabled(not on)
	ui.cast_crafted:Disabled(not on)
	ui.cast_crafted_disabled:Disabled(not on)
	ui.continue_dynamic:Disabled(not on)
	ui.aoe_cluster:Disabled(not on)
	ui.cast_guard:Disabled(not on)
	ui.cast_guard_aoe:Disabled(not on or not ui.cast_guard:Get())
	ui.cast_guard_manual:Disabled(not on or not ui.cast_guard:Get())
	ui.shield_smart:Disabled(not on)
	ui.umbrella_synergy:Disabled(not on)
	ui.items_enable:Disabled(not on)
	ui.items:Disabled(not on or not ui.items_enable:Get())
	ui.self_items:Disabled(not on or not ui.items_enable:Get())
	ui.linkens:Disabled(not on or not ui.items_enable:Get())
	ui.neutrals_enable:Disabled(not on)
	local neu_on = on and ui.neutrals_enable:Get()
	ui.neutral_save_hp:Disabled(not neu_on)
	ui.fallen_sky_control_only:Disabled(not neu_on)
	ui.neutral_off:Disabled(not neu_on)
	ui.neutral_def:Disabled(not neu_on)
	ui.mhammer_control_only:Disabled(not on or not ui.items_enable:Get())
	ui.root_in_hex:Disabled(not on or not ui.items_enable:Get())
	ui.items_before_tornado:Disabled(not on or not ui.items_enable:Get())
	ui.blink_mode:Disabled(not on or not ui.items_enable:Get())
	ui.blink_safe_dist:Disabled(not on or not ui.items_enable:Get() or ui.blink_mode:Get() == 0)
	local orbs_on = on and ui.auto_orbs:Get()
	ui.auto_orbs:Disabled(not on)
	ui.default_orb:Disabled(not orbs_on)
	ui.default_orb_delay:Disabled(not orbs_on)
	ui.orb_user_delay:Disabled(not orbs_on)
	ui.quas_hp:Disabled(not orbs_on)
	ui.wex_walk:Disabled(not orbs_on)
	ui.exort_attack:Disabled(not orbs_on)
	ui.orb_mode:Disabled(not orbs_on)
	ui.orb_allowed:Disabled(not orbs_on)
	ui.cd_panel:Disabled(not on)
	ui.cd_scale:Disabled(not on or not ui.cd_panel:Get())
	ui.cd_style:Disabled(not on or not ui.cd_panel:Get())
	ui.icon_style:Disabled(not on)
	ui.cd_click_invoke:Disabled(not on or not ui.cd_panel:Get())
	ui.cd_orient:Disabled(not on or not ui.cd_panel:Get())
	ui.cd_format:Disabled(not on or not ui.cd_panel:Get())
	ui.cd_filter:Disabled(not on or not ui.cd_panel:Get())
	ui.cd_show_cd:Disabled(not on or not ui.cd_panel:Get())
	ui.hide_under_menu:Disabled(not on)
	ui.panels_ctrl_drag:Disabled(not on)
	ui.builder_key:Disabled(not on)
	ui.builder_scale:Disabled(not on)
	ui.slot_count:Disabled(not on)
	ui.cfg_preset:Disabled(not on)
	ui.cfg_load:Disabled(not on)
	ui.cfg_name:Disabled(not on)
	ui.cfg_save:Disabled(not on)
	ui.cfg_rename:Disabled(not on)
	ui.cfg_delete:Disabled(not on)
	ui.cfg_code:Disabled(not on)
	ui.cfg_export:Disabled(not on)
	ui.cfg_import:Disabled(not on)
	ui.fcfg_preset:Disabled(not on)
	ui.fcfg_load:Disabled(not on)
	ui.fcfg_name:Disabled(not on)
	ui.fcfg_save:Disabled(not on)
	ui.fcfg_rename:Disabled(not on)
	ui.fcfg_delete:Disabled(not on)
	ui.fcfg_include_slots:Disabled(not on)
	ui.fcfg_code:Disabled(not on)
	ui.fcfg_export:Disabled(not on)
	ui.fcfg_import:Disabled(not on)
	ui.combo_bar:Disabled(not on)
	ui.combo_bar_scale:Disabled(not on or not ui.combo_bar:Get())
	ui.combo_bar_status:Disabled(not on or not ui.combo_bar:Get())
	ui.combo_bar_preview:Disabled(not on or not ui.combo_bar:Get())

	local ss_on = on and ui.ss_enable:Get()
	ui.ss_enable:Disabled(not on)
	ui.ss_min_mana:Disabled(not ss_on)
	ui.ss_with_scepter:Disabled(not ss_on)
	ui.ss_self_invoke:Disabled(not ss_on)
	ui.ss_anti_overkill:Disabled(not ss_on)
	ui.ss_landing:Disabled(not ss_on)
	ui.ss_land_tp:Disabled(not ss_on or not ui.ss_landing:Get())
	ui.ss_tp_start:Disabled(not ss_on or not ui.ss_landing:Get() or not ui.ss_land_tp:Get())
	ui.ss_land_cyclone:Disabled(not ss_on or not ui.ss_landing:Get())
	ui.ss_land_lethal:Disabled(not ss_on or not ui.ss_landing:Get() or (not ui.ss_land_cyclone:Get() and not ui.ss_land_tp:Get()))
	ui.ss_controlled:Disabled(not ss_on)
	ui.ss_ctrl_mode:Disabled(not ss_on or not ui.ss_controlled:Get())
	ui.ss_hard_always:Disabled(not ss_on or not ui.ss_controlled:Get())
	ui.ss_channel:Disabled(not ss_on or not ui.ss_controlled:Get())
	ui.ss_moving:Disabled(not ss_on)
	ui.ss_walk_time:Disabled(not ss_on or not ui.ss_moving:Get())
	ui.ss_idle_time:Disabled(not ss_on or not ui.ss_moving:Get())
	ui.ss_dodge_pause:Disabled(not ss_on or not ui.ss_moving:Get())
	ui.ss_steady_check:Disabled(not ss_on or not ui.ss_moving:Get())
	ui.ss_safety_rad:Disabled(not ss_on)
	ui.ss_time_offset:Disabled(not ss_on)
	ui.ss_in_invis:Disabled(not ss_on)
	ui.ss_cam_move:Disabled(not ss_on)
	ui.ss_cam_only:Disabled(not ss_on)
	ui.ss_cam_return:Disabled(not ss_on or not ui.ss_cam_move:Get())
	ui.ss_cam_return_delay:Disabled(not ss_on or not ui.ss_cam_move:Get() or not ui.ss_cam_return:Get())
	ui.ss_cam_cd:Disabled(not ss_on or not ui.ss_cam_move:Get())
	ui.ss_visual:Disabled(not on)
	local ssv_on = on and ui.ss_visual:Get()
	ui.ss_lethal_hp:Disabled(not ssv_on)
	ui.ss_hp_only_lethal:Disabled(not ssv_on or not ui.ss_lethal_hp:Get())
	ui.ss_hp_scale:Disabled(not ssv_on or not ui.ss_lethal_hp:Get())
	ui.ss_hp_off_y:Disabled(not ssv_on or not ui.ss_lethal_hp:Get())
	ui.ss_predict_ring:Disabled(not ssv_on)
	ui.ss_predict_style:Disabled(not ssv_on or not ui.ss_predict_ring:Get())
	ui.ss_predict_only_lethal:Disabled(not ssv_on or not ui.ss_predict_ring:Get())
	ui.ss_predict_color:Disabled(not ssv_on or not ui.ss_predict_ring:Get())
	ui.ss_notif_enable:Disabled(not ssv_on)
	ui.ss_notif_side:Disabled(not ssv_on or not ui.ss_notif_enable:Get())
	ui.ss_notif_chat:Disabled(not ssv_on or not ui.ss_notif_enable:Get())
	ui.ss_notif_dur:Disabled(not ssv_on or not ui.ss_notif_enable:Get())
	ui.ss_notif_until_min:Disabled(not ssv_on or not ui.ss_notif_enable:Get())
	ui.ss_quick_bar:Disabled(not on)
	ui.ss_quick_ctrl_rmb:Disabled(not on or not ui.ss_quick_bar:Get())
	ui.ss_quick_y_off:Disabled(not on or not ui.ss_quick_bar:Get())
	ui.ss_quick_scale:Disabled(not on or not ui.ss_quick_bar:Get())
	ui.ss_roshan:Disabled(not on)
	ui.ss_tormentor:Disabled(not on)

	local cata_on = on and ui.cata_enable:Get()
	ui.cata_enable:Disabled(not on)
	ui.cata_min_mana:Disabled(not cata_on)
	ui.cata_mode:Disabled(not cata_on)
	ui.cata_min_heroes:Disabled(not cata_on)
	ui.cata_self_invoke:Disabled(not cata_on)
	ui.cata_tornado:Disabled(not cata_on)
	ui.cata_refresher:Disabled(not cata_on)
	ui.cata_time_offset:Disabled(not cata_on)
	local ss_flt_on = ss_on or cata_on
	ui.ss_ally_skills:Disabled(not ss_flt_on)
	ui.ss_enemy_skills:Disabled(not ss_on or not ui.ss_controlled:Get() or not ui.ss_channel:Get())
	ui.cata_use_skill_filter:Disabled(not cata_on)

	ui.auto_interrupt:Disabled(not on)
	ui.interrupt_spells:Disabled(not on or not ui.auto_interrupt:Get())
	ui.interrupt_tp:Disabled(not on or not ui.auto_interrupt:Get())
	ui.interrupt_channels:Disabled(not on or not ui.auto_interrupt:Get())
	ui.interrupt_invoke:Disabled(not on or not ui.auto_interrupt:Get())

	ui.auto_ghost_hp:Disabled(not on)
	ui.ghost_hp_pct:Disabled(not on or not ui.auto_ghost_hp:Get())
	ui.ghost_wex_after:Disabled(not on or not ui.auto_ghost_hp:Get())
	ui.combo_end_ghost:Disabled(not on)
	local ceg_on = on and ui.combo_end_ghost:Get() > 0
	ui.combo_end_ghost_hp:Disabled(not ceg_on or ui.combo_end_ghost:Get() ~= 2)
	ui.combo_end_ghost_wex:Disabled(not ceg_on)

	ui.def_tornado:Disabled(not on)
	ui.def_tornado_hp:Disabled(not on or not ui.def_tornado:Get())
	ui.def_tornado_range:Disabled(not on or not ui.def_tornado:Get())
	ui.anti_init:Disabled(not on)
	local ai_on = on and ui.anti_init:Get()
	ui.anti_init_spells:Disabled(not ai_on)
	ui.anti_init_radius:Disabled(not ai_on)
	ui.anti_init_allies:Disabled(not ai_on)
	ui.anti_init_charge:Disabled(not ai_on)
	ui.anti_init_invoke:Disabled(not ai_on)

	ui.auto_dispel:Disabled(not on)
	ui.dispel_invoke:Disabled(not on or not ui.auto_dispel:Get())
	ui.dispel_range:Disabled(not on or not ui.auto_dispel:Get())

	local alac_on = on and ui.auto_alacrity:Get()
	local alac_ally_on = alac_on and ui.alacrity_ally:Get()
	ui.auto_alacrity:Disabled(not on)
	ui.alacrity_ally:Disabled(not alac_on)
	ui.alacrity_priority:Disabled(not alac_ally_on)
	ui.alacrity_targets:Disabled(not alac_ally_on)
	ui.alacrity_in_combo:Disabled(not alac_ally_on)
	ui.alacrity_invoke:Disabled(not alac_on)
	ui.alacrity_mana:Disabled(not alac_on)
	ui.alacrity_min_start:Disabled(not alac_on)
	ui.alacrity_min_end:Disabled(not alac_on)

	local sw_on = on and ui.switch_enable:Get()
	ui.switch_enable:Disabled(not on)
	ui.switch_wrap:Disabled(not sw_on)
	ui.switch_skip_empty:Disabled(not sw_on)
	ui.switch_include_dyn:Disabled(not sw_on)
	ui.switch_wheel:Disabled(not sw_on)
	ui.switch_hold_delay:Disabled(not sw_on)
	ui.switch_hold_speed:Disabled(not sw_on)
	ui.switch_toast:Disabled(not sw_on)
	ui.switch_next:Disabled(not sw_on)
	ui.switch_prev:Disabled(not sw_on)

	ui.slot_bind_d:Disabled(not on)
	for i = 1, K.MAX_SLOTS do
		ui.slot_binds[i]:Disabled(not on)
	end
	ui.bind_self_ghost:Disabled(not on)
	ui.ghost_purge_save:Disabled(not on)
	ui.bind_self_alacrity:Disabled(not on)
	ui.spell_bind_quick:Disabled(not on)
	for _, id in ipairs(K.BIND_SPELLS) do
		ui.spell_binds[id]:Disabled(not on)
	end
	ui.target_style:Disabled(not on)
	ui.target_radius:Disabled(not on)
	ui.target_indicator:Disabled(not on)
	ui.target_tracer:Disabled(not on)
	local tgt_ind_on = on and ui.target_indicator:Get()
	local tgt_vis_on = on and (ui.target_indicator:Get() or ui.target_tracer:Get())
	ui.target_ind_size:Disabled(not tgt_ind_on)
	ui.target_ind_alpha:Disabled(not tgt_vis_on)
	ui.target_ind_color:Disabled(not tgt_vis_on)
	ui.target_works_on:Disabled(not on)
	ui.target_unsafe:Disabled(not on)
	ui.no_target_mode:Disabled(not on)
	ui.hitrun:Disabled(not on)
	ui.attack_in_combo:Disabled(not on)
	ui.move_style:Disabled(not on)
	ui.keep_distance:Disabled(not on or not ui.hitrun:Get())
	ui.kiting:Disabled(not on or not ui.hitrun:Get())
	ui.unit_control:Disabled(not on)
	ui.unit_types:Disabled(not on or not ui.unit_control:Get())
	ui.unit_attack:Disabled(not on or not ui.unit_control:Get())
	ui.unit_utility:Disabled(not on or not ui.unit_control:Get())
	ui.forge_wake_nightmare:Disabled(not on or not ui.unit_control:Get() or not ui.unit_utility:Get())
	ui.forge_spread:Disabled(not on or not ui.unit_control:Get() or not ui.unit_utility:Get())
	ui.inv_item_badges:Disabled(not on)
	ui.hud_ability_ind:Disabled(not on)
	local hud_ind_on = on and ui.hud_ability_ind:Get()
	ui.hud_ind_scale:Disabled(not hud_ind_on)
	ui.hud_ind_offset_y:Disabled(not hud_ind_on)
	ui.hud_ind_alpha:Disabled(not hud_ind_on)
	ui.hud_ind_show_queue:Disabled(not hud_ind_on)
	ui.hud_ind_only_combo:Disabled(not hud_ind_on)
	ui.inv_hotkey_toggle:Disabled(not on or not ui.inv_item_badges:Get())
	ui.inv_ctrl_toggle:Disabled(not on or not ui.inv_item_badges:Get())

	local farm_on = on and ui.iw_farm_enable:Get()
	ui.iw_farm_enable:Disabled(not on)
	ui.iw_farm_range:Disabled(not farm_on)
	ui.iw_farm_only_alive:Disabled(not farm_on)
	ui.iw_farm_color:Disabled(not farm_on)
	ui.iw_farm_alpha:Disabled(not farm_on)
	ui.iw_farm_key:Disabled(not on)
	ui.iw_farm_key_mode:Disabled(not on)
	ui.iw_farm_auto_invoke:Disabled(not on)
	ui.iw_farm_auto_aggro:Disabled(not on)
	ui.iw_farm_hammer:Disabled(not on)
	ui.iw_farm_hammer_order:Disabled(not on or not ui.iw_farm_hammer:Get())
	ui.iw_farm_finish_atk:Disabled(not on)
	state.binds_hero_sig = nil
end

ui.enable:SetCallback(refresh_disabled)
ui.precast_mode:SetCallback(refresh_disabled)
ui.items_enable:SetCallback(refresh_disabled)
ui.neutrals_enable:SetCallback(refresh_disabled)
ui.combo_end_ghost:SetCallback(refresh_disabled)
ui.unit_utility:SetCallback(refresh_disabled)
ui.blink_mode:SetCallback(refresh_disabled)
ui.auto_orbs:SetCallback(refresh_disabled)
ui.cd_panel:SetCallback(refresh_disabled)
ui.combo_bar:SetCallback(refresh_disabled)
ui.ss_enable:SetCallback(refresh_disabled)
ui.ss_landing:SetCallback(refresh_disabled)
ui.ss_land_cyclone:SetCallback(refresh_disabled)
ui.ss_land_tp:SetCallback(refresh_disabled)
ui.ss_controlled:SetCallback(refresh_disabled)
ui.ss_channel:SetCallback(refresh_disabled)
ui.ss_moving:SetCallback(refresh_disabled)
ui.ss_cam_move:SetCallback(refresh_disabled)
ui.ss_cam_return:SetCallback(refresh_disabled)
ui.ss_visual:SetCallback(refresh_disabled)
ui.ss_lethal_hp:SetCallback(refresh_disabled)
ui.ss_predict_ring:SetCallback(refresh_disabled)
ui.ss_notif_enable:SetCallback(refresh_disabled)
ui.cata_enable:SetCallback(refresh_disabled)
ui.auto_interrupt:SetCallback(refresh_disabled)
ui.auto_ghost_hp:SetCallback(refresh_disabled)
ui.cast_guard:SetCallback(refresh_disabled)
ui.def_tornado:SetCallback(refresh_disabled)
ui.anti_init:SetCallback(refresh_disabled)
ui.auto_dispel:SetCallback(refresh_disabled)
ui.auto_alacrity:SetCallback(refresh_disabled)
ui.alacrity_ally:SetCallback(refresh_disabled)
ui.hitrun:SetCallback(refresh_disabled)
ui.unit_control:SetCallback(refresh_disabled)
ui.inv_item_badges:SetCallback(refresh_disabled)
ui.iw_farm_enable:SetCallback(refresh_disabled)
ui.iw_farm_hammer:SetCallback(refresh_disabled)
ui.switch_enable:SetCallback(refresh_disabled)
ui.target_indicator:SetCallback(refresh_disabled)
ui.target_tracer:SetCallback(refresh_disabled)
ui.hud_ability_ind:SetCallback(refresh_disabled)
ui.ss_quick_bar:SetCallback(refresh_disabled)
refresh_disabled()

K.CFG_SPEC = {}
K.CFG_BY_KEY = {}

do
	local dyn_items = {}
	for _, entry in ipairs(K.DYN_SPELLS) do
		dyn_items[#dyn_items + 1] = entry.label
	end
	local off_items = {}
	for _, id in ipairs(K.OFF_ORDER) do
		off_items[#off_items + 1] = K.ITEMS[id].menu
	end
	local def_items = {}
	local self_def = 0
	for idx, id in ipairs(K.DEF_ORDER) do
		def_items[#def_items + 1] = K.ITEMS[id].menu
		if id == "bkb" then
			self_def = self_def | (1 << (idx - 1))
		end
	end
	local link_items = { "Cold Snap" }
	local link_def = 1
	for idx, id in ipairs(K.LINK_ORDER) do
		link_items[#link_items + 1] = K.ITEMS[id].menu
		if id == "force_staff" or id == "caduceus" or id == "atos" or id == "nullifier" or id == "orchid" then
			link_def = link_def | (1 << idx)
		end
	end
	local noff_items = {}
	for _, id in ipairs(K.NEUTRAL_OFF_ORDER) do
		noff_items[#noff_items + 1] = K.ITEMS[id].menu
	end
	local ndef_items = {}
	local ndef_def = 0
	for idx, id in ipairs(K.NEUTRAL_DEF_ORDER) do
		ndef_items[#ndef_items + 1] = K.ITEMS[id].menu
		if id ~= "flicker" then
			ndef_def = ndef_def | (1 << (idx - 1))
		end
	end
	local pre_torn_items = { "Hex", "Orchid", "Bloodthorn", "Rod of Atos", "Gleipnir", "Nullifier", "Ethereal Blade" }

	local specs = {
		{ k = "en", w = "enable", t = "b", def = true },
		{ k = "dbg", w = "debug", t = "b", def = false },
		{ k = "mp", w = "manual_pause", t = "f", min = 0.0, max = 10.0, def = 1.5, prec = 1 },
		{ k = "to", w = "timing_offset", t = "i", min = -150, max = 150, def = 0 },
		{ k = "cs", w = "combo_speed", t = "i", min = 0, max = 2, def = 0 },
		{ k = "st", w = "smart_tornado", t = "b", def = true },
		{ k = "te", w = "tornado_escape_check", t = "b", def = true },
		{ k = "sd", w = "smart_dyn_ss", t = "b", def = true },
		{ k = "ds", w = "dyn_spells", t = "m", items = dyn_items, def = (1 << #dyn_items) - 1 },
		{ k = "fc", w = "fog_combo_time", t = "f", min = 0.0, max = 2.5, def = 1.5, prec = 1 },
		{ k = "fh", w = "fog_chase", t = "b", def = false },
		{ k = "cf", w = "cursor_follow", t = "b", def = false },
		{ k = "pm", w = "precast_mode", t = "i", min = 0, max = 3, def = 1 },
		{ k = "pd", w = "precast_d", t = "b", def = true },
		{ k = "cc", w = "cast_crafted", t = "b", def = true },
		{ k = "cd", w = "cast_crafted_disabled", t = "b", def = false },
		{ k = "cy", w = "continue_dynamic", t = "b", def = true },
		{ k = "ac", w = "aoe_cluster", t = "b", def = true },
		{ k = "cg", w = "cast_guard", t = "b", def = true },
		{ k = "ca", w = "cast_guard_aoe", t = "b", def = true },
		{ k = "cm", w = "cast_guard_manual", t = "b", def = false },
		{ k = "ss", w = "shield_smart", t = "b", def = true },
		{ k = "us", w = "umbrella_synergy", t = "b", def = true },
		{ k = "ie", w = "items_enable", t = "b", def = true },
		{ k = "be", w = "bkb_enemies", t = "i", min = 1, max = 5, def = 2 },
		{ k = "bh", w = "bkb_hp", t = "i", min = 10, max = 90, def = 45 },
		{ k = "hn", w = "hex_no_overlap", t = "b", def = true },
		{ k = "rih", w = "root_in_hex", t = "b", def = false },
		{ k = "ibt", w = "items_before_tornado", t = "m", items = pre_torn_items, def = 0 },
		{ k = "mc", w = "mhammer_control_only", t = "b", def = true },
		{ k = "rc", w = "refresher_min_cd", t = "i", min = 1, max = 4, def = 2 },
		{ k = "bm", w = "blink_mode", t = "i", min = 0, max = 2, def = 0 },
		{ k = "bd", w = "blink_safe_dist", t = "i", min = 0, max = 350, def = 115 },
		{ k = "it", w = "items", t = "m", items = off_items, def = (1 << #off_items) - 1 },
		{ k = "si", w = "self_items", t = "m", items = def_items, def = self_def },
		{ k = "lk", w = "linkens", t = "m", items = link_items, def = link_def },
		{ k = "ne", w = "neutrals_enable", t = "b", def = true },
		{ k = "nh", w = "neutral_save_hp", t = "i", min = 10, max = 85, def = 45 },
		{ k = "fs", w = "fallen_sky_control_only", t = "b", def = true },
		{ k = "no", w = "neutral_off", t = "m", items = noff_items, def = (1 << #noff_items) - 1 },
		{ k = "nd", w = "neutral_def", t = "m", items = ndef_items, def = ndef_def },
		{ k = "ao", w = "auto_orbs", t = "b", def = true },
		{ k = "do", w = "default_orb", t = "i", min = 0, max = 3, def = 0 },
		{ k = "od", w = "default_orb_delay", t = "f", min = 0.0, max = 10.0, def = 0.3, prec = 1 },
		{ k = "oud", w = "orb_user_delay", t = "f", min = 0.0, max = 10.0, def = 1.5, prec = 1 },
		{ k = "qh", w = "quas_hp", t = "i", min = 10, max = 95, def = 70 },
		{ k = "ww", w = "wex_walk", t = "f", min = 0.0, max = 2.0, def = 0.35, prec = 2 },
		{ k = "ea", w = "exort_attack", t = "b", def = true },
		{ k = "om", w = "orb_mode", t = "i", min = 0, max = 2, def = 1 },
		{ k = "oa", w = "orb_allowed", t = "m", items = { "Quas", "Wex", "Exort" }, def = 7 },
		{ k = "cp", w = "cd_panel", t = "b", def = true },
		{ k = "cl", w = "cd_scale", t = "i", min = 70, max = 150, def = 100 },
		{ k = "ct", w = "cd_style", t = "i", min = 0, max = 2, def = 2 },
		{ k = "ics", w = "icon_style", t = "i", min = 0, max = 1, def = 0 },
		{ k = "ci", w = "cd_click_invoke", t = "b", def = true },
		{ k = "co", w = "cd_orient", t = "i", min = 0, max = 2, def = 0 },
		{ k = "cr", w = "cd_format", t = "i", min = 0, max = 1, def = 0 },
		{ k = "cf2", w = "cd_filter", t = "i", min = 0, max = 1, def = 0 },
		{ k = "cw", w = "cd_show_cd", t = "b", def = true },
		{ k = "hm", w = "hide_under_menu", t = "b", def = false },
		{ k = "pd2", w = "panels_ctrl_drag", t = "b", def = false },
		{ k = "bs", w = "builder_scale", t = "i", min = 75, max = 140, def = 100 },
		{ k = "sc", w = "slot_count", t = "i", min = 1, max = K.MAX_SLOTS, def = K.MAX_SLOTS },
		{ k = "cb", w = "combo_bar", t = "b", def = true },
		{ k = "cbs", w = "combo_bar_scale", t = "i", min = 75, max = 140, def = 100 },
		{ k = "cbt", w = "combo_bar_status", t = "b", def = true },
		{ k = "cbp", w = "combo_bar_preview", t = "b", def = true },
		{ k = "se", w = "ss_enable", t = "b", def = true },
		{ k = "sm", w = "ss_min_mana", t = "i", min = 0, max = 80, def = 25 },
		{ k = "sw", w = "ss_with_scepter", t = "b", def = true },
		{ k = "si2", w = "ss_self_invoke", t = "b", def = true },
		{ k = "sao", w = "ss_anti_overkill", t = "b", def = true },
		{ k = "sl", w = "ss_landing", t = "b", def = true },
		{ k = "slt", w = "ss_land_tp", t = "b", def = true },
		{ k = "sts", w = "ss_tp_start", t = "b", def = true },
		{ k = "slc", w = "ss_land_cyclone", t = "b", def = true },
		{ k = "sll", w = "ss_land_lethal", t = "b", def = true },
		{ k = "sct", w = "ss_controlled", t = "b", def = true },
		{ k = "scm", w = "ss_ctrl_mode", t = "i", min = 0, max = 2, def = 1 },
		{ k = "sha", w = "ss_hard_always", t = "b", def = true },
		{ k = "sch", w = "ss_channel", t = "b", def = true },
		{ k = "smv", w = "ss_moving", t = "b", def = true },
		{ k = "swt", w = "ss_walk_time", t = "f", min = 0.8, max = 3.5, def = 1.8, prec = 1 },
		{ k = "sit", w = "ss_idle_time", t = "f", min = 0.5, max = 3.0, def = 1.2, prec = 1 },
		{ k = "sdp", w = "ss_dodge_pause", t = "b", def = true },
		{ k = "ssc", w = "ss_steady_check", t = "b", def = true },
		{ k = "ssr", w = "ss_safety_rad", t = "i", min = 0, max = 1500, def = 550 },
		{ k = "sto", w = "ss_time_offset", t = "f", min = -0.35, max = 0.15, def = 0.0, prec = 2 },
		{ k = "siv", w = "ss_in_invis", t = "b", def = false },
		{ k = "scv", w = "ss_cam_move", t = "b", def = false },
		{ k = "sco", w = "ss_cam_only", t = "b", def = false },
		{ k = "scr", w = "ss_cam_return", t = "b", def = true },
		{ k = "scd", w = "ss_cam_return_delay", t = "f", min = 1.0, max = 5.0, def = 2.5, prec = 1 },
		{ k = "scc", w = "ss_cam_cd", t = "f", min = 0.5, max = 10.0, def = 3.0, prec = 1 },
		{ k = "svs", w = "ss_visual", t = "b", def = true },
		{ k = "slh", w = "ss_lethal_hp", t = "b", def = false },
		{ k = "sho", w = "ss_hp_only_lethal", t = "b", def = false },
		{ k = "shs", w = "ss_hp_scale", t = "i", min = 70, max = 160, def = 100 },
		{ k = "shy", w = "ss_hp_off_y", t = "i", min = -120, max = 40, def = -38 },
		{ k = "spr", w = "ss_predict_ring", t = "b", def = false },
		{ k = "sps", w = "ss_predict_style", t = "i", min = 0, max = 2, def = 1 },
		{ k = "spl", w = "ss_predict_only_lethal", t = "b", def = true },
		{ k = "spc", w = "ss_predict_color", t = "c", def = { 255, 112, 68, 215 } },
		{ k = "sne", w = "ss_notif_enable", t = "b", def = false },
		{ k = "sns", w = "ss_notif_side", t = "b", def = true },
		{ k = "snc", w = "ss_notif_chat", t = "b", def = false },
		{ k = "snd", w = "ss_notif_dur", t = "f", min = 3.0, max = 10.0, def = 4.5, prec = 1 },
		{ k = "snu", w = "ss_notif_until_min", t = "i", min = 0, max = 60, def = 0 },
		{ k = "sqb", w = "ss_quick_bar", t = "b", def = true },
		{ k = "sqr", w = "ss_quick_ctrl_rmb", t = "b", def = true },
		{ k = "sqy", w = "ss_quick_y_off", t = "i", min = -10, max = 80, def = 22 },
		{ k = "sqs", w = "ss_quick_scale", t = "i", min = 70, max = 150, def = 100 },
		{ k = "srs", w = "ss_roshan", t = "b", def = false },
		{ k = "stm", w = "ss_tormentor", t = "b", def = false },
		{ k = "ain", w = "auto_interrupt", t = "b", def = true },
		{ k = "ais", w = "interrupt_spells", t = "m", items = { "Cold Snap", "Tornado" }, def = 3 },
		{ k = "ait", w = "interrupt_tp", t = "b", def = true },
		{ k = "aic", w = "interrupt_channels", t = "b", def = true },
		{ k = "aiv", w = "interrupt_invoke", t = "b", def = true },
		{ k = "ce", w = "cata_enable", t = "b", def = true },
		{ k = "cmm", w = "cata_min_mana", t = "i", min = 0, max = 80, def = 25 },
		{ k = "cmd", w = "cata_mode", t = "i", min = 0, max = 2, def = 0 },
		{ k = "cmh", w = "cata_min_heroes", t = "i", min = 1, max = 5, def = 2 },
		{ k = "csi", w = "cata_self_invoke", t = "b", def = true },
		{ k = "ctn", w = "cata_tornado", t = "b", def = true },
		{ k = "crf", w = "cata_refresher", t = "b", def = false },
		{ k = "cto", w = "cata_time_offset", t = "f", min = -0.35, max = 0.15, def = 0.0, prec = 2 },
		{ k = "csf", w = "cata_use_skill_filter", t = "b", def = true },
		{ k = "agh", w = "auto_ghost_hp", t = "b", def = false },
		{ k = "ghp", w = "ghost_hp_pct", t = "i", min = 5, max = 50, def = 20 },
		{ k = "gwa", w = "ghost_wex_after", t = "b", def = true },
		{ k = "ceg", w = "combo_end_ghost", t = "i", min = 0, max = 3, def = 0 },
		{ k = "ceh", w = "combo_end_ghost_hp", t = "i", min = 10, max = 80, def = 40 },
		{ k = "cew", w = "combo_end_ghost_wex", t = "b", def = true },
		{ k = "dt", w = "def_tornado", t = "b", def = false },
		{ k = "dth", w = "def_tornado_hp", t = "i", min = 10, max = 60, def = 30 },
		{ k = "dtr", w = "def_tornado_range", t = "i", min = 250, max = 900, def = 500 },
		{ k = "ani", w = "anti_init", t = "b", def = false },
		{ k = "ans", w = "anti_init_spells", t = "m", items = { "Hex", "Cold Snap", "Tornado", "Deafening Blast", "Eul's Scepter", "Ghost Walk" }, def = 15 },
		{ k = "anr", w = "anti_init_radius", t = "i", min = 300, max = 900, def = 550 },
		{ k = "ana", w = "anti_init_allies", t = "b", def = false },
		{ k = "anc", w = "anti_init_charge", t = "b", def = true },
		{ k = "anv", w = "anti_init_invoke", t = "b", def = true },
		{ k = "adp", w = "auto_dispel", t = "b", def = false },
		{ k = "dpi", w = "dispel_invoke", t = "b", def = false },
		{ k = "dpr", w = "dispel_range", t = "i", min = 600, max = 1800, def = 1200 },
		{ k = "aal", w = "auto_alacrity", t = "b", def = false },
		{ k = "ala", w = "alacrity_ally", t = "b", def = true },
		{ k = "alp", w = "alacrity_priority", t = "i", min = 0, max = 1, def = 0 },
		{ k = "alc", w = "alacrity_in_combo", t = "b", def = false },
		{ k = "ali", w = "alacrity_invoke", t = "b", def = false },
		{ k = "alm", w = "alacrity_mana", t = "i", min = 10, max = 80, def = 35 },
		{ k = "als", w = "alacrity_min_start", t = "i", min = 0, max = 60, def = 0 },
		{ k = "ale", w = "alacrity_min_end", t = "i", min = 0, max = 90, def = 0 },
		{ k = "swe", w = "switch_enable", t = "b", def = false },
		{ k = "sww", w = "switch_wrap", t = "b", def = true },
		{ k = "swk", w = "switch_skip_empty", t = "b", def = true },
		{ k = "swd", w = "switch_include_dyn", t = "b", def = true },
		{ k = "swh", w = "switch_wheel", t = "i", min = 0, max = 3, def = 0 },
		{ k = "swl", w = "switch_hold_delay", t = "i", min = 100, max = 700, def = 250 },
		{ k = "swp", w = "switch_hold_speed", t = "i", min = 60, max = 450, def = 160 },
		{ k = "swt2", w = "switch_toast", t = "b", def = true },
		{ k = "sgw", w = "self_ghost_wex", t = "b", def = true },
		{ k = "gps", w = "ghost_purge_save", t = "b", def = true },
		{ k = "sbq", w = "spell_bind_quick", t = "b", def = false },
		{ k = "sba", w = "sb_wall_angled", t = "b", def = true },
		{ k = "ts", w = "target_style", t = "i", min = 0, max = 1, def = 0 },
		{ k = "tr", w = "target_radius", t = "i", min = 500, max = 2200, def = 1200 },
		{ k = "ti", w = "target_indicator", t = "b", def = true },
		{ k = "tis", w = "target_ind_size", t = "i", min = 12, max = 44, def = 22 },
		{ k = "tia", w = "target_ind_alpha", t = "i", min = 25, max = 100, def = 100 },
		{ k = "tic", w = "target_ind_color", t = "c", def = { 232, 98, 90, 210 } },
		{ k = "ttr", w = "target_tracer", t = "b", def = true },
		{ k = "two", w = "target_works_on", t = "m", items = { "Illusions", "Clones", "Spirit Bear" }, def = 6 },
		{ k = "tus", w = "target_unsafe", t = "b", def = false },
		{ k = "hr", w = "hitrun", t = "b", def = true },
		{ k = "aic2", w = "attack_in_combo", t = "b", def = true },
		{ k = "ms", w = "move_style", t = "i", min = 0, max = 2, def = 0 },
		{ k = "ntm", w = "no_target_mode", t = "i", min = 0, max = 1, def = 0 },
		{ k = "kd", w = "keep_distance", t = "i", min = 0, max = 100, def = 65 },
		{ k = "kt", w = "kiting", t = "b", def = false },
		{ k = "uc", w = "unit_control", t = "b", def = true },
		{ k = "ut", w = "unit_types", t = "m", items = { "Forged Spirits", "Illusions" }, def = 3 },
		{ k = "ua", w = "unit_attack", t = "b", def = true },
		{ k = "uu", w = "unit_utility", t = "b", def = true },
		{ k = "fwn", w = "forge_wake_nightmare", t = "b", def = true },
		{ k = "fsp", w = "forge_spread", t = "b", def = true },
		{ k = "iib", w = "inv_item_badges", t = "b", def = true },
		{ k = "hai", w = "hud_ability_ind", t = "b", def = true },
		{ k = "his", w = "hud_ind_scale", t = "i", min = 60, max = 160, def = 100 },
		{ k = "hio", w = "hud_ind_offset_y", t = "i", min = -160, max = 40, def = -72 },
		{ k = "hia", w = "hud_ind_alpha", t = "i", min = 25, max = 100, def = 100 },
		{ k = "hiq", w = "hud_ind_show_queue", t = "b", def = true },
		{ k = "hic", w = "hud_ind_only_combo", t = "b", def = false },
		{ k = "iht", w = "inv_hotkey_toggle", t = "b", def = false },
		{ k = "ict", w = "inv_ctrl_toggle", t = "b", def = false },
		{ k = "iwfe", w = "iw_farm_enable", t = "b", def = true },
		{ k = "iwfr", w = "iw_farm_range", t = "i", min = 600, max = 2600, def = 1400 },
		{ k = "iwfa", w = "iw_farm_only_alive", t = "b", def = false },
		{ k = "iwfc", w = "iw_farm_color", t = "c", def = { 88, 214, 255, 220 } },
		{ k = "iwfp", w = "iw_farm_alpha", t = "i", min = 25, max = 100, def = 75 },
		{ k = "iwfk", w = "iw_farm_key_mode", t = "i", min = 0, max = 1, def = 0 },
		{ k = "iwfi", w = "iw_farm_auto_invoke", t = "b", def = true },
		{ k = "iwfg", w = "iw_farm_auto_aggro", t = "b", def = true },
		{ k = "iwfh", w = "iw_farm_hammer", t = "b", def = false },
		{ k = "iwfo", w = "iw_farm_hammer_order", t = "i", min = 0, max = 2, def = 0 },
		{ k = "iwff", w = "iw_farm_finish_atk", t = "b", def = true },
	}
	for _, spec in ipairs(specs) do
		K.CFG_SPEC[#K.CFG_SPEC + 1] = spec
		K.CFG_BY_KEY[spec.k] = spec
	end
end

K.BUILTIN_FULL_NAMES = {
	standard = "Standard",
	legit = "Legit",
	rage = "Rage",
}

K.BUILTIN_FULL_PROFILES = {
	{
		name = "Standard",
		vals = {},
	},
	{
		name = "Legit",
		vals = {
			combo_speed = 2,
			manual_pause = 3.0,
			timing_offset = 25,
			fog_combo_time = 0.6,
			fog_chase = false,
			smart_tornado = true,
			tornado_escape_check = true,
			smart_dyn_ss = true,
			cursor_follow = false,
			precast_mode = 1,
			precast_d = true,
			cast_crafted = true,
			cast_guard = true,
			cast_guard_aoe = true,
			cast_guard_manual = true,
			blink_mode = 0,
			refresher_min_cd = 2,
			ss_enable = true,
			ss_min_mana = 30,
			ss_with_scepter = true,
			ss_self_invoke = false,
			ss_anti_overkill = true,
			ss_landing = true,
			ss_land_tp = false,
			ss_tp_start = false,
			ss_land_cyclone = true,
			ss_land_lethal = true,
			ss_controlled = true,
			ss_ctrl_mode = 1,
			ss_hard_always = false,
			ss_channel = true,
			ss_moving = false,
			ss_safety_rad = 600,
			ss_in_invis = false,
			ss_cam_move = false,
			ss_cam_only = true,
			ss_roshan = false,
			ss_tormentor = false,
			ss_visual = true,
			ss_lethal_hp = true,
			ss_hp_only_lethal = false,
			ss_predict_ring = true,
			ss_predict_only_lethal = true,
			ss_notif_enable = true,
			ss_notif_side = true,
			ss_notif_chat = false,
			ss_quick_bar = true,
			auto_interrupt = false,
			cata_enable = true,
			cata_min_heroes = 2,
			cata_self_invoke = false,
			cata_refresher = false,
			auto_ghost_hp = false,
			combo_end_ghost = 0,
			def_tornado = false,
			anti_init = false,
			auto_dispel = false,
			auto_alacrity = false,
			auto_orbs = true,
			orb_mode = 2,
			default_orb = 0,
			orb_user_delay = 3.0,
			target_style = 0,
			target_radius = 1000,
			target_unsafe = false,
			hitrun = true,
			attack_in_combo = true,
			move_style = 0,
			keep_distance = 70,
			kiting = false,
			unit_control = true,
			unit_attack = true,
			unit_utility = false,
			iw_farm_enable = true,
			iw_farm_hammer = false,
		},
	},
	{
		name = "Rage",
		vals = {
			combo_speed = 0,
			manual_pause = 0.6,
			timing_offset = 0,
			fog_combo_time = 2.0,
			fog_chase = true,
			smart_tornado = true,
			tornado_escape_check = true,
			smart_dyn_ss = true,
			aoe_cluster = true,
			continue_dynamic = true,
			cast_crafted = true,
			cast_guard = true,
			cast_guard_aoe = true,
			cast_guard_manual = false,
			shield_smart = true,
			umbrella_synergy = true,
			items_enable = true,
			blink_mode = 2,
			blink_safe_dist = 100,
			bkb_enemies = 2,
			bkb_hp = 50,
			hex_no_overlap = true,
			refresher_min_cd = 2,
			neutrals_enable = true,
			neutral_save_hp = 50,
			fallen_sky_control_only = true,
			auto_orbs = true,
			orb_mode = 1,
			default_orb_delay = 0.2,
			orb_user_delay = 0.8,
			quas_hp = 75,
			wex_walk = 0.25,
			exort_attack = true,
			ss_enable = true,
			ss_min_mana = 15,
			ss_with_scepter = true,
			ss_self_invoke = true,
			ss_anti_overkill = true,
			ss_landing = true,
			ss_land_tp = true,
			ss_tp_start = true,
			ss_land_cyclone = true,
			ss_land_lethal = false,
			ss_controlled = true,
			ss_ctrl_mode = 0,
			ss_hard_always = true,
			ss_channel = true,
			ss_moving = true,
			ss_walk_time = 1.4,
			ss_idle_time = 1.0,
			ss_dodge_pause = true,
			ss_steady_check = true,
			ss_safety_rad = 450,
			ss_in_invis = false,
			ss_cam_move = false,
			ss_cam_only = false,
			ss_roshan = true,
			ss_tormentor = true,
			ss_visual = true,
			ss_lethal_hp = true,
			ss_hp_only_lethal = true,
			ss_predict_ring = true,
			ss_predict_only_lethal = true,
			auto_interrupt = true,
			interrupt_tp = true,
			interrupt_channels = true,
			interrupt_invoke = true,
			cata_enable = true,
			cata_min_mana = 15,
			cata_mode = 0,
			cata_min_heroes = 2,
			cata_self_invoke = true,
			cata_tornado = true,
			cata_refresher = true,
			auto_ghost_hp = true,
			ghost_hp_pct = 20,
			ghost_wex_after = true,
			combo_end_ghost = 2,
			combo_end_ghost_hp = 35,
			def_tornado = true,
			def_tornado_hp = 35,
			def_tornado_range = 550,
			anti_init = true,
			anti_init_radius = 650,
			anti_init_allies = true,
			anti_init_charge = true,
			anti_init_invoke = true,
			auto_dispel = true,
			dispel_invoke = true,
			dispel_range = 1200,
			auto_alacrity = true,
			alacrity_ally = true,
			alacrity_priority = 0,
			alacrity_in_combo = true,
			alacrity_invoke = true,
			alacrity_mana = 30,
			target_style = 0,
			target_radius = 1350,
			target_unsafe = false,
			hitrun = true,
			attack_in_combo = true,
			move_style = 0,
			keep_distance = 65,
			kiting = true,
			unit_control = true,
			unit_attack = true,
			unit_utility = true,
			forge_wake_nightmare = true,
			forge_spread = true,
			iw_farm_enable = true,
			iw_farm_auto_invoke = true,
			iw_farm_auto_aggro = true,
			iw_farm_hammer = true,
			iw_farm_finish_atk = true,
		},
	},
}
function H.log(text)
	if ui.debug:Get() then
		Log.Write("[Invoker Pro] " .. tostring(text))
	end
end

function H.clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

function H.dist2d(a, b)
	if not a or not b then return 999999 end
	local dx, dy = a.x - b.x, a.y - b.y
	return math.sqrt(dx * dx + dy * dy)
end

function H.norm2d(x, y)
	local l = math.sqrt(x * x + y * y)
	if l < 0.0001 then return 0, 0, 0 end
	return x / l, y / l, l
end

function H.hero_forward_2d(unit)
	if not unit then return nil, nil end
	local rot = Entity.GetRotation(unit)
	if not rot then return nil, nil end
	local fwd = rot:GetForward()
	if not fwd then return nil, nil end
	local nx, ny, len = H.norm2d(fwd.x, fwd.y)
	if len < 0.0001 then return nil, nil end
	return nx, ny
end

function H.turn_path_clear(mp, fx, fy, dist)
	if not mp or not fx or not fy then return true end
	local d = dist or 65
	if Trees and type(Trees.InRadius) == "function" then
		for _, t in ipairs(Trees.InRadius(mp, d + 65, true) or {}) do
			local tp = Entity.GetAbsOrigin(t)
			if tp then
				local dx, dy = tp.x - mp.x, tp.y - mp.y
				local proj = dx * fx + dy * fy
				local perp = math.abs(dx * (-fy) + dy * fx)
				if proj > 0 and proj <= d + 40 and perp < 52 then
					return false
				end
			end
		end
	end
	if TempTrees and type(TempTrees.InRadius) == "function" then
		for _, t in ipairs(TempTrees.InRadius(mp, d + 65) or {}) do
			local tp = Entity.GetAbsOrigin(t)
			if tp then
				local dx, dy = tp.x - mp.x, tp.y - mp.y
				local proj = dx * fx + dy * fy
				local perp = math.abs(dx * (-fy) + dy * fx)
				if proj > 0 and proj <= d + 40 and perp < 52 then
					return false
				end
			end
		end
	end
	if not GridNav or type(GridNav.IsTraversable) ~= "function" then return true end
	if type(GridNav.IsTraversableFromTo) == "function" then
		local dst = Vector(mp.x + fx * d, mp.y + fy * d, mp.z)
		if not GridNav.IsTraversableFromTo(mp, dst, false) then
			return false
		end
	end
	for _, s in ipairs({ 30, math.min(55, d), d }) do
		local pt = Vector(mp.x + fx * s, mp.y + fy * s, mp.z)
		if not GridNav.IsTraversable(pt) then
			return false
		end
	end
	return true
end

function H.turn_hero_to(me, fx, fy, now, order_id, step_dist, use_moveto)
	if not me or not fx or not fy then return false end
	now = type(now) == "number" and now or GameRules.GetGameTime()
	if now - (state.last_turn_at or 0) < 0.08 or H.queue_len() >= 4 then return false end
	local mp = Entity.GetAbsOrigin(me)
	local player = Players.GetLocal()
	if use_moveto then
		local sd = math.max(28, step_dist or 40)
		if H.turn_path_clear(mp, fx, fy, sd) then
			local picked = Vector(mp.x + fx * sd, mp.y + fy * sd, mp.z)
			NPC.MoveTo(me, picked, false, false, false, true, order_id or "ivp_turn", true)
			state.last_turn_at = now
			return true
		end
	end
	if player then
		local dir_pt = Vector(mp.x + fx * 150, mp.y + fy * 150, mp.z)
		Player.PrepareUnitOrders(player, Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_DIRECTION, nil, dir_pt, nil, Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY, me, false, false, false, true, order_id or "ivp_turn", true)
	else
		local sd = math.max(28, step_dist or 40)
		local dir_pt = Vector(mp.x + fx * sd, mp.y + fy * sd, mp.z)
		NPC.MoveTo(me, dir_pt, false, false, false, true, order_id or "ivp_turn", true)
	end
	state.last_turn_at = now
	return true
end

function H.copy_vec(p)
	if not p then return nil end
	return Vector(p.x, p.y, p.z)
end

function H.copy_list(t)
	local out = {}
	for i = 1, #t do out[i] = t[i] end
	return out
end

function H.queue_len()
	if not Humanizer or type(Humanizer.GetOrderQueue) ~= "function" then return 0 end
	local q = Humanizer.GetOrderQueue()
	return type(q) == "table" and #q or 0
end

function H.humanizer_ready()
	if not ui.umbrella_synergy:Get() then return true end
	return H.queue_len() < 3
end

function H.is_ext_cast_yielding(now)
	return ui.umbrella_synergy:Get() and now < (state.ext_cast_yield_until or 0)
end

function H.is_ext_move_yielding(now)
	return ui.umbrella_synergy:Get() and now < (state.ext_move_yield_until or 0)
end

function H.can_issue_auto_order(now)
	if H.is_ext_cast_yielding(now) then return false end
	if not H.humanizer_ready() then return false end
	if ui.umbrella_synergy:Get() and GlobalVars and type(GlobalVars.GetServerTick) == "function" then
		if GlobalVars.GetServerTick() == state.last_auto_tick then
			return false
		end
	end
	return true
end

function H.mark_auto_order_tick()
	if GlobalVars and type(GlobalVars.GetServerTick) == "function" then
		state.last_auto_tick = GlobalVars.GetServerTick()
	end
end

function H.is_own_script_key(key)
	if not key or key == Enum.ButtonCode.KEY_NONE then return false end
	local function match_bind(b)
		if not b or type(b.Buttons) ~= "function" then return false end
		local b1, b2 = b:Buttons()
		return (b1 ~= nil and b1 ~= Enum.ButtonCode.KEY_NONE and b1 == key)
			or (b2 ~= nil and b2 ~= Enum.ButtonCode.KEY_NONE and b2 == key)
	end
	if match_bind(ui.combo_key) or match_bind(ui.cursor_key) or match_bind(ui.builder_key)
		or match_bind(ui.precast_key) or match_bind(ui.iw_farm_key)
		or match_bind(ui.slot_bind_d) or match_bind(ui.bind_self_ghost) or match_bind(ui.bind_self_alacrity)
		or (ui.switch_enable:Get() and (match_bind(ui.switch_next) or match_bind(ui.switch_prev)))
	then
		return true
	end
	for i = 1, K.MAX_SLOTS do
		if match_bind(ui.slot_binds[i]) then return true end
	end
	for _, id in ipairs(K.BIND_SPELLS) do
		if match_bind(ui.spell_binds[id]) then return true end
	end
	return false
end

function H.action_display_name(id)
	if not id then return "" end
	local key = "ivp_act_" .. tostring(id)
	local val = L(key)
	if val == key then return tostring(id) end
	return val
end

function H.spell_icon(id)
	if ui.icon_style and ui.icon_style:Get() == 1 and K.IMMORTAL_ICONS and K.IMMORTAL_ICONS[id] then
		return K.IMMORTAL_ICONS[id]
	end
	return K.SPELLS[id] and K.SPELLS[id].icon or nil
end

function H.action_icon(id)
	if K.SPELLS[id] then return H.spell_icon(id) end
	if K.ITEMS[id] then return K.ITEMS[id].icon end
	return nil
end

function H.find_item_by_menu(menu_name)
	for id, def in pairs(K.ITEMS) do
		if def.menu == menu_name then return id, def end
	end
	return nil, nil
end

function H.reset_default_slots()
	state.slots = {}
	for i = 1, K.MAX_SLOTS do
		local def = K.DEFAULT_SLOTS[i]
		state.slots[i] = {
			timed = def and def.timed ~= false or true,
			smart_items = def and def.smart_items ~= false or true,
			speed = 0,
			actions = def and H.copy_list(def.actions) or {},
		}
	end
	state.slots_customized = false
end

function H.pack_slots()
	local parts = {}
	for i = 1, K.MAX_SLOTS do
		local sl = state.slots[i] or { timed = true, smart_items = true, speed = 0, actions = {} }
		local spd = H.clamp(tonumber(sl.speed) or 0, 0, 3)
		local acts = table.concat(sl.actions or {}, ",")
		if spd > 0 then
			parts[#parts + 1] = tostring(i) .. ":" .. (sl.timed ~= false and "1" or "0") .. ":" .. (sl.smart_items ~= false and "1" or "0") .. ":" .. tostring(spd) .. ":" .. acts
		else
			parts[#parts + 1] = tostring(i) .. ":" .. (sl.timed ~= false and "1" or "0") .. ":" .. (sl.smart_items ~= false and "1" or "0") .. ":" .. acts
		end
	end
	if state.blink_migrated then
		parts[#parts + 1] = "BMIG=1"
	end
	if state.tab_migrated_v2 then
		parts[#parts + 1] = "TMIG2=1"
	end
	return table.concat(parts, "|")
end

function H.unpack_slots(raw)
	if type(raw) ~= "string" or raw == "" then return nil, 0 end
	local out = {}
	local count = 0
	for seg in raw:gmatch("[^|]+") do
		if seg == "BMIG=1" then
			state.blink_migrated = true
		elseif seg == "TMIG2=1" then
			state.tab_migrated_v2 = true
		else
			local s_str, t_str, si_str, sp_str, acts_str = seg:match("^(%d+):([01]):([01]):([0-3]):(.*)$")
			if not s_str then
				sp_str = "0"
				s_str, t_str, si_str, acts_str = seg:match("^(%d+):([01]):([01]):(.*)$")
			end
			local idx = s_str and tonumber(s_str) or nil
			if idx and idx >= 1 and idx <= K.MAX_SLOTS then
				local acts = {}
				if acts_str and acts_str ~= "" then
					for tok in acts_str:gmatch("[^,]+") do
						if K.SPELLS[tok] or K.ITEMS[tok] then
							acts[#acts + 1] = tok
						end
					end
				end
				out[idx] = {
					timed = t_str == "1",
					smart_items = si_str == "1",
					speed = tonumber(sp_str) or 0,
					actions = H.sanitize_slot_actions(acts),
				}
				count = count + 1
			end
		end
	end
	return out, count
end

function H.code_checksum(str)
	local h = 5381
	for i = 1, #str do
		h = ((h * 33) + string.byte(str, i)) & 0xFFFF
	end
	return string.format("%04X", h)
end

function H.encode_cfg_name(name)
	local s = type(name) == "string" and name or ""
	s = s:gsub("[:|=%c]", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if #s > 28 then
		local cut = 28
		while cut > 1 do
			local nb = string.byte(s, cut + 1)
			if not nb or nb < 0x80 or nb >= 0xC0 then break end
			cut = cut - 1
		end
		s = s:sub(1, cut):gsub("%s+$", "")
	end
	if s == "" then s = "Invoker" end
	local out = {}
	for i = 1, #s do
		local b = string.byte(s, i)
		local ch = string.sub(s, i, i)
		if ch:match("^[A-Za-z0-9_%-]$") then
			out[#out + 1] = ch
		else
			out[#out + 1] = string.format("%%%02X", b)
		end
	end
	return table.concat(out)
end

function H.decode_cfg_name(raw)
	if type(raw) ~= "string" or raw == "" then return "Imported" end
	local s = raw:gsub("%%([0-9A-Fa-f][0-9A-Fa-f])", function(hx)
		return string.char(tonumber(hx, 16))
	end)
	s = s:gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" then return "Imported" end
	return s
end

function H.encode_slots_segs(slots_tbl)
	local segs = {}
	for i = 1, K.MAX_SLOTS do
		local sl = (slots_tbl and slots_tbl[i]) or { timed = true, smart_items = true, speed = 0, actions = {} }
		local flg = (sl.timed ~= false and 2 or 0) + (sl.smart_items ~= false and 1 or 0) + H.clamp(tonumber(sl.speed) or 0, 0, 3) * 4
		local toks = {}
		for _, aid in ipairs(sl.actions or {}) do
			local c = K.ACT_TO_CODE and K.ACT_TO_CODE[aid] or nil
			if c then
				toks[#toks + 1] = c
			elseif K.SPELLS[aid] or K.ITEMS[aid] then
				toks[#toks + 1] = "~" .. aid .. "~"
			end
		end
		segs[i] = string.format("%X", flg) .. table.concat(toks)
	end
	return table.concat(segs, ".")
end

function H.decode_slots_segs(data_part)
	if type(data_part) ~= "string" or data_part == "" then
		return nil, "invalid"
	end
	local segs = {}
	local start_p = 1
	while true do
		local dot_p = data_part:find(".", start_p, true)
		if dot_p then
			segs[#segs + 1] = data_part:sub(start_p, dot_p - 1)
			start_p = dot_p + 1
		else
			segs[#segs + 1] = data_part:sub(start_p)
			break
		end
	end
	if #segs < 1 or #segs > K.MAX_SLOTS then
		return nil, "invalid"
	end
	local out = {}
	for idx = 1, K.MAX_SLOTS do
		local seg = segs[idx]
		if seg and #seg >= 1 then
			local flg = tonumber(seg:sub(1, 1), 16)
			if not flg or flg < 0 or flg > 15 then
				return nil, "invalid"
			end
			local acts = {}
			local p = 2
			local len_s = #seg
			while p <= len_s do
				local ch = seg:sub(p, p)
				if ch == "~" then
					local q = seg:find("~", p + 1, true)
					if not q then return nil, "invalid" end
					local aid = seg:sub(p + 1, q - 1)
					if K.SPELLS[aid] or K.ITEMS[aid] then
						acts[#acts + 1] = aid
					end
					p = q + 1
				else
					local aid = K.CODE_TO_ACT and K.CODE_TO_ACT[ch] or nil
					if aid and (K.SPELLS[aid] or K.ITEMS[aid]) then
						acts[#acts + 1] = aid
					end
					p = p + 1
				end
			end
			out[idx] = {
				timed = (flg & 2) ~= 0,
				smart_items = (flg & 1) ~= 0,
				speed = (flg >> 2),
				actions = H.sanitize_slot_actions(acts),
			}
		else
			out[idx] = { timed = true, smart_items = true, speed = 0, actions = {} }
		end
	end
	return out, "ok"
end

function H.encode_share_code(slots_tbl, name)
	local enc_name = H.encode_cfg_name(name)
	local body = "IVP1:" .. enc_name .. ":" .. H.encode_slots_segs(slots_tbl)
	return body .. ":" .. H.code_checksum(body)
end

function H.decode_share_code(raw)
	if type(raw) ~= "string" or raw == "" then
		return nil, nil, "empty"
	end
	local trimmed = raw:gsub("^%s+", ""):gsub("%s+$", "")
	local enc_name, data_part, chk = trimmed:match("^IVP1:([%w%%_%-]+):([%w%.~_]+):([0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f])$")
	if not enc_name then
		return nil, nil, "invalid"
	end
	local body = "IVP1:" .. enc_name .. ":" .. data_part
	if H.code_checksum(body) ~= chk:upper() then
		return nil, nil, "checksum"
	end
	local out, st = H.decode_slots_segs(data_part)
	if not out then
		return nil, nil, st
	end
	return out, H.decode_cfg_name(enc_name), "ok"
end

function H.fmt_cfg_float(v, prec)
	local s = string.format("%." .. tostring(prec or 2) .. "f", v)
	s = s:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
	if s == "-0" then s = "0" end
	return s
end

function H.read_widget_cfg_val(spec)
	local w = ui[spec.w]
	if not w then return nil end
	if spec.t == "m" then
		local mask = 0
		for idx, item_name in ipairs(spec.items) do
			if w:Get(item_name) == true then
				mask = mask | (1 << (idx - 1))
			end
		end
		return mask
	elseif spec.t == "c" then
		local c = w:Get()
		if type(c) == "table" or type(c) == "userdata" then
			return {
				H.clamp(math.floor((c.r or 0) + 0.5), 0, 255),
				H.clamp(math.floor((c.g or 0) + 0.5), 0, 255),
				H.clamp(math.floor((c.b or 0) + 0.5), 0, 255),
				H.clamp(math.floor((c.a or 255) + 0.5), 0, 255),
			}
		end
		return nil
	end
	return w:Get()
end

function H.encode_full_settings(override_vals, slots_tbl)
	local kvs = {}
	for _, spec in ipairs(K.CFG_SPEC) do
		local v
		if override_vals ~= nil then
			v = override_vals[spec.w]
		else
			v = H.read_widget_cfg_val(spec)
		end
		if v ~= nil then
			if spec.t == "b" then
				local bv = (v == true)
				if bv ~= spec.def then
					kvs[#kvs + 1] = spec.k .. "=" .. (bv and "1" or "0")
				end
			elseif spec.t == "i" or spec.t == "m" then
				local nv = math.floor((tonumber(v) or spec.def) + 0.5)
				if spec.t == "i" then
					nv = H.clamp(nv, spec.min, spec.max)
				end
				if nv ~= spec.def then
					if spec.t == "m" then
						kvs[#kvs + 1] = spec.k .. "=" .. string.format("%X", nv)
					else
						kvs[#kvs + 1] = spec.k .. "=" .. tostring(nv)
					end
				end
			elseif spec.t == "f" then
				local nv = H.clamp(tonumber(v) or spec.def, spec.min, spec.max)
				if math.abs(nv - spec.def) >= 0.001 then
					kvs[#kvs + 1] = spec.k .. "=" .. H.fmt_cfg_float(nv, spec.prec)
				end
			elseif spec.t == "c" then
				local dr, dg, dbv, da = spec.def[1], spec.def[2], spec.def[3], spec.def[4]
				local cr = H.clamp(math.floor((v[1] or dr) + 0.5), 0, 255)
				local cg = H.clamp(math.floor((v[2] or dg) + 0.5), 0, 255)
				local cb = H.clamp(math.floor((v[3] or dbv) + 0.5), 0, 255)
				local ca = H.clamp(math.floor((v[4] or da) + 0.5), 0, 255)
				if cr ~= dr or cg ~= dg or cb ~= dbv or ca ~= da then
					kvs[#kvs + 1] = spec.k .. "=" .. string.format("%02X%02X%02X%02X", cr, cg, cb, ca)
				end
			end
		end
	end
	if override_vals == nil then
		local ak = {}
		for ab, off in pairs(state.ss_ally_off) do
			if off then ak[#ak + 1] = ab end
		end
		if #ak > 0 then
			table.sort(ak)
			kvs[#kvs + 1] = "af=" .. table.concat(ak, ",")
		end
		local ek = {}
		for ab, off in pairs(state.ss_enemy_off) do
			if off then ek[#ek + 1] = ab end
		end
		if #ek > 0 then
			table.sort(ek)
			kvs[#kvs + 1] = "ef=" .. table.concat(ek, ",")
		end
	end
	if slots_tbl then
		kvs[#kvs + 1] = "sl=" .. H.encode_slots_segs(slots_tbl)
	end
	return table.concat(kvs, "&")
end

function H.encode_full_code(name, override_vals, slots_tbl)
	local enc_name = H.encode_cfg_name(name)
	local data_part = H.encode_full_settings(override_vals, slots_tbl)
	local body = "IVP2:" .. enc_name .. ":" .. data_part
	return body .. ":" .. H.code_checksum(body)
end

function H.decode_full_code(raw)
	if type(raw) ~= "string" or raw == "" then
		return nil, "empty"
	end
	local trimmed = raw:gsub("^%s+", ""):gsub("%s+$", "")
	local enc_name, data_part, chk = trimmed:match("^IVP2:([%w%%_%-]+):([%w%._,~&=%-]*):([0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f])$")
	if not enc_name then
		return nil, "invalid"
	end
	local body = "IVP2:" .. enc_name .. ":" .. data_part
	if H.code_checksum(body) ~= chk:upper() then
		return nil, "checksum"
	end
	local vals = {}
	local ally_off = {}
	local enemy_off = {}
	local slots_tbl = nil
	if data_part ~= "" then
		local pos = 1
		local len_d = #data_part
		while pos <= len_d do
			local amp = data_part:find("&", pos, true)
			local tok = amp and data_part:sub(pos, amp - 1) or data_part:sub(pos)
			pos = amp and (amp + 1) or (len_d + 1)
			local eq = tok:find("=", 1, true)
			if eq then
				local k = tok:sub(1, eq - 1)
				local v = tok:sub(eq + 1)
				if k == "sl" then
					local parsed_sl, st = H.decode_slots_segs(v)
					if not parsed_sl then
						return nil, st
					end
					slots_tbl = parsed_sl
				elseif k == "af" then
					for ab in v:gmatch("[^,]+") do
						if ab:match("^[%w_]+$") then
							ally_off[ab] = true
						end
					end
				elseif k == "ef" then
					for ab in v:gmatch("[^,]+") do
						if ab:match("^[%w_]+$") then
							enemy_off[ab] = true
						end
					end
				else
					local spec = K.CFG_BY_KEY[k]
					if spec then
						if spec.t == "b" then
							if v == "1" or v == "0" then
								vals[spec.w] = (v == "1")
							end
						elseif spec.t == "i" then
							local n = tonumber(v)
							if n then
								vals[spec.w] = H.clamp(math.floor(n + 0.5), spec.min, spec.max)
							end
						elseif spec.t == "f" then
							local n = tonumber(v)
							if n then
								vals[spec.w] = H.clamp(n, spec.min, spec.max)
							end
						elseif spec.t == "m" then
							local n = tonumber(v, 16)
							if n then
								vals[spec.w] = n
							end
						elseif spec.t == "c" then
							local r, g, b, a = v:match("^(%x%x)(%x%x)(%x%x)(%x%x)$")
							if r then
								vals[spec.w] = {
									tonumber(r, 16),
									tonumber(g, 16),
									tonumber(b, 16),
									tonumber(a, 16),
								}
							end
						end
					end
				end
			end
		end
	end
	return {
		name = H.decode_cfg_name(enc_name),
		vals = vals,
		ally_off = ally_off,
		enemy_off = enemy_off,
		slots = slots_tbl,
	}, "ok"
end

function H.apply_full_config(parsed, apply_slots)
	if not parsed then return false end
	local vals = parsed.vals or {}
	for _, spec in ipairs(K.CFG_SPEC) do
		local w = ui[spec.w]
		if w then
			local v = vals[spec.w]
			if v == nil then
				v = spec.def
			end
			if spec.t == "m" then
				for idx, item_name in ipairs(spec.items) do
					w:Set(item_name, ((v >> (idx - 1)) & 1) ~= 0)
				end
			elseif spec.t == "c" then
				w:Set(Color(v[1], v[2], v[3], v[4]))
			else
				w:Set(v)
			end
		end
	end
	state.ss_ally_off = {}
	for ab, off in pairs(parsed.ally_off or {}) do
		if off then state.ss_ally_off[ab] = true end
	end
	state.ss_enemy_off = {}
	for ab, off in pairs(parsed.enemy_off or {}) do
		if off then state.ss_enemy_off[ab] = true end
	end
	H.save_ss_filter_prefs()
	state.ss_flt_sig = nil
	state.ss_flt_at = 0
	local me = Heroes and Heroes.GetLocal and Heroes.GetLocal() or nil
	if me and NPC.GetUnitName(me) == K.HERO_NAME then
		local now = GameRules and GameRules.GetGameTime and GameRules.GetGameTime() or 0
		H.sync_ss_skill_filters(me, now)
	end
	if apply_slots and parsed.slots then
		for i = 1, K.MAX_SLOTS do
			state.slots[i] = parsed.slots[i]
		end
		state.slots_customized = true
		H.save_store()
	end
	refresh_disabled()
	return true
end

function H.write_store_file(packed)
	if not io or type(io.open) ~= "function" then return false end
	local f = io.open("invoker_pro_slots.txt", "w")
	if not f then return false end
	local out = {
		"ver=" .. tostring(K.SLOTS_VER),
		"rev=" .. tostring(state.store_rev or 0),
		"custom=" .. (state.slots_customized and "1" or "0"),
		"active=" .. tostring(state.active_slot or 0),
		"builder=" .. tostring(state.builder_slot or 1),
		"bmig=" .. (state.blink_migrated and "1" or "0"),
		"tmig2=" .. (state.tab_migrated_v2 and "1" or "0"),
	}
	if state.cd_pos and state.cd_pos.x and state.cd_pos.y then
		out[#out + 1] = "cd=" .. tostring(math.floor(state.cd_pos.x)) .. "," .. tostring(math.floor(state.cd_pos.y))
	end
	if state.bar_pos and state.bar_pos.x and state.bar_pos.y then
		out[#out + 1] = "bar=" .. tostring(math.floor(state.bar_pos.x)) .. "," .. tostring(math.floor(state.bar_pos.y))
	end
	if state.builder_pos and state.builder_pos.x and state.builder_pos.y then
		out[#out + 1] = "bpos=" .. tostring(math.floor(state.builder_pos.x)) .. "," .. tostring(math.floor(state.builder_pos.y))
	end
	out[#out + 1] = "pack=" .. tostring(packed or "")
	local ok_w = f:write(table.concat(out, "\n") .. "\n")
	local ok_f = f:flush()
	local ok_c = f:close()
	return ok_w ~= nil and ok_f ~= false and ok_c ~= false
end

function H.read_store_file()
	if not io or type(io.open) ~= "function" then return nil end
	local f = io.open("invoker_pro_slots.txt", "r")
	if not f then return nil end
	local raw = f:read("*a")
	f:close()
	if type(raw) ~= "string" or raw == "" then return nil end
	local res = {}
	local any = false
	for line in raw:gmatch("[^\r\n]+") do
		local k, v = line:match("^([^=]+)=(.*)$")
		if k and v then
			any = true
			if k == "ver" then
				res.ver = tonumber(v)
			elseif k == "rev" then
				res.rev = tonumber(v)
			elseif k == "custom" then
				res.custom = (v == "1")
			elseif k == "active" then
				res.active = tonumber(v)
			elseif k == "builder" then
				res.builder = tonumber(v)
			elseif k == "bmig" then
				res.bmig = (v == "1")
			elseif k == "tmig2" then
				res.tmig2 = (v == "1")
			elseif k == "cd" or k == "bar" or k == "bpos" then
				local sx, sy = v:match("^([^,]+),([^,]+)$")
				local nx, ny = tonumber(sx), tonumber(sy)
				if nx and ny then
					if k == "cd" then res.cd_pos = { x = nx, y = ny }
					elseif k == "bar" then res.bar_pos = { x = nx, y = ny }
					else res.builder_pos = { x = nx, y = ny } end
				end
			elseif k == "pack" then
				res.pack = v
			end
		end
	end
	if not any then return nil end
	return res
end

function H.save_store()
	if not state.store_loaded then return end
	state.store_rev = (state.store_rev or 0) + 1
	local packed = H.pack_slots()
	if type(db) == "userdata" or type(db) == "table" then
		local raw_slots = {}
		for i = 1, K.MAX_SLOTS do
			local sl = state.slots[i] or { timed = true, smart_items = true, speed = 0, actions = {} }
			raw_slots[i] = {
				timed = sl.timed ~= false,
				smart_items = sl.smart_items ~= false,
				speed = H.clamp(tonumber(sl.speed) or 0, 0, 3),
				actions = H.copy_list(sl.actions or {}),
			}
		end
		db[K.DB_KEY] = nil
		db[K.DB_KEY] = {
			slots_ver = K.SLOTS_VER,
			store_rev = state.store_rev,
			customized = state.slots_customized == true,
			blink_migrated = state.blink_migrated == true,
			tab_migrated_v2 = state.tab_migrated_v2 == true,
			active_slot = state.active_slot,
			builder_slot = state.builder_slot,
			slots = raw_slots,
			cd_pos = state.cd_pos and { x = state.cd_pos.x, y = state.cd_pos.y } or nil,
			bar_pos = state.bar_pos and { x = state.bar_pos.x, y = state.bar_pos.y } or nil,
			builder_pos = state.builder_pos and { x = state.builder_pos.x, y = state.builder_pos.y } or nil,
		}
		db[K.DB_KEY .. "_pack"] = packed
	end
	if Config and Config.WriteString then
		Config.WriteString("invoker_pro", "slots_pack", packed)
		Config.WriteInt("invoker_pro", "slots_ver", K.SLOTS_VER)
		Config.WriteInt("invoker_pro", "slots_rev", state.store_rev)
		Config.WriteInt("invoker_pro", "slots_custom", state.slots_customized and 1 or 0)
		Config.WriteInt("invoker_pro", "blink_mig", state.blink_migrated and 1 or 0)
		Config.WriteInt("invoker_pro", "tab_mig_v2", state.tab_migrated_v2 and 1 or 0)
		if Config.WriteInt then
			if state.cd_pos and state.cd_pos.x and state.cd_pos.y then
				Config.WriteInt("invoker_pro", "cd_x", math.floor(state.cd_pos.x))
				Config.WriteInt("invoker_pro", "cd_y", math.floor(state.cd_pos.y))
			end
			if state.bar_pos and state.bar_pos.x and state.bar_pos.y then
				Config.WriteInt("invoker_pro", "bar_x", math.floor(state.bar_pos.x))
				Config.WriteInt("invoker_pro", "bar_y", math.floor(state.bar_pos.y))
			end
			if state.builder_pos and state.builder_pos.x and state.builder_pos.y then
				Config.WriteInt("invoker_pro", "bpos_x", math.floor(state.builder_pos.x))
				Config.WriteInt("invoker_pro", "bpos_y", math.floor(state.builder_pos.y))
			end
		end
	end
	H.write_store_file(packed)
	if ui.slots_backup then
		ui.slots_backup:Set(H.encode_share_code(state.slots, "Auto"))
	end
end

function H.action_family(aid)
	if aid == "cataclysm" or aid == "sun_strike" then
		return "sun_strike"
	end
	local pair = K.PAIRED_ITEMS and K.PAIRED_ITEMS[aid]
	if pair and pair.family then
		return pair.family
	end
	return aid
end

function H.can_add_action_to_slot(acts, aid)
	if not acts or not aid then return false end
	if #acts >= K.MAX_ACTIONS then return false end
	if aid == "refresher" then
		for _, a in ipairs(acts) do
			if a == "refresher" then return false end
		end
		return true
	end
	local fam = H.action_family(aid)
	local last_ref = 0
	for i, a in ipairs(acts) do
		if a == "refresher" then last_ref = i end
	end
	for i = last_ref + 1, #acts do
		if H.action_family(acts[i]) == fam then
			return false
		end
	end
	return true
end

function H.sanitize_slot_actions(acts)
	local out = {}
	local seg_used = {}
	local has_ref = false
	for _, a in ipairs(acts or {}) do
		if K.SPELLS[a] or K.ITEMS[a] then
			if a == "refresher" then
				if not has_ref then
					out[#out + 1] = a
					has_ref = true
					seg_used = {}
				end
			else
				local fam = H.action_family(a)
				if not seg_used[fam] then
					out[#out + 1] = a
					seg_used[fam] = true
				end
			end
			if #out >= K.MAX_ACTIONS then break end
		end
	end
	return out
end

function H.is_valid_slot_order(acts)
	local seg_used = {}
	local has_ref = false
	for _, a in ipairs(acts or {}) do
		if a == "refresher" then
			if has_ref then return false end
			has_ref = true
			seg_used = {}
		else
			local fam = H.action_family(a)
			if seg_used[fam] then return false end
			seg_used[fam] = true
		end
	end
	return true
end

function H.build_reordered_actions(acts, from_idx, to_idx)
	local test = H.copy_list(acts or {})
	if from_idx < 1 or from_idx > #test then return test, false end
	local item = table.remove(test, from_idx)
	local ins = H.clamp(to_idx, 1, #test + 1)
	table.insert(test, ins, item)
	return test, H.is_valid_slot_order(test)
end

function H.parse_gui_json_subkeys(raw, tab_name)
	local out = {}
	if type(raw) ~= "string" or raw == "" or type(tab_name) ~= "string" then
		return out
	end
	local head_s = '"Heroes/Hero List/Invoker Pro/' .. tab_name .. '/'
	local prefix = head_s .. 'ivp_'
	local base_off = #head_s
	local pos = 1
	local raw_len = #raw
	while true do
		local s, e = raw:find(prefix, pos, true)
		if not s then break end
		local q_end = raw:find('"', s + 1, true)
		if not q_end then break end
		local colon = raw:find(":", q_end + 1, true)
		local ok_colon = colon and (colon == q_end + 1 or raw:sub(q_end + 1, colon - 1):match("^%s*$") ~= nil)
		if ok_colon then
			local subpath = raw:sub(s + base_off, q_end - 1)
			local vpos = raw:find("%S", colon + 1)
			if vpos and vpos <= raw_len then
				local ch = raw:sub(vpos, vpos)
				if ch == "{" then
					local b_end = raw:find("}", vpos + 1, true)
					if b_end then
						local blk = raw:sub(vpos + 1, b_end - 1)
						local tbl = {}
						for k_s, b_s in blk:gmatch('"([^"]+)"%s*:%s*(%a+)') do
							if b_s == "true" or b_s == "false" then
								tbl[k_s] = (b_s == "true")
							end
						end
						out[subpath] = { kind = "obj", val = tbl }
						pos = b_end + 1
					else
						pos = e + 1
					end
				elseif ch == "[" then
					local a_end = raw:find("]", vpos + 1, true)
					if a_end then
						local blk = raw:sub(vpos + 1, a_end - 1)
						local arr = {}
						for ns in blk:gmatch("%-?%d+%.?%d*") do
							arr[#arr + 1] = tonumber(ns)
						end
						out[subpath] = { kind = "arr", val = arr }
						pos = a_end + 1
					else
						pos = e + 1
					end
				elseif ch == '"' then
					local i = vpos + 1
					local esc = false
					local str_end = nil
					while i <= raw_len do
						local c = raw:sub(i, i)
						if esc then
							esc = false
						elseif c == "\\" then
							esc = true
						elseif c == '"' then
							str_end = i
							break
						end
						i = i + 1
					end
					if str_end then
						out[subpath] = { kind = "str", val = raw:sub(vpos + 1, str_end - 1) }
						pos = str_end + 1
					else
						pos = e + 1
					end
				elseif raw:sub(vpos, vpos + 3) == "true" then
					out[subpath] = { kind = "bool", val = true }
					pos = vpos + 4
				elseif raw:sub(vpos, vpos + 4) == "false" then
					out[subpath] = { kind = "bool", val = false }
					pos = vpos + 5
				else
					local n_end = raw:find("[^%-%d%.eE%+]", vpos)
					local num_s = raw:sub(vpos, n_end and (n_end - 1) or raw_len)
					local nv = tonumber(num_s)
					if nv then
						out[subpath] = { kind = "num", val = nv }
						pos = vpos + #num_s
					else
						pos = e + 1
					end
				end
			else
				pos = e + 1
			end
		else
			pos = e + 1
		end
	end
	return out
end

function H.migrate_legacy_tab_settings()
	if not io or type(io.open) ~= "function" then return false, 0 end
	local f = io.open("gui.json", "r")
	if not f then return false, 0 end
	local raw = f:read("*a")
	f:close()
	if type(raw) ~= "string" or raw == "" then return false, 0 end

	local old_auto = H.parse_gui_json_subkeys(raw, "Auto-use")
	local new_auto = H.parse_gui_json_subkeys(raw, "Auto Usage")
	local old_ind = H.parse_gui_json_subkeys(raw, "Individual")
	local new_ind = H.parse_gui_json_subkeys(raw, "Additional Settings")

	local changed = 0
	local function resolve_combo_idx(w, opts, s)
		if type(s) ~= "string" or type(opts) ~= "table" then return nil end
		for i, ok in ipairs(opts) do
			if s == ok then return i - 1 end
			for li = 0, 4 do
				if localization.Get(ok, li) == s then
					return i - 1
				end
			end
		end
		if w and w.List then
			for wi, wt in ipairs(w:List() or {}) do
				if wt == s then return wi - 1 end
			end
		end
		return nil
	end

	local function apply_tab(old_m, new_m, specs)
		for _, sp in ipairs(specs) do
			local path, w, kind, def, lo, hi, opts = sp[1], sp[2], sp[3], sp[4], sp[5], sp[6], sp[7]
			local ov = old_m[path]
			if ov and w then
				if kind == "bool" then
					if ov.kind == "bool" and new_m[path] == nil and w:Get() == def and ov.val ~= def then
						w:Set(ov.val)
						changed = changed + 1
					end
				elseif kind == "int" then
					if ov.kind == "num" and math.abs(w:Get() - def) < 0.001 and math.abs(ov.val - def) >= 0.001 then
						w:Set(math.floor(H.clamp(ov.val, lo, hi) + 0.5))
						changed = changed + 1
					end
				elseif kind == "float" then
					if ov.kind == "num" and math.abs(w:Get() - def) < 0.001 and math.abs(ov.val - def) >= 0.001 then
						w:Set(H.clamp(ov.val, lo, hi))
						changed = changed + 1
					end
				elseif kind == "combo" then
					if ov.kind == "str" and new_m[path] == nil and w:Get() == def then
						local idx = resolve_combo_idx(w, opts, ov.val)
						if idx ~= nil and idx ~= def then
							w:Set(idx)
							changed = changed + 1
						end
					end
				elseif kind == "bind" then
					if ov.kind == "arr" and w:Get(0) == Enum.ButtonCode.KEY_NONE and (ov.val[1] or 0) > 0 then
						w:Set(math.floor(ov.val[1]), math.floor(ov.val[2] or 0))
						changed = changed + 1
					end
				elseif kind == "ms" then
					if ov.kind == "obj" and type(def) == "table" then
						local cur_is_def = true
						local old_differs = false
						for k, dv in pairs(def) do
							if w:Get(k) ~= dv then
								cur_is_def = false
								break
							end
							if ov.val[k] ~= nil and ov.val[k] ~= dv then
								old_differs = true
							end
						end
						if cur_is_def and old_differs then
							for k, dv in pairs(def) do
								if ov.val[k] ~= nil then
									w:Set(k, ov.val[k])
								end
							end
							changed = changed + 1
						end
					end
				elseif kind == "color" then
					if ov.kind == "arr" and #ov.val >= 4 and type(def) == "table" then
						local c = w:Get()
						if c and c.r == def[1] and c.g == def[2] and c.b == def[3] and c.a == def[4] then
							if ov.val[1] ~= def[1] or ov.val[2] ~= def[2] or ov.val[3] ~= def[3] or ov.val[4] ~= def[4] then
								w:Set(Color(math.floor(ov.val[1]), math.floor(ov.val[2]), math.floor(ov.val[3]), math.floor(ov.val[4])))
								changed = changed + 1
							end
						end
					end
				end
			end
		end
	end

	local ss_mode_opts = { "ivp_ss_mode_always", "ivp_ss_mode_lethal", "ivp_ss_mode_near" }
	local ceg_opts = { "ivp_ceg_off", "ivp_ceg_done", "ivp_ceg_lowhp", "ivp_ceg_always" }

	apply_tab(old_auto, new_auto, {
		{ "ivp_group_ss/ivp_ss_enable", ui.ss_enable, "bool", true },
		{ "ivp_group_ss/ivp_ss_min_mana", ui.ss_min_mana, "int", 25, 0, 80 },
		{ "ivp_group_ss/ivp_ss_with_scepter", ui.ss_with_scepter, "bool", true },
		{ "ivp_group_ss/ivp_ss_self_invoke", ui.ss_self_invoke, "bool", true },
		{ "ivp_group_ss/ivp_ss_anti_overkill", ui.ss_anti_overkill, "bool", true },
		{ "ivp_group_ss/ivp_ss_landing", ui.ss_landing, "bool", true },
		{ "ivp_group_ss/ivp_ss_landing/ivp_gear_ss_landing/ivp_ss_land_tp", ui.ss_land_tp, "bool", true },
		{ "ivp_group_ss/ivp_ss_landing/ivp_gear_ss_landing/ivp_ss_land_cyclone", ui.ss_land_cyclone, "bool", true },
		{ "ivp_group_ss/ivp_ss_landing/ivp_gear_ss_landing/ivp_ss_land_lethal", ui.ss_land_lethal, "bool", true },
		{ "ivp_group_ss/ivp_ss_controlled", ui.ss_controlled, "bool", true },
		{ "ivp_group_ss/ivp_ss_controlled/ivp_gear_ss_ctrl/ivp_ss_ctrl_mode", ui.ss_ctrl_mode, "combo", 1, nil, nil, ss_mode_opts },
		{ "ivp_group_ss/ivp_ss_controlled/ivp_gear_ss_ctrl/ivp_ss_hard_always", ui.ss_hard_always, "bool", true },
		{ "ivp_group_ss/ivp_ss_controlled/ivp_gear_ss_ctrl/ivp_ss_channel", ui.ss_channel, "bool", true },
		{ "ivp_group_ss/ivp_ss_moving", ui.ss_moving, "bool", true },
		{ "ivp_group_ss/ivp_ss_moving/ivp_gear_ss_moving/ivp_ss_walk_time", ui.ss_walk_time, "float", 1.8, 0.8, 3.5 },
		{ "ivp_group_ss/ivp_ss_moving/ivp_gear_ss_moving/ivp_ss_idle_time", ui.ss_idle_time, "float", 1.2, 0.5, 3.0 },
		{ "ivp_group_ss/ivp_ss_moving/ivp_gear_ss_moving/ivp_ss_dodge_pause", ui.ss_dodge_pause, "bool", true },
		{ "ivp_group_ss/ivp_ss_moving/ivp_gear_ss_moving/ivp_ss_steady_check", ui.ss_steady_check, "bool", true },
		{ "ivp_group_ss/ivp_ss_safety_rad", ui.ss_safety_rad, "int", 550, 0, 1500 },
		{ "ivp_group_ss/ivp_ss_in_invis", ui.ss_in_invis, "bool", false },
		{ "ivp_group_ss/ivp_ss_cam_move", ui.ss_cam_move, "bool", false },
		{ "ivp_group_ss/ivp_ss_cam_move/ivp_gear_ss_cam/ivp_ss_cam_only", ui.ss_cam_only, "bool", false },
		{ "ivp_group_ss/ivp_ss_cam_move/ivp_gear_ss_cam/ivp_ss_cam_return", ui.ss_cam_return, "bool", true },
		{ "ivp_group_ss/ivp_ss_cam_move/ivp_gear_ss_cam/ivp_ss_cam_return_delay", ui.ss_cam_return_delay, "float", 2.5, 1.0, 5.0 },
		{ "ivp_group_ss/ivp_ss_cam_move/ivp_gear_ss_cam/ivp_ss_cam_cd", ui.ss_cam_cd, "float", 3.0, 0.5, 10.0 },
		{ "ivp_group_ss/ivp_ss_visual", ui.ss_visual, "bool", true },
		{ "ivp_group_ss/ivp_ss_quick_bar", ui.ss_quick_bar, "bool", true },
		{ "ivp_group_steal/ivp_ss_roshan", ui.ss_roshan, "bool", false },
		{ "ivp_group_steal/ivp_ss_tormentor", ui.ss_tormentor, "bool", false },
		{ "ivp_group_interrupt/ivp_auto_interrupt", ui.auto_interrupt, "bool", true },
		{ "ivp_group_interrupt/ivp_interrupt_spells", ui.interrupt_spells, "ms", { ["Cold Snap"] = true, ["Tornado"] = true } },
		{ "ivp_group_interrupt/ivp_interrupt_tp", ui.interrupt_tp, "bool", true },
		{ "ivp_group_interrupt/ivp_interrupt_channels", ui.interrupt_channels, "bool", true },
		{ "ivp_group_interrupt/ivp_interrupt_invoke", ui.interrupt_invoke, "bool", true },
		{ "ivp_group_cata/ivp_cata_enable", ui.cata_enable, "bool", true },
		{ "ivp_group_cata/ivp_cata_min_mana", ui.cata_min_mana, "int", 25, 0, 80 },
		{ "ivp_group_cata/ivp_cata_mode", ui.cata_mode, "combo", 0, nil, nil, ss_mode_opts },
		{ "ivp_group_cata/ivp_cata_min_heroes", ui.cata_min_heroes, "int", 2, 1, 5 },
		{ "ivp_group_cata/ivp_cata_self_invoke", ui.cata_self_invoke, "bool", true },
		{ "ivp_group_cata/ivp_cata_tornado", ui.cata_tornado, "bool", true },
		{ "ivp_group_cata/ivp_cata_refresher", ui.cata_refresher, "bool", false },
		{ "ivp_group_assist/ivp_auto_ghost_hp", ui.auto_ghost_hp, "bool", false },
		{ "ivp_group_assist/ivp_auto_ghost_hp/ivp_gear_ghost/ivp_ghost_hp_pct", ui.ghost_hp_pct, "int", 20, 5, 50 },
		{ "ivp_group_assist/ivp_auto_ghost_hp/ivp_gear_ghost/ivp_ghost_wex_after", ui.ghost_wex_after, "bool", true },
		{ "ivp_group_assist/ivp_combo_end_ghost", ui.combo_end_ghost, "combo", 0, nil, nil, ceg_opts },
		{ "ivp_group_assist/ivp_combo_end_ghost/ivp_gear_ceg/ivp_combo_end_ghost_hp", ui.combo_end_ghost_hp, "int", 40, 10, 80 },
		{ "ivp_group_assist/ivp_combo_end_ghost/ivp_gear_ceg/ivp_combo_end_ghost_wex", ui.combo_end_ghost_wex, "bool", true },
		{ "ivp_group_assist/ivp_def_tornado", ui.def_tornado, "bool", false },
		{ "ivp_group_assist/ivp_def_tornado/ivp_gear_def_tornado/ivp_def_tornado_hp", ui.def_tornado_hp, "int", 30, 10, 60 },
		{ "ivp_group_assist/ivp_def_tornado/ivp_gear_def_tornado/ivp_def_tornado_range", ui.def_tornado_range, "int", 500, 250, 900 },
		{ "ivp_group_assist/ivp_auto_dispel", ui.auto_dispel, "bool", false },
		{ "ivp_group_assist/ivp_auto_dispel/ivp_gear_dispel/ivp_dispel_invoke", ui.dispel_invoke, "bool", false },
		{ "ivp_group_assist/ivp_auto_dispel/ivp_gear_dispel/ivp_dispel_range", ui.dispel_range, "int", 1200, 600, 1800 },
		{ "ivp_group_assist/ivp_auto_alacrity", ui.auto_alacrity, "bool", false },
		{ "ivp_group_assist/ivp_auto_alacrity/ivp_gear_alacrity/ivp_alacrity_ally", ui.alacrity_ally, "bool", true },
		{ "ivp_group_assist/ivp_auto_alacrity/ivp_gear_alacrity/ivp_alacrity_invoke", ui.alacrity_invoke, "bool", false },
		{ "ivp_group_assist/ivp_auto_alacrity/ivp_gear_alacrity/ivp_alacrity_mana", ui.alacrity_mana, "int", 35, 10, 80 },
	})

	apply_tab(old_ind, new_ind, {
		{ "ivp_group_target/ivp_target_style", ui.target_style, "combo", 0, nil, nil, { "ivp_target_locked", "ivp_target_free" } },
		{ "ivp_group_target/ivp_target_radius", ui.target_radius, "int", 1200, 500, 2200 },
		{ "ivp_group_target/ivp_target_indicator", ui.target_indicator, "bool", true },
		{ "ivp_group_target/ivp_target_works_on", ui.target_works_on, "ms", { ["Illusions"] = false, ["Clones"] = true, ["Spirit Bear"] = true } },
		{ "ivp_group_target/ivp_target_unsafe", ui.target_unsafe, "bool", false },
		{ "ivp_group_hitrun/ivp_hitrun", ui.hitrun, "bool", true },
		{ "ivp_group_hitrun/ivp_attack_in_combo", ui.attack_in_combo, "bool", true },
		{ "ivp_group_hitrun/ivp_move_style", ui.move_style, "combo", 0, nil, nil, { "ivp_move_enemy", "ivp_move_cursor", "ivp_move_none" } },
		{ "ivp_group_hitrun/ivp_no_target_mode", ui.no_target_mode, "combo", 0, nil, nil, { "ivp_no_target_move", "ivp_no_target_idle" } },
		{ "ivp_group_hitrun/ivp_keep_distance", ui.keep_distance, "int", 65, 0, 100 },
		{ "ivp_group_hitrun/ivp_kiting", ui.kiting, "bool", false },
		{ "ivp_group_units/ivp_unit_control", ui.unit_control, "bool", true },
		{ "ivp_group_units/ivp_unit_types", ui.unit_types, "ms", { ["Forged Spirits"] = true, ["Illusions"] = true } },
		{ "ivp_group_units/ivp_unit_attack", ui.unit_attack, "bool", true },
		{ "ivp_group_units/ivp_unit_utility", ui.unit_utility, "bool", true },
		{ "ivp_group_units/ivp_unit_utility/ivp_gear_unit_util/ivp_forge_wake_nightmare", ui.forge_wake_nightmare, "bool", true },
		{ "ivp_group_units/ivp_unit_utility/ivp_gear_unit_util/ivp_forge_spread", ui.forge_spread, "bool", true },
		{ "ivp_group_hud_ind/ivp_inv_item_badges", ui.inv_item_badges, "bool", true },
		{ "ivp_group_hud_ind/ivp_hud_ability_ind", ui.hud_ability_ind, "bool", true },
		{ "ivp_group_hud_ind/ivp_inv_hotkey_toggle", ui.inv_hotkey_toggle, "bool", false },
		{ "ivp_group_iw_farm/ivp_iw_farm_enable", ui.iw_farm_enable, "bool", true },
		{ "ivp_group_iw_farm/ivp_iw_farm_enable/ivp_gear_iw_farm/ivp_iw_farm_range", ui.iw_farm_range, "int", 1400, 600, 2600 },
		{ "ivp_group_iw_farm/ivp_iw_farm_enable/ivp_gear_iw_farm/ivp_iw_farm_only_alive", ui.iw_farm_only_alive, "bool", false },
		{ "ivp_group_iw_farm/ivp_iw_farm_enable/ivp_gear_iw_farm/ivp_iw_farm_color", ui.iw_farm_color, "color", { 88, 214, 255, 220 } },
		{ "ivp_group_iw_farm/ivp_iw_farm_enable/ivp_gear_iw_farm/ivp_iw_farm_alpha", ui.iw_farm_alpha, "int", 75, 25, 100 },
		{ "ivp_group_iw_farm/ivp_iw_farm_key", ui.iw_farm_key, "bind", Enum.ButtonCode.KEY_NONE },
		{ "ivp_group_iw_farm/ivp_iw_farm_key/ivp_gear_iw_farm_auto/ivp_iw_farm_auto_invoke", ui.iw_farm_auto_invoke, "bool", true },
		{ "ivp_group_iw_farm/ivp_iw_farm_key/ivp_gear_iw_farm_auto/ivp_iw_farm_hammer", ui.iw_farm_hammer, "bool", false },
	})

	if changed > 0 then
		refresh_disabled()
	end
	if (ui.debug and ui.debug:Get()) or changed > 0 then
		local oa_n, oi_n = 0, 0
		for _ in pairs(old_auto) do oa_n = oa_n + 1 end
		for _ in pairs(old_ind) do oi_n = oi_n + 1 end
		Log.Write("[Invoker Pro] Tab migration: old_auto=" .. tostring(oa_n) .. " old_ind=" .. tostring(oi_n) .. " restored=" .. tostring(changed))
	end
	return true, changed
end

function H.load_store()
	if state.store_loaded then return end
	state.store_loaded = true
	H.reset_default_slots()
	local fdata = H.read_store_file()
	local has_db = (type(db) == "userdata" or type(db) == "table")
	local t = nil
	if has_db then
		local node = db[K.DB_KEY]
		if type(node) == "userdata" or type(node) == "table" then
			t = type(node.to_table) == "function" and node:to_table() or node
		end
	end
	if type(t) == "table" then
		if type(t.active_slot) == "number" then
			state.active_slot = H.clamp(math.floor(t.active_slot), 0, K.MAX_SLOTS)
		end
		if type(t.builder_slot) == "number" then
			state.builder_slot = H.clamp(math.floor(t.builder_slot), 0, K.MAX_SLOTS)
		end
		if type(t.cd_pos) == "table" and t.cd_pos.x and t.cd_pos.y then
			state.cd_pos = { x = t.cd_pos.x, y = t.cd_pos.y }
		end
		if type(t.bar_pos) == "table" and t.bar_pos.x and t.bar_pos.y then
			state.bar_pos = { x = t.bar_pos.x, y = t.bar_pos.y }
		end
		if type(t.builder_pos) == "table" and t.builder_pos.x and t.builder_pos.y then
			state.builder_pos = { x = t.builder_pos.x, y = t.builder_pos.y }
		end
		state.slots_customized = t.customized == true
		if t.blink_migrated == true then state.blink_migrated = true end
		if t.tab_migrated_v2 == true then state.tab_migrated_v2 = true end
	end
	local db_rev = (type(t) == "table" and type(t.store_rev) == "number") and t.store_rev or 0
	local file_rev = (fdata and type(fdata.rev) == "number") and fdata.rev or 0
	local cfg_rev = (Config and Config.ReadInt) and (Config.ReadInt("invoker_pro", "slots_rev", 0) or 0) or 0
	state.store_rev = math.max(db_rev, file_rev, cfg_rev)
	if fdata and file_rev >= db_rev then
		if type(fdata.active) == "number" then
			state.active_slot = H.clamp(math.floor(fdata.active), 0, K.MAX_SLOTS)
		end
		if type(fdata.builder) == "number" then
			state.builder_slot = H.clamp(math.floor(fdata.builder), 0, K.MAX_SLOTS)
		end
		if fdata.cd_pos then state.cd_pos = fdata.cd_pos end
		if fdata.bar_pos then state.bar_pos = fdata.bar_pos end
		if fdata.builder_pos then state.builder_pos = fdata.builder_pos end
		if fdata.custom ~= nil then
			state.slots_customized = fdata.custom == true
		end
		if fdata.bmig == true then state.blink_migrated = true end
		if fdata.tmig2 == true then state.tab_migrated_v2 = true end
	end
	local saved_slots_ver = 0
	if Config and Config.ReadInt then
		saved_slots_ver = Config.ReadInt("invoker_pro", "slots_ver", 0) or 0
		if Config.ReadInt("invoker_pro", "blink_mig", 0) == 1 then
			state.blink_migrated = true
		end
		if Config.ReadInt("invoker_pro", "tab_mig_v2", 0) == 1 then
			state.tab_migrated_v2 = true
		end
		if not state.cd_pos then
			local cx = Config.ReadInt("invoker_pro", "cd_x", -1)
			local cy = Config.ReadInt("invoker_pro", "cd_y", -1)
			if cx >= 0 and cy >= 0 then state.cd_pos = { x = cx, y = cy } end
		end
		if not state.bar_pos then
			local bx = Config.ReadInt("invoker_pro", "bar_x", -1)
			local by = Config.ReadInt("invoker_pro", "bar_y", -1)
			if bx >= 0 and by >= 0 then state.bar_pos = { x = bx, y = by } end
		end
		if not state.builder_pos then
			local px = Config.ReadInt("invoker_pro", "bpos_x", -1)
			local py = Config.ReadInt("invoker_pro", "bpos_y", -1)
			if px >= 0 and py >= 0 then state.builder_pos = { x = px, y = py } end
		end
	end
	local need_save = false

	local function has_any_actions(tbl)
		for i = 1, K.MAX_SLOTS do
			local sl = tbl[i]
			if sl and sl.actions and #sl.actions > 0 then
				return true
			end
		end
		return false
	end

	local loaded_slots = false
	local loaded_from_legacy = false
	local file_newest = fdata ~= nil and type(fdata.pack) == "string" and fdata.pack ~= "" and file_rev >= math.max(db_rev, cfg_rev)
	if file_newest then
		local parsed, cnt = H.unpack_slots(fdata.pack)
		if parsed and cnt >= 1 and (fdata.custom == true or has_any_actions(parsed)) then
			for idx, sl in pairs(parsed) do
				state.slots[idx] = sl
			end
			loaded_slots = true
		end
	end

	if not loaded_slots then
		local db_pack = has_db and db[K.DB_KEY .. "_pack"] or nil
		local cfg_pack = (Config and Config.ReadString) and Config.ReadString("invoker_pro", "slots_pack", "") or nil
		if type(cfg_pack) == "string" and cfg_pack ~= "" and Config.ReadInt("invoker_pro", "slots_custom", 0) == 1 then
			state.slots_customized = true
		end
		local pack_cands = (cfg_rev > db_rev)
			and { cfg_pack, db_pack, fdata and fdata.pack or nil }
			or { db_pack, cfg_pack, fdata and fdata.pack or nil }
		for ci, pack_str in ipairs(pack_cands) do
			if type(pack_str) == "string" and pack_str ~= "" then
				local parsed, cnt = H.unpack_slots(pack_str)
				if parsed and cnt >= 1 and (state.slots_customized or (fdata and fdata.custom == true) or has_any_actions(parsed)) then
					for idx, sl in pairs(parsed) do
						state.slots[idx] = sl
					end
					loaded_slots = true
					loaded_from_legacy = true
					if ci < 3 and fdata and type(fdata.pack) == "string" and fdata.pack ~= "" and file_rev < math.max(db_rev, cfg_rev) then
						need_save = true
					end
					break
				end
			end
		end
	end

	if not loaded_slots and ui.slots_backup then
		local braw = ui.slots_backup:Get()
		if type(braw) == "string" and braw ~= "" then
			local parsed = H.decode_share_code(braw)
			if parsed and has_any_actions(parsed) then
				for idx = 1, K.MAX_SLOTS do
					state.slots[idx] = parsed[idx]
				end
				state.slots_customized = true
				loaded_slots = true
				loaded_from_legacy = true
			end
		end
	end

	if not loaded_slots and type(t) == "table" and type(t.slots) == "table" then
		local parsed = {}
		local cnt = 0
		for i = 1, K.MAX_SLOTS do
			local s = t.slots[i] or t.slots[tostring(i)]
			if type(s) == "table" then
				local acts = {}
				local raw_a = type(s.actions) == "table" and s.actions or {}
				for idx = 1, K.MAX_ACTIONS do
					local aid = raw_a[idx] or raw_a[tostring(idx)]
					if type(aid) == "string" and (K.SPELLS[aid] or K.ITEMS[aid]) then
						acts[#acts + 1] = aid
					end
				end
				parsed[i] = {
					timed = s.timed ~= false,
					smart_items = s.smart_items ~= false,
					speed = H.clamp(tonumber(s.speed) or 0, 0, 3),
					actions = H.sanitize_slot_actions(acts),
				}
				cnt = cnt + 1
			end
		end
		if cnt >= 1 and (state.slots_customized or has_any_actions(parsed)) then
			for idx, sl in pairs(parsed) do
				state.slots[idx] = sl
			end
			loaded_slots = true
			loaded_from_legacy = true
		end
	end

	if loaded_slots and ui.slots_backup then
		local cur_b = ui.slots_backup:Get()
		if type(cur_b) ~= "string" or cur_b == "" then
			need_save = true
		end
	end

	local non_empty = 0
	for i = 1, K.MAX_SLOTS do
		local sl = state.slots[i]
		if sl and sl.actions and #sl.actions > 0 then
			non_empty = non_empty + 1
		end
	end
	if not state.blink_migrated then
		if ui.blink_safe_dist:Get() >= 280 then
			ui.blink_safe_dist:Set(115)
		end
		state.blink_migrated = true
		need_save = true
	end
	if not state.tab_migrated_v2 then
		local mig_ok = H.migrate_legacy_tab_settings()
		if mig_ok then
			state.tab_migrated_v2 = true
			need_save = true
		end
	end
	if (non_empty == 0 or saved_slots_ver < K.SLOTS_VER) and not state.slots_customized then
		H.reset_default_slots()
		H.save_store()
	elseif saved_slots_ver < K.SLOTS_VER or loaded_from_legacy or need_save then
		H.save_store()
	end
end

ui.reset_combos:SetCallback(function()
	state.store_loaded = true
	H.reset_default_slots()
	H.save_store()
	H.log("reset slots to defaults")
end)

function H.set_cfg_status(text)
	if ui.cfg_status then
		local s = tostring(text or "")
		ui.cfg_status:ForceLocalization(s)
		ui.cfg_status:Name(s)
	end
end

function H.refresh_preset_dropdown(sel_name)
	if not ui.cfg_preset then return end
	if #state.presets == 0 then
		ui.cfg_preset:Update({ "ivp_cfg_empty" }, 0)
		return
	end
	local names = {}
	local sel_idx = nil
	local target_key = type(sel_name) == "string" and sel_name:lower() or nil
	for i, p in ipairs(state.presets) do
		names[i] = p.name
		if target_key and p.name:lower() == target_key then
			sel_idx = i - 1
		end
	end
	if sel_idx == nil then
		sel_idx = H.clamp(ui.cfg_preset:Get() or 0, 0, #names - 1)
	end
	ui.cfg_preset:Update(names, sel_idx)
end

function H.save_presets()
	local lines = {}
	for _, p in ipairs(state.presets) do
		if type(p.code) == "string" and p.code ~= "" then
			lines[#lines + 1] = p.code
		end
	end
	local joined_nl = table.concat(lines, "\n")
	if io and type(io.open) == "function" then
		local f = io.open("invoker_pro_presets.txt", "w")
		if f then
			f:write(joined_nl .. (joined_nl ~= "" and "\n" or ""))
			f:close()
		end
	end
	if type(db) == "userdata" or type(db) == "table" then
		db[K.DB_KEY .. "_presets"] = joined_nl
	end
	if ui.presets_backup then
		ui.presets_backup:Set(table.concat(lines, ";"))
	end
end

function H.load_presets()
	if state.presets_loaded then return end
	state.presets_loaded = true
	state.presets = {}
	local sources = {}
	if io and type(io.open) == "function" then
		local f = io.open("invoker_pro_presets.txt", "r")
		if f then
			local raw = f:read("*a")
			f:close()
			if type(raw) == "string" and raw ~= "" then
				sources[#sources + 1] = raw
			end
		end
	end
	if ui.presets_backup then
		local braw = ui.presets_backup:Get()
		if type(braw) == "string" and braw ~= "" then
			sources[#sources + 1] = braw
		end
	end
	if type(db) == "userdata" or type(db) == "table" then
		local draw = db[K.DB_KEY .. "_presets"]
		if type(draw) == "string" and draw ~= "" then
			sources[#sources + 1] = draw
		end
	end
	local seen = {}
	for _, src in ipairs(sources) do
		for token in src:gmatch("IVP1:[%w%%_%-]+:[%w%.~_]+:[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]") do
			local parsed, nm = H.decode_share_code(token)
			if parsed and nm then
				local lk = nm:lower()
				if not seen[lk] then
					seen[lk] = true
					state.presets[#state.presets + 1] = { name = nm, code = token }
				end
			end
		end
	end
	local std_slots = {}
	for i = 1, K.MAX_SLOTS do
		local def = K.DEFAULT_SLOTS[i]
		std_slots[i] = {
			timed = def and def.timed ~= false or true,
			smart_items = def and def.smart_items ~= false or true,
			speed = 0,
			actions = def and H.copy_list(def.actions) or {},
		}
	end
	local std_code = H.encode_share_code(std_slots, "Standard")
	local std_updated = false
	for _, p in ipairs(state.presets) do
		if p.name:lower() == "standard" then
			p.name = "Standard"
			p.code = std_code
			std_updated = true
			break
		end
	end
	if not std_updated then
		table.insert(state.presets, 1, { name = "Standard", code = std_code })
	end
	if #state.presets > 0 then
		H.save_presets()
	end
	H.refresh_preset_dropdown(nil)
end

function H.upsert_preset(name, slots_tbl)
	H.load_presets()
	local clean = type(name) == "string" and name:gsub("[:|=%c]", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "") or ""
	if clean == "" then
		clean = "Config " .. tostring(#state.presets + 1)
	end
	local code = H.encode_share_code(slots_tbl, clean)
	local decoded_tbl, real_name = H.decode_share_code(code)
	local final_name = real_name or clean
	local lk = final_name:lower()
	local updated = false
	for _, p in ipairs(state.presets) do
		if p.name:lower() == lk then
			p.name = final_name
			p.code = code
			updated = true
			break
		end
	end
	if not updated then
		state.presets[#state.presets + 1] = { name = final_name, code = code }
	end
	H.save_presets()
	H.refresh_preset_dropdown(final_name)
	return final_name, code, decoded_tbl ~= nil
end

ui.cfg_save:SetCallback(function()
	H.load_store()
	H.load_presets()
	local nm, code = H.upsert_preset(ui.cfg_name:Get(), state.slots)
	ui.cfg_name:Set(nm)
	ui.cfg_code:Set(code)
	if ui.cfg_code:Get() ~= code then
		H.set_cfg_status(L("ivp_cfg_st_trunc"))
	else
		H.set_cfg_status(L("ivp_cfg_st_saved") .. ": " .. nm)
	end
end)

ui.cfg_rename:SetCallback(function()
	H.load_presets()
	if #state.presets == 0 then
		H.set_cfg_status(L("ivp_cfg_st_empty"))
		return
	end
	local idx = (ui.cfg_preset:Get() or 0) + 1
	local pr = state.presets[idx]
	if not pr then
		H.set_cfg_status(L("ivp_cfg_st_empty"))
		return
	end
	if pr.name:lower() == "standard" then
		H.set_cfg_status(L("ivp_cfg_st_builtin_ren"))
		return
	end
	local raw_name = ui.cfg_name:Get()
	local clean = type(raw_name) == "string" and raw_name:gsub("[:|=%c]", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "") or ""
	if clean == "" then
		H.set_cfg_status(L("ivp_cfg_st_name_empty"))
		return
	end
	local parsed = H.decode_share_code(pr.code)
	if not parsed then
		H.set_cfg_status(L("ivp_cfg_st_invalid"))
		return
	end
	local new_code = H.encode_share_code(parsed, clean)
	local _, final_name = H.decode_share_code(new_code)
	final_name = final_name or clean
	local lk = final_name:lower()
	if lk == "standard" then
		H.set_cfg_status(L("ivp_cfg_st_name_exists"))
		return
	end
	for i, other in ipairs(state.presets) do
		if i ~= idx and other.name:lower() == lk then
			H.set_cfg_status(L("ivp_cfg_st_name_exists"))
			return
		end
	end
	pr.name = final_name
	pr.code = new_code
	H.save_presets()
	H.refresh_preset_dropdown(final_name)
	ui.cfg_name:Set(final_name)
	ui.cfg_code:Set(new_code)
	H.set_cfg_status(L("ivp_cfg_st_renamed") .. ": " .. final_name)
end)

ui.cfg_load:SetCallback(function()
	H.load_store()
	H.load_presets()
	if #state.presets == 0 then
		H.set_cfg_status(L("ivp_cfg_st_empty"))
		return
	end
	local idx = (ui.cfg_preset:Get() or 0) + 1
	local pr = state.presets[idx]
	if not pr then
		H.set_cfg_status(L("ivp_cfg_st_empty"))
		return
	end
	local parsed = H.decode_share_code(pr.code)
	if not parsed then
		H.set_cfg_status(L("ivp_cfg_st_invalid"))
		return
	end
	for i = 1, K.MAX_SLOTS do
		state.slots[i] = parsed[i]
	end
	state.slots_customized = true
	H.save_store()
	ui.cfg_name:Set(pr.name)
	ui.cfg_code:Set(pr.code)
	H.set_cfg_status(L("ivp_cfg_st_loaded") .. ": " .. pr.name)
end)

ui.cfg_delete:SetCallback(function()
	H.load_presets()
	if #state.presets == 0 then
		H.set_cfg_status(L("ivp_cfg_st_empty"))
		return
	end
	local idx = (ui.cfg_preset:Get() or 0) + 1
	local removed = table.remove(state.presets, idx)
	H.save_presets()
	H.refresh_preset_dropdown(nil)
	if removed then
		H.set_cfg_status(L("ivp_cfg_st_deleted") .. ": " .. removed.name)
	end
end)

ui.cfg_export:SetCallback(function()
	H.load_store()
	H.load_presets()
	local nm = ui.cfg_name:Get()
	if type(nm) ~= "string" or nm:match("^%s*$") then
		if #state.presets > 0 then
			local idx = (ui.cfg_preset:Get() or 0) + 1
			local pr = state.presets[idx]
			if pr then nm = pr.name end
		end
	end
	if type(nm) ~= "string" or nm:match("^%s*$") then
		nm = "Invoker"
	end
	local code = H.encode_share_code(state.slots, nm)
	ui.cfg_code:Set(code)
	if ui.cfg_code:Get() ~= code then
		H.set_cfg_status(L("ivp_cfg_st_trunc"))
	else
		H.set_cfg_status(L("ivp_cfg_st_exported"))
	end
end)

ui.cfg_import:SetCallback(function()
	H.load_store()
	H.load_presets()
	local parsed, parsed_name = H.decode_share_code(ui.cfg_code:Get())
	if not parsed then
		H.set_cfg_status(L("ivp_cfg_st_invalid"))
		return
	end
	for i = 1, K.MAX_SLOTS do
		state.slots[i] = parsed[i]
	end
	state.slots_customized = true
	H.save_store()
	local nm = H.upsert_preset(parsed_name or "Imported", state.slots)
	ui.cfg_name:Set(nm)
	local cnt = 0
	for i = 1, K.MAX_SLOTS do
		if state.slots[i] and state.slots[i].actions and #state.slots[i].actions > 0 then
			cnt = cnt + 1
		end
	end
	H.set_cfg_status(L("ivp_cfg_st_imported") .. ": " .. nm .. " (" .. tostring(cnt) .. ")")
end)

function H.set_fcfg_status(text)
	if ui.fcfg_status then
		local s = tostring(text or "")
		ui.fcfg_status:ForceLocalization(s)
		ui.fcfg_status:Name(s)
	end
end

function H.refresh_full_preset_dropdown(sel_name)
	if not ui.fcfg_preset then return end
	if #state.full_presets == 0 then
		ui.fcfg_preset:Update({ "ivp_fcfg_empty" }, 0)
		return
	end
	local names = {}
	local sel_idx = nil
	local target_key = type(sel_name) == "string" and sel_name:lower() or nil
	for i, p in ipairs(state.full_presets) do
		names[i] = p.name
		if target_key and p.name:lower() == target_key then
			sel_idx = i - 1
		end
	end
	if sel_idx == nil then
		sel_idx = H.clamp(ui.fcfg_preset:Get() or 0, 0, #names - 1)
	end
	ui.fcfg_preset:Update(names, sel_idx)
end

function H.save_full_presets()
	local lines = {}
	for _, p in ipairs(state.full_presets) do
		if not p.builtin and type(p.code) == "string" and p.code ~= "" then
			lines[#lines + 1] = p.code
		end
	end
	local joined_nl = table.concat(lines, "\n")
	if io and type(io.open) == "function" then
		local f = io.open("invoker_pro_full_presets.txt", "w")
		if f then
			f:write(joined_nl .. (joined_nl ~= "" and "\n" or ""))
			f:close()
		end
	end
	if type(db) == "userdata" or type(db) == "table" then
		db[K.DB_KEY .. "_fpresets"] = joined_nl
	end
	if ui.fpresets_backup then
		ui.fpresets_backup:Set(table.concat(lines, ";"))
	end
end

function H.load_full_presets()
	if state.full_presets_loaded then return end
	state.full_presets_loaded = true
	state.full_presets = {}
	local sources = {}
	if io and type(io.open) == "function" then
		local f = io.open("invoker_pro_full_presets.txt", "r")
		if f then
			local raw = f:read("*a")
			f:close()
			if type(raw) == "string" and raw ~= "" then
				sources[#sources + 1] = raw
			end
		end
	end
	if ui.fpresets_backup then
		local braw = ui.fpresets_backup:Get()
		if type(braw) == "string" and braw ~= "" then
			sources[#sources + 1] = braw
		end
	end
	if type(db) == "userdata" or type(db) == "table" then
		local draw = db[K.DB_KEY .. "_fpresets"]
		if type(draw) == "string" and draw ~= "" then
			sources[#sources + 1] = draw
		end
	end
	for _, bp in ipairs(K.BUILTIN_FULL_PROFILES) do
		state.full_presets[#state.full_presets + 1] = {
			name = bp.name,
			code = H.encode_full_code(bp.name, bp.vals, nil),
			builtin = true,
		}
	end
	local seen = {}
	for k in pairs(K.BUILTIN_FULL_NAMES) do
		seen[k] = true
	end
	for _, src in ipairs(sources) do
		for token in src:gmatch("IVP2:[%w%%_%-]+:[%w%._,~&=%-]*:[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]") do
			local parsed = H.decode_full_code(token)
			if parsed and parsed.name then
				local lk = parsed.name:lower()
				if not seen[lk] then
					seen[lk] = true
					state.full_presets[#state.full_presets + 1] = { name = parsed.name, code = token }
				end
			end
		end
	end
	local has_db = (type(db) == "userdata" or type(db) == "table")
	local bak_done = has_db and db[K.DB_KEY .. "_fcfg_bak"] == true
	if has_db and not bak_done then
		db[K.DB_KEY .. "_fcfg_bak"] = true
		if not seen["my backup"] then
			local cur_body = H.encode_full_settings(nil, nil)
			if cur_body ~= "" or state.slots_customized then
				local bak_code = H.encode_full_code("My Backup", nil, state.slots_customized and state.slots or nil)
				table.insert(state.full_presets, #K.BUILTIN_FULL_PROFILES + 1, { name = "My Backup", code = bak_code })
				H.save_full_presets()
			end
		end
	end
	H.refresh_full_preset_dropdown(nil)
end

function H.upsert_full_preset(name, include_slots)
	H.load_full_presets()
	local clean = type(name) == "string" and name:gsub("[:|=%c&]", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "") or ""
	if clean == "" then
		clean = "Profile " .. tostring(math.max(1, #state.full_presets - #K.BUILTIN_FULL_PROFILES + 1))
	end
	if K.BUILTIN_FULL_NAMES[clean:lower()] then
		clean = clean .. " Custom"
	end
	local slots_arg = include_slots and state.slots or nil
	local code = H.encode_full_code(clean, nil, slots_arg)
	local parsed = H.decode_full_code(code)
	local final_name = parsed and parsed.name or clean
	local lk = final_name:lower()
	local updated = false
	for _, p in ipairs(state.full_presets) do
		if not p.builtin and p.name:lower() == lk then
			p.name = final_name
			p.code = code
			updated = true
			break
		end
	end
	if not updated then
		state.full_presets[#state.full_presets + 1] = { name = final_name, code = code }
	end
	H.save_full_presets()
	H.refresh_full_preset_dropdown(final_name)
	return final_name, code, parsed ~= nil
end

function H.write_full_export_file(code)
	if io and type(io.open) == "function" then
		local f = io.open("invoker_pro_full_export.txt", "w")
		if f then
			local ok_w = f:write(code .. "\n")
			local ok_f = f:flush()
			local ok_c = f:close()
			return ok_w ~= nil and ok_f ~= false and ok_c ~= false
		end
	end
	return false
end

function H.read_full_export_file()
	if io and type(io.open) == "function" then
		local f = io.open("invoker_pro_full_export.txt", "r")
		if f then
			local raw = f:read("*a")
			f:close()
			return raw
		end
	end
	return nil
end

ui.fcfg_save:SetCallback(function()
	H.load_store()
	H.load_full_presets()
	local inc = ui.fcfg_include_slots and ui.fcfg_include_slots:Get() == true
	local nm, code = H.upsert_full_preset(ui.fcfg_name:Get(), inc)
	ui.fcfg_name:Set(nm)
	ui.fcfg_code:Set(code)
	if ui.fcfg_code:Get() ~= code then
		H.write_full_export_file(code)
		H.set_fcfg_status(L("ivp_fcfg_st_file_export"))
	else
		H.set_fcfg_status(L("ivp_fcfg_st_saved") .. ": " .. nm)
	end
end)

ui.fcfg_rename:SetCallback(function()
	H.load_full_presets()
	if #state.full_presets == 0 then
		H.set_fcfg_status(L("ivp_fcfg_st_empty"))
		return
	end
	local idx = (ui.fcfg_preset:Get() or 0) + 1
	local pr = state.full_presets[idx]
	if not pr then
		H.set_fcfg_status(L("ivp_fcfg_st_empty"))
		return
	end
	if pr.builtin or K.BUILTIN_FULL_NAMES[pr.name:lower()] then
		H.set_fcfg_status(L("ivp_fcfg_st_builtin_ren"))
		return
	end
	local raw_name = ui.fcfg_name:Get()
	local clean = type(raw_name) == "string" and raw_name:gsub("[:|=%c&]", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "") or ""
	if clean == "" then
		H.set_fcfg_status(L("ivp_fcfg_st_name_empty"))
		return
	end
	local parsed = H.decode_full_code(pr.code)
	if not parsed then
		H.set_fcfg_status(L("ivp_fcfg_st_invalid"))
		return
	end
	local _, data_part = pr.code:match("IVP2:([%w%%_%-]+):([%w%._,~&=%-]*):([0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f])")
	if data_part == nil then
		H.set_fcfg_status(L("ivp_fcfg_st_invalid"))
		return
	end
	local enc_name = H.encode_cfg_name(clean)
	local final_name = H.decode_cfg_name(enc_name)
	local lk = final_name:lower()
	if K.BUILTIN_FULL_NAMES[lk] then
		H.set_fcfg_status(L("ivp_fcfg_st_name_exists"))
		return
	end
	for i, other in ipairs(state.full_presets) do
		if i ~= idx and other.name:lower() == lk then
			H.set_fcfg_status(L("ivp_fcfg_st_name_exists"))
			return
		end
	end
	local body = "IVP2:" .. enc_name .. ":" .. data_part
	local new_code = body .. ":" .. H.code_checksum(body)
	pr.name = final_name
	pr.code = new_code
	H.save_full_presets()
	H.refresh_full_preset_dropdown(final_name)
	ui.fcfg_name:Set(final_name)
	ui.fcfg_code:Set(new_code)
	H.set_fcfg_status(L("ivp_fcfg_st_renamed") .. ": " .. final_name)
end)

ui.fcfg_load:SetCallback(function()
	H.load_store()
	H.load_full_presets()
	if #state.full_presets == 0 then
		H.set_fcfg_status(L("ivp_fcfg_st_empty"))
		return
	end
	local idx = (ui.fcfg_preset:Get() or 0) + 1
	local pr = state.full_presets[idx]
	if not pr then
		H.set_fcfg_status(L("ivp_fcfg_st_empty"))
		return
	end
	local parsed = H.decode_full_code(pr.code)
	if not parsed then
		H.set_fcfg_status(L("ivp_fcfg_st_invalid"))
		return
	end
	local inc = (not pr.builtin) and ui.fcfg_include_slots and ui.fcfg_include_slots:Get() == true
	H.apply_full_config(parsed, inc)
	ui.fcfg_name:Set(pr.builtin and "" or pr.name)
	ui.fcfg_code:Set(pr.code)
	H.set_fcfg_status(L("ivp_fcfg_st_loaded") .. ": " .. pr.name)
end)

ui.fcfg_delete:SetCallback(function()
	H.load_full_presets()
	if #state.full_presets == 0 then
		H.set_fcfg_status(L("ivp_fcfg_st_empty"))
		return
	end
	local idx = (ui.fcfg_preset:Get() or 0) + 1
	local target = state.full_presets[idx]
	if not target then
		H.set_fcfg_status(L("ivp_fcfg_st_empty"))
		return
	end
	if target.builtin or K.BUILTIN_FULL_NAMES[target.name:lower()] then
		H.set_fcfg_status(L("ivp_fcfg_st_builtin_del"))
		return
	end
	table.remove(state.full_presets, idx)
	H.save_full_presets()
	H.refresh_full_preset_dropdown(nil)
	H.set_fcfg_status(L("ivp_fcfg_st_deleted") .. ": " .. target.name)
end)

ui.fcfg_export:SetCallback(function()
	H.load_store()
	H.load_full_presets()
	local nm = ui.fcfg_name:Get()
	if type(nm) ~= "string" or nm:match("^%s*$") then
		if #state.full_presets > 0 then
			local idx = (ui.fcfg_preset:Get() or 0) + 1
			local pr = state.full_presets[idx]
			if pr and not pr.builtin then nm = pr.name end
		end
	end
	if type(nm) ~= "string" or nm:match("^%s*$") then
		nm = "Invoker"
	end
	local inc = ui.fcfg_include_slots and ui.fcfg_include_slots:Get() == true
	local code = H.encode_full_code(nm, nil, inc and state.slots or nil)
	ui.fcfg_code:Set(code)
	if ui.fcfg_code:Get() ~= code then
		H.write_full_export_file(code)
		H.set_fcfg_status(L("ivp_fcfg_st_file_export"))
	else
		H.set_fcfg_status(L("ivp_fcfg_st_exported"))
	end
end)

ui.fcfg_import:SetCallback(function()
	H.load_store()
	H.load_full_presets()
	local raw = ui.fcfg_code:Get()
	if type(raw) ~= "string" or not raw:find("IVP2:", 1, true) then
		local fraw = H.read_full_export_file()
		if type(fraw) == "string" and fraw:find("IVP2:", 1, true) then
			raw = fraw
		end
	end
	local parsed = H.decode_full_code(raw)
	if not parsed then
		H.set_fcfg_status(L("ivp_fcfg_st_invalid"))
		return
	end
	local inc = ui.fcfg_include_slots and ui.fcfg_include_slots:Get() == true
	H.apply_full_config(parsed, inc and parsed.slots ~= nil)
	local clean = parsed.name or "Imported"
	if K.BUILTIN_FULL_NAMES[clean:lower()] then
		clean = clean .. " Custom"
	end
	local code = H.encode_full_code(clean, nil, (inc and parsed.slots ~= nil) and state.slots or nil)
	local exists = false
	for _, p in ipairs(state.full_presets) do
		if not p.builtin and p.name:lower() == clean:lower() then
			p.name = clean
			p.code = code
			exists = true
			break
		end
	end
	if not exists then
		state.full_presets[#state.full_presets + 1] = { name = clean, code = code }
	end
	H.save_full_presets()
	H.refresh_full_preset_dropdown(clean)
	ui.fcfg_name:Set(clean)
	H.set_fcfg_status(L("ivp_fcfg_st_imported") .. ": " .. clean)
end)

function H.is_target_eligible(u, me)
	if not u or not Entity.IsNPC(u) or not Entity.IsAlive(u) or Entity.IsDormant(u) then return false end
	if me and Entity.IsSameTeam(u, me) then return false end
	if NPC.IsWaitingToSpawn(u) then return false end
	local un = NPC.GetUnitName(u)
	if un == "npc_dota_lone_druid_bear" then
		return ui.target_works_on:Get("Spirit Bear")
	end
	if not Entity.IsHero(u) then return false end
	if NPC.IsMeepoClone(u) or NPC.HasModifier(u, "modifier_arc_warden_tempest_double") then
		return ui.target_works_on:Get("Clones")
	end
	if NPC.IsIllusion(u) then
		return ui.target_works_on:Get("Illusions")
	end
	return true
end

function H.is_hero_channelling(me)
	if NPC.IsChannellingAbility(me) or NPC.GetChannellingAbility(me) ~= nil then
		return true
	end
	if NPC.HasModifier(me, "modifier_teleporting") then
		return true
	end
	for slot = 0, 5 do
		local it = NPC.GetItemByIndex(me, slot)
		if it and Ability.IsChannelling(it) then
			return true
		end
	end
	local tp = NPC.GetItemByIndex(me, 16)
	if tp and Ability.IsChannelling(tp) then
		return true
	end
	return false
end

function H.orb_levels(me)
	local q = NPC.GetAbility(me, K.ORBS.Q)
	local w = NPC.GetAbility(me, K.ORBS.W)
	local e = NPC.GetAbility(me, K.ORBS.E)
	return {
		Q = q and Ability.GetLevel(q) or 0,
		W = w and Ability.GetLevel(w) or 0,
		E = e and Ability.GetLevel(e) or 0,
	}
end

function H.recipe_learned(recipe, levels)
	if not recipe then return false end
	for _, orb in ipairs(recipe) do
		if (levels[orb] or 0) <= 0 then return false end
	end
	return true
end

function H.active_orbs(me)
	local list = {}
	local mods = NPC.GetModifiers(me) or {}
	for _, m in ipairs(mods) do
		local mn = Modifier.GetName(m)
		if mn == K.ORB_MODS.Q then list[#list + 1] = "Q"
		elseif mn == K.ORB_MODS.W then list[#list + 1] = "W"
		elseif mn == K.ORB_MODS.E then list[#list + 1] = "E" end
	end
	return list
end

function H.slot_names(me)
	local d = NPC.GetAbilityByIndex(me, 3)
	local f = NPC.GetAbilityByIndex(me, 4)
	return d and Ability.GetName(d) or nil, f and Ability.GetName(f) or nil
end

function H.is_invoked(me, ability_name)
	local d, f = H.slot_names(me)
	if d == ability_name then return true, 3 end
	if f == ability_name then return true, 4 end
	return false, nil
end

function H.has_scepter(me)
	if not me or not NPC.HasScepter(me) then return false end
	local upg = NPC.GetScepterUpgradeID(me)
	if upg == 3 then return true end
	if upg == 1 or upg == 2 then return false end
	local ss = NPC.GetAbility(me, "invoker_sun_strike")
	return ss ~= nil and Ability.GetLevelSpecialValueFor(ss, "cataclysm_count") > 0
end

function H.has_quas_scepter(me)
	if not me or not NPC.HasScepter(me) then return false end
	local iw = NPC.GetAbility(me, "invoker_ice_wall")
	if iw then
		local beh = Ability.GetBehavior(iw)
		if beh and (beh & Enum.AbilityBehavior.DOTA_ABILITY_BEHAVIOR_VECTOR_TARGETING) ~= 0 then
			return true
		end
		if (Ability.GetLevelSpecialValueFor(iw, "vector_cast_range") or 0) > 0 then
			return true
		end
	end
	return NPC.GetScepterUpgradeID(me) == 1
end

function H.scepter_wall_state(me, target, tr, now)
	if not H.has_quas_scepter(me) or not target or not tr then return nil, 0 end
	if tr.dormant or tr.invuln or tr.out_of_game or tr.rooted then return nil, 0 end
	local ab_sw = state.active_blast
	local blast_sw = (tr.blast_kb_end or 0) > now + 0.20 or (ab_sw ~= nil and ab_sw.target == target and (ab_sw.end_at or 0) > now + 0.35)
	if (tr.cyclone_end or 0) > now or (tr.non_cs_cc_end or 0) > now + 1.15 or blast_sw then return nil, 0 end
	local tp = H.target_pos(target, tr)
	if not tp then return nil, 0 end
	local sw = state.active_scepter_wall
	local has_sw = sw ~= nil and sw.pos ~= nil and now < (sw.end_at or 0)
	local on_forming = false
	local on_active = false
	if has_sw then
		local dx = tp.x - sw.pos.x
		local dy = tp.y - sw.pos.y
		if (sw.dir_x and sw.dir_y) and (sw.dir_x ~= 0 or sw.dir_y ~= 0) then
			local along = dx * sw.dir_x + dy * sw.dir_y
			local perp = math.abs(-dx * sw.dir_y + dy * sw.dir_x)
			on_forming = (perp <= 235 and math.abs(along) <= 680)
			on_active = (perp <= 220 and math.abs(along) <= 650)
		else
			local d = H.dist2d(tp, sw.pos)
			on_forming = d <= 680
			on_active = d <= 650
		end
	elseif tr.ice_walled and (tr.ms or 400) <= 250 then
		on_active = true
	end
	if tr.ice_walled and on_active then
		local wall_el = now - (tr.ice_wall_since or now)
		if wall_el <= 2.65 then
			return "slowing", math.max(0.10, 2.55 - wall_el)
		end
	end
	if has_sw and now < (sw.erupt_at or 0) + 0.30 and on_forming then
		return "forming", math.max(0.15, (sw.erupt_at + 0.25) - now)
	end
	return nil, 0
end

function H.status_resist_factor(unit)
	if not unit or not Entity.IsNPC(unit) then return 1 end
	local sr = NPC.GetModifierProperty(unit, Enum.ModifierFunction.MODIFIER_PROPERTY_STATUS_RESISTANCE) or 0
	local sr_st = NPC.GetModifierProperty(unit, Enum.ModifierFunction.MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING) or 0
	return H.clamp((1 - sr / 100) * (1 - sr_st / 100), 0.15, 1.25)
end

function H.tornado_lift_duration(me, target)
	local ql = H.clamp((state.orb_lv and state.orb_lv.Q) or 1, 1, 9)
	local base = K.SPELLS.tornado.lift[ql] or (1.0 + 0.2 * ql)
	if target then
		return base * H.status_resist_factor(target)
	end
	return base
end

function H.blast_travel_time(dist)
	return 0.05 + math.max(0, (dist or 0) - 175) / 1100
end

function H.blast_knockback_dur(me)
	local ab = me and NPC.GetAbility(me, "invoker_deafening_blast") or nil
	if ab then
		local d = Ability.GetLevelSpecialValueFor(ab, "knockback_duration")
		if d and d > 0.2 then return d end
	end
	local ql = H.clamp((state.orb_lv and state.orb_lv.Q) or 1, 1, 9)
	return 1.0 + 0.1 * ql
end

function H.blast_dist_between(eff_dur, t_from, t_to)
	if not eff_dur or eff_dur <= 0.02 then return 0 end
	local a = H.clamp(t_from or 0, 0, eff_dur)
	local b = H.clamp(t_to or eff_dur, a, eff_dur)
	if b <= a + 0.001 then return 0 end
	local split = eff_dur / 3
	local v0 = 185
	local k = 0.6734
	local dist = 0
	if a < split then
		local lin_end = math.min(b, split)
		dist = dist + v0 * (lin_end - a)
	end
	if b > split then
		local exp_a = math.max(a, split) - split
		local exp_b = b - split
		dist = dist + (v0 / k) * (math.exp(-k * exp_a) - math.exp(-k * exp_b))
	end
	return dist
end

function H.get_alive_structures(now)
	if not state.struct_cache or not state.struct_cache_at or state.struct_cache_at < 0 or (now - state.struct_cache_at) >= 2.0 or now < state.struct_cache_at then
		local out = {}
		local sflags = Enum.UnitTypeFlags.TYPE_STRUCTURE | Enum.UnitTypeFlags.TYPE_TOWER | Enum.UnitTypeFlags.TYPE_FORT | Enum.UnitTypeFlags.TYPE_BARRACKS
		for _, u in ipairs(NPCs.GetAll(sflags) or {}) do
			if Entity.IsAlive(u) and not NPC.HasState(u, Enum.ModifierState.MODIFIER_STATE_NO_UNIT_COLLISION) then
				local p = Entity.GetAbsOrigin(u)
				if p then
					local r = (NPC.GetPaddedCollisionRadius and NPC.GetPaddedCollisionRadius(u)) or (NPC.GetHullRadius and NPC.GetHullRadius(u)) or 110
					if r < 64 then r = 64 end
					out[#out + 1] = { ent = u, x = p.x, y = p.y, r = r }
				end
			end
		end
		state.struct_cache = out
		state.struct_cache_at = now
	end
	return state.struct_cache
end

function H.pos_hits_structure(x, y, structs, pad)
	if not structs then return false, nil end
	local p = pad or 26
	for _, s in ipairs(structs) do
		if s.ent and Entity.IsNPC(s.ent) and Entity.IsAlive(s.ent) then
			local dx = x - s.x
			local dy = y - s.y
			local rr = s.r + p
			if (dx * dx + dy * dy) <= (rr * rr) then
				return true, s
			end
		end
	end
	return false, nil
end

function H.segment_hits_structure(from_pos, to_pos, now, pad)
	if not from_pos or not to_pos then return false, nil end
	local dx, dy = to_pos.x - from_pos.x, to_pos.y - from_pos.y
	local len2 = dx * dx + dy * dy
	if len2 <= 1 then return false, nil end
	local p = pad or 26
	local structs = H.get_alive_structures(now)
	for _, s in ipairs(structs) do
		if s.ent and Entity.IsNPC(s.ent) and Entity.IsAlive(s.ent) then
			local t = H.clamp(((s.x - from_pos.x) * dx + (s.y - from_pos.y) * dy) / len2, 0, 1)
			local cx = from_pos.x + dx * t
			local cy = from_pos.y + dy * t
			local rx, ry = cx - s.x, cy - s.y
			local rr = s.r + p
			if (rx * rx + ry * ry) <= (rr * rr) then
				local fx0, fy0 = from_pos.x - s.x, from_pos.y - s.y
				if not (t <= 0.01 and (fx0 * fx0 + fy0 * fy0) <= (rr * rr)) then
					return true, s
				end
			end
		end
	end
	return false, nil
end

function H.walk_gridnav_path(from_pos, to_pos, target_dist, target_hero, structs, pad)
	if not from_pos or not to_pos then return nil end
	if not GridNav or type(GridNav.BuildPath) ~= "function" or type(GridNav.CreateNpcMap) ~= "function" or type(GridNav.ReleaseNpcMap) ~= "function" then
		return nil
	end
	local excl = target_hero and { target_hero } or nil
	local npc_map = GridNav.CreateNpcMap(excl, true)
	if not npc_map then return nil end
	local path = GridNav.BuildPath(from_pos, to_pos, false, npc_map)
	GridNav.ReleaseNpcMap(npc_map)
	if type(path) ~= "table" or #path < 2 then
		return nil
	end
	local goal_d = math.max(1, target_dist or H.dist2d(from_pos, to_pos))
	local acc = 0
	local pt = nil
	for i = 2, #path do
		local a, b = path[i - 1], path[i]
		local seg_dx, seg_dy = b.x - a.x, b.y - a.y
		local seg_l = math.sqrt(seg_dx * seg_dx + seg_dy * seg_dy)
		if seg_l > 0.1 then
			if acc + seg_l >= goal_d then
				local f = (goal_d - acc) / seg_l
				pt = Vector(a.x + seg_dx * f, a.y + seg_dy * f, from_pos.z)
				break
			end
			acc = acc + seg_l
			pt = b
		end
	end
	if not pt then return nil end
	local pz = H.ground_z(pt.x, pt.y, from_pos.z)
	pt = Vector(pt.x, pt.y, pz)
	if GridNav.IsTraversable and not GridNav.IsTraversable(pt) then
		return nil
	end
	if H.pos_hits_structure(pt.x, pt.y, structs, pad) then
		return nil
	end
	local onx, ony, ol = H.norm2d(to_pos.x - from_pos.x, to_pos.y - from_pos.y)
	local pnx, pny, pl = H.norm2d(pt.x - from_pos.x, pt.y - from_pos.y)
	if ol > 1 and pl > 1 and (onx * pnx + ony * pny) < 0.57 then
		return nil
	end
	return pt
end

function H.clamp_traversable(from_pos, to_pos, target_hero, allow_detour)
	if not from_pos or not to_pos then return to_pos end
	if not GridNav or type(GridNav.IsTraversable) ~= "function" then return to_pos end
	local dx, dy = to_pos.x - from_pos.x, to_pos.y - from_pos.y
	local dist = math.sqrt(dx * dx + dy * dy)
	if dist <= 1 then return to_pos end
	local fz = from_pos.z or H.ground_z(from_pos.x, from_pos.y, 128)
	local last_ok = Vector(from_pos.x, from_pos.y, fz)
	local prev_z = fz
	local blocked = false
	local structs = H.get_alive_structures(GameRules.GetGameTime())
	local pad = 26
	local function pt_clear(x, y, ref_z)
		local pz = H.ground_z(x, y, ref_z)
		local pt = Vector(x, y, pz)
		if math.abs(pz - ref_z) > 72 then return nil, ref_z end
		if not GridNav.IsTraversable(pt) then return nil, ref_z end
		if H.pos_hits_structure(x, y, structs, pad) then return nil, ref_z end
		if Trees and Trees.InRadius then
			local trs = Trees.InRadius(pt, 34, true)
			if type(trs) == "table" and #trs > 0 then return nil, ref_z end
		end
		if TempTrees and TempTrees.InRadius then
			local ttrs = TempTrees.InRadius(pt, 34)
			if type(ttrs) == "table" and #ttrs > 0 then return nil, ref_z end
		end
		return pt, pz
	end
	local steps = H.clamp(math.ceil(dist / 44), 4, 24)
	for i = 1, steps do
		local frac = i / steps
		local pt, pz = pt_clear(from_pos.x + dx * frac, from_pos.y + dy * frac, prev_z)
		if pt then
			last_ok = pt
			prev_z = pz
		else
			blocked = true
			break
		end
	end
	if not blocked then
		return last_ok
	end
	if allow_detour ~= false and dist >= 70 and dist <= 1100 then
		local detour = H.walk_gridnav_path(from_pos, to_pos, dist, target_hero, structs, pad)
		if detour then
			return detour
		end
	end
	return last_ok
end

function H.emp_drag_speed(me)
	local ab = me and NPC.GetAbility(me, "invoker_emp") or nil
	if not ab then return 0 end
	local spd = Ability.GetLevelSpecialValueFor(ab, "drag_speed") or 0
	return spd > 0 and spd or 0
end

function H.has_emp_shard(me)
	return H.emp_drag_speed(me) > 0
end

function H.apply_emp_pull(pos, tr, start_t, end_t)
	if not pos or not start_t or not end_t or end_t <= start_t + 0.01 then return pos end
	if tr and (tr.immune or tr.invuln) then return pos end
	local emp = state.active_emp
	if not emp or not emp.shard or not emp.pos or (emp.explode_at or 0) <= start_t then return pos end
	local pull_t = math.min(end_t, emp.explode_at) - start_t
	if pull_t <= 0.01 then return pos end
	local ex, ey, de = H.norm2d(emp.pos.x - pos.x, emp.pos.y - pos.y)
	if de > 5 and de <= 675 then
		local step = math.min(de, (emp.drag_speed or 150) * pull_t)
		return Vector(pos.x + ex * step, pos.y + ey * step, pos.z)
	end
	return pos
end

function H.target_pos(u, tr)
	if u and Entity.IsNPC(u) and Entity.IsAlive(u) and not Entity.IsDormant(u) then
		return Entity.GetAbsOrigin(u)
	end
	return tr and (tr.last_seen_pos or tr.pos) or nil
end

function H.is_target_fog_valid(u, me, now)
	if H.is_target_eligible(u, me) then return true end
	local tr = u and state.enemies[u] or nil
	if not tr or not tr.dormant or tr.fog_escaped then return false end
	if not u or not Entity.IsNPC(u) or not Entity.IsAlive(u) or NPC.IsWaitingToSpawn(u) then return false end
	local t_rem = math.max(0, (tr.cyclone_end or 0) - now)
	local d_rem = math.max(0, (tr.disable_end or 0) - now)
	local flight = state.tornado_flight and state.tornado_flight.target == u and state.tornado_flight.expire_at > now
	return t_rem > 0 or d_rem > 0 or flight or ((now - (tr.last_seen_at or 0)) <= ui.fog_combo_time:Get())
end

function H.is_escape_particle(name, is_lower)
	if not name or name == "" then return false end
	local n = is_lower and name or name:lower()
	return n:find("blink") or n:find("teleport_end") or n:find("time_walk")
		or n:find("waveform") or n:find("force_staff") or n:find("ball_lightning")
end

function H.mark_fog_escape(pos, ent)
	if ent and state.enemies[ent] and state.enemies[ent].dormant then
		state.enemies[ent].fog_escaped = true
	end
	if not pos then return end
	for _, tr in pairs(state.enemies) do
		if tr.dormant and tr.last_seen_pos and H.dist2d(tr.last_seen_pos, pos) <= 320 then
			tr.fog_escaped = true
		end
	end
end

function H.tp_cell_clear(pt)
	if GridNav and type(GridNav.IsTraversable) == "function" then
		if not GridNav.IsTraversable(pt, 1, 0x102) then
			return false
		end
	end
	if Trees and type(Trees.InRadius) == "function" and #(Trees.InRadius(pt, 48, true) or {}) > 0 then
		return false
	end
	if TempTrees and type(TempTrees.InRadius) == "function" and #(TempTrees.InRadius(pt, 48) or {}) > 0 then
		return false
	end
	return true
end

function H.snap_tp_clear_space(pos)
	if not pos then return nil end
	local base = H.copy_vec(pos)
	if not GridNav or type(GridNav.IsTraversable) ~= "function" then
		return base
	end
	if H.tp_cell_clear(base) then
		return base
	end
	local best_open, best_open_r, best_open_cnt, best_open_c2 = nil, 9999, -1, 1e18
	local best_any, best_any_r, best_any_c2 = nil, 9999, 1e18
	local first_r = nil
	for r = 24, 480, 24 do
		if first_r and r > first_r + 48 and best_open then
			break
		end
		local steps = (r <= 96) and 16 or 24
		for i = 0, steps - 1 do
			local ang = (i / steps) * math.pi * 2
			local cx = base.x + math.cos(ang) * r
			local cy = base.y + math.sin(ang) * r
			local cand = Vector(cx, cy, H.ground_z(cx, cy, base.z))
			if H.tp_cell_clear(cand) then
				if not first_r then first_r = r end
				local c2 = cx * cx + cy * cy
				if r < best_any_r or (r == best_any_r and c2 < best_any_c2) then
					best_any = cand
					best_any_r = r
					best_any_c2 = c2
				end
				local oc = 0
				if GridNav.IsTraversable(Vector(cx + 28, cy, cand.z), 1, 0x102) then oc = oc + 1 end
				if GridNav.IsTraversable(Vector(cx - 28, cy, cand.z), 1, 0x102) then oc = oc + 1 end
				if GridNav.IsTraversable(Vector(cx, cy + 28, cand.z), 1, 0x102) then oc = oc + 1 end
				if GridNav.IsTraversable(Vector(cx, cy - 28, cand.z), 1, 0x102) then oc = oc + 1 end
				if oc >= 3 then
					if r < best_open_r or (r == best_open_r and (oc > best_open_cnt or (oc == best_open_cnt and c2 < best_open_c2))) then
						best_open = cand
						best_open_r = r
						best_open_cnt = oc
						best_open_c2 = c2
					end
				end
			end
		end
	end
	local chosen = best_open or best_any
	if chosen then
		H.log("tp snap: shifted " .. tostring(math.floor(H.dist2d(base, chosen) + 0.5)) .. "u to clear space")
		return chosen
	end
	return base
end

function H.set_tp_pos(tp_s, pos, do_snap)
	if not tp_s or tp_s.pos or not pos then return end
	if math.abs(pos.x) <= 1 and math.abs(pos.y) <= 1 then return end
	tp_s.pos = do_snap and H.snap_tp_clear_space(pos) or H.copy_vec(pos)
end

function H.is_ss_priority_active(now)
	if now < (state.ss_priority_until or 0) then return true end
	return state.invoke_q ~= nil and state.invoke_q.is_auto_ss == true
end

function H.cyclone_cmd_margin()
	local off = ui.timing_offset:Get() / 1000
	return H.clamp(K.DEFAULT_CMD_DELAY * 0.25, 0.01, 0.05) + off
end

function H.is_ctrl_down()
	return Input.IsKeyDown(Enum.ButtonCode.KEY_LCONTROL) or Input.IsKeyDown(Enum.ButtonCode.KEY_RCONTROL)
end

function H.is_alt_down()
	return Input.IsKeyDown(Enum.ButtonCode.KEY_LALT) or Input.IsKeyDown(Enum.ButtonCode.KEY_RALT)
end

function H.active_combo_speed(slot_id)
	local sid = slot_id
	if sid == nil then
		sid = state.wave and state.wave.slot or state.active_slot
	end
	local sl = (sid and sid > 0) and state.slots[sid] or nil
	local ov = sl and tonumber(sl.speed) or 0
	if ov and ov >= 1 and ov <= 3 then
		return ov - 1
	end
	return ui.combo_speed:Get()
end

function H.combo_speed_profile(slot_id)
	local mode = H.active_combo_speed(slot_id)
	if mode == 2 then
		return {
			mode = 2,
			orb_gap = 0.055,
			inv_gap = 0.075,
			inv_wait = 0.16,
			cast_gap = 0.14,
			cast_timeout = 0.40,
			fast_exec = false,
			blast_cap = 1.35,
			blast_extra = 0.08,
		}
	elseif mode == 1 then
		return {
			mode = 1,
			orb_gap = 0.030,
			inv_gap = 0.045,
			inv_wait = 0.14,
			cast_gap = 0.05,
			cast_timeout = 0.34,
			fast_exec = false,
			blast_cap = 1.25,
			blast_extra = 0.04,
		}
	end
	return {
		mode = 0,
		orb_gap = 0.016,
		inv_gap = 0.022,
		inv_wait = 0.08,
		cast_gap = 0.0,
		cast_timeout = 0.24,
		fast_exec = true,
		blast_cap = 1.15,
		blast_extra = 0.0,
	}
end

function H.is_hud_item_enabled(id, kind)
	local def = K.ITEMS[id]
	if not def then return false end
	if kind == "blink" or id == "blink" then
		return ui.items_enable:Get() and ui.blink_mode:Get() > 0
	elseif kind == "neu_off" then
		return ui.neutrals_enable:Get() and ui.neutral_off:Get(def.menu)
	elseif kind == "neu_def" then
		return ui.neutrals_enable:Get() and ui.neutral_def:Get(def.menu)
	elseif def.neutral then
		return ui.neutrals_enable:Get() and (ui.neutral_off:Get(def.menu) or ui.neutral_def:Get(def.menu))
	elseif kind == "def" or id == "bkb" or id == "lotus" or id == "glimmer" or id == "ghost" or id == "bloodstone" or id == "blade_mail" or id == "manta" or id == "pipe" or id == "crimson" or id == "solar" or id == "mjollnir" then
		return ui.items_enable:Get() and ui.self_items:Get(def.menu)
	end
	return ui.items_enable:Get() and ui.items:Get(def.menu)
end

function H.toggle_hud_item(id, kind)
	local def = K.ITEMS[id]
	if not def then return end
	if kind == "blink" or id == "blink" then
		if not ui.items_enable:Get() or ui.blink_mode:Get() == 0 then
			if not ui.items_enable:Get() then ui.items_enable:Set(true) end
			if ui.blink_mode:Get() == 0 then
				ui.blink_mode:Set(state.last_blink_mode or 1)
			end
		else
			state.last_blink_mode = ui.blink_mode:Get()
			ui.blink_mode:Set(0)
		end
	elseif kind == "neu_off" then
		if not ui.neutrals_enable:Get() then
			ui.neutrals_enable:Set(true)
			ui.neutral_off:Set(def.menu, true)
		else
			local nv = not ui.neutral_off:Get(def.menu)
			ui.neutral_off:Set(def.menu, nv)
		end
	elseif kind == "neu_def" then
		state.owned_neu_def_at = -1
		if not ui.neutrals_enable:Get() then
			ui.neutrals_enable:Set(true)
			ui.neutral_def:Set(def.menu, true)
		else
			local nv = not ui.neutral_def:Get(def.menu)
			ui.neutral_def:Set(def.menu, nv)
		end
	elseif kind == "def" then
		if not ui.items_enable:Get() then
			ui.items_enable:Set(true)
			ui.self_items:Set(def.menu, true)
		else
			local nv = not ui.self_items:Get(def.menu)
			ui.self_items:Set(def.menu, nv)
		end
	else
		if not ui.items_enable:Get() then
			ui.items_enable:Set(true)
			ui.items:Set(def.menu, true)
		else
			local nv = not ui.items:Get(def.menu)
			ui.items:Set(def.menu, nv)
		end
	end
	R.inv_badge_cache_at = -1
	H.log("toggled HUD item " .. tostring(id))
end

function H.dyn_spell_allowed(id)
	for _, entry in ipairs(K.DYN_SPELLS) do
		if entry.id == id then
			return ui.dyn_spells:Get(entry.label)
		end
	end
	return true
end

function H.dyn_spell_can_use(me, id)
	if H.dyn_spell_allowed(id) then return true end
	if not ui.cast_crafted_disabled:Get() or not me then return false end
	if id == "ghost_walk" then return false end
	local def = K.SPELLS[id]
	if not def or not def.ability then return false end
	if id == "cataclysm" then
		if not H.has_scepter(me) or H.dyn_spell_allowed("sun_strike") then return false end
	elseif id == "sun_strike" then
		if H.has_scepter(me) and H.dyn_spell_allowed("cataclysm") then return false end
	end
	return H.is_invoked(me, def.ability)
end

function H.resolve_slot_spell(me, id)
	if id == "cataclysm" and not H.has_scepter(me) then
		local def = K.SPELLS.sun_strike
		if def and NPC.GetAbility(me, def.ability) then
			return "sun_strike", def
		end
		return nil, nil
	end
	return id, K.SPELLS[id] or K.ITEMS[id]
end

function H.get_action_entity(me, id, allow_pair)
	if K.SPELLS[id] then
		local def = K.SPELLS[id]
		if id == "cataclysm" and not H.has_scepter(me) then return nil, def, id end
		return NPC.GetAbility(me, def.ability), def, id
	elseif K.ITEMS[id] then
		local def = K.ITEMS[id]
		for _, nm in ipairs(def.names) do
			local it = NPC.GetItem(me, nm)
			if it and Item.IsItemEnabled(it) then
				return it, def, id
			end
		end
		if allow_pair then
			local pair = K.PAIRED_ITEMS and K.PAIRED_ITEMS[id]
			if pair and pair.priority then
				for _, alt_id in ipairs(pair.priority) do
					if alt_id ~= id then
						local adef = K.ITEMS[alt_id]
						if adef then
							for _, nm in ipairs(adef.names) do
								local it = NPC.GetItem(me, nm)
								if it and Item.IsItemEnabled(it) then
									return it, adef, alt_id
								end
							end
						end
					end
				end
			end
		end
		return nil, def, id
	end
	return nil, nil, id
end

function H.can_cast_action(me, id, ignore_invoked, allow_pair)
	local ent, def = H.get_action_entity(me, id, allow_pair)
	if not ent or not def then return false, nil, def, "missing" end
	local mana = NPC.GetMana(me)
	local levels = state.orb_lv or H.orb_levels(me)
	if K.SPELLS[id] then
		if not H.recipe_learned(def.recipe, levels) then return false, ent, def, "unlearned" end
		local inv = H.is_invoked(me, def.ability)
		if not inv and not ignore_invoked then
			return false, ent, def, "not_invoked"
		end
		if state.cast_guard_cd and (state.cast_guard_cd[ent] or 0) > GameRules.GetGameTime() then return false, ent, def, "cg_cd" end
		if Ability.GetCooldown(ent) > 0.05 then return false, ent, def, "cd" end
		if mana < Ability.GetManaCost(ent) then return false, ent, def, "mana" end
		return true, ent, def, "ok"
	else
		if state.cast_guard_cd and (state.cast_guard_cd[ent] or 0) > GameRules.GetGameTime() then return false, ent, def, "cg_cd" end
		if Item.RequiresCharges(ent) and Item.GetCurrentCharges(ent) <= 0 then
			return false, ent, def, "charges"
		end
		if Ability.GetCooldown(ent) > 0.05 then return false, ent, def, "cd" end
		if mana < Ability.GetManaCost(ent) then return false, ent, def, "mana" end
		if id == "bloodslinger" and Entity.GetHealth(me) <= 120 then return false, ent, def, "hp" end
		if not Ability.IsCastable(ent, mana) then return false, ent, def, "not_castable" end
		return true, ent, def, "ok"
	end
end

function H.spell_cast_range(me, ent, def, id)
	if id == "sun_strike" or id == "cataclysm" then return 99999 end
	local r = ent and Ability.GetCastRange(ent) or 0
	if id == "ice_wall" and H.has_quas_scepter(me) then
		local vr = ent and Ability.GetLevelSpecialValueFor(ent, "vector_cast_range") or 600
		if vr > 0 then r = math.max(r, vr + (NPC.GetCastRangeBonus(me) or 0)) end
	elseif id == "ice_wall" then
		r = 550
	elseif id == "tornado" then
		local wl = H.clamp((state.orb_lv and state.orb_lv.W) or 1, 1, 9)
		r = math.min(1200 + 300 * wl - 80, 3200)
	end
	if r <= 0 then r = def and def.range or 0 end
	return r
end

function H.action_delay(me, id, dist)
	local def = K.SPELLS[id] or K.ITEMS[id]
	if not def then return 0.05 end
	if id == "sun_strike" or id == "cataclysm" then
		local ab = NPC.GetAbility(me, "invoker_sun_strike")
		local d = ab and Ability.GetLevelSpecialValueFor(ab, "delay") or 1.7
		return (d > 0 and d or 1.7) + 0.05
	elseif id == "emp" then
		local ab = NPC.GetAbility(me, "invoker_emp")
		local d = ab and Ability.GetLevelSpecialValueFor(ab, "delay") or 2.9
		return (d > 0 and d or 2.9) + 0.05
	elseif id == "chaos_meteor" then
		local ab = NPC.GetAbility(me, "invoker_chaos_meteor")
		local d = ab and Ability.GetLevelSpecialValueFor(ab, "land_time") or 1.3
		return (d > 0 and d or 1.3) + 0.05
	elseif id == "ice_wall" then
		if H.has_quas_scepter(me) then
			local ab = NPC.GetAbility(me, "invoker_ice_wall")
			local d = ab and Ability.GetLevelSpecialValueFor(ab, "glacier_formation_delay") or 1.3
			return (d > 0 and d or 1.3) + 0.05
		end
		return 0.10
	elseif id == "deafening_blast" then
		return H.blast_travel_time(dist)
	elseif id == "tornado" then
		return 0.05 + (dist or 0) / 1000
	end
	return (def.delay or 0.05) + 0.02
end

function H.cast_order(me, id, target, pos, aim_vec, allow_pair)
	if H.queue_len() >= 4 then return false end
	local player = Players.GetLocal()
	if not player then return false end
	local ent, def = H.get_action_entity(me, id, allow_pair)
	if not ent or not def then return false end
	if id == "cataclysm" then
		Ability.CastTarget(ent, me, false, false, true, "ivp_cast")
		return true
	end
	if id == "ice_wall" and H.has_quas_scepter(me) then
		local mp_w = Entity.GetAbsOrigin(me)
		local start_p = aim_vec and aim_vec.start_pos or nil
		local end_p = aim_vec and aim_vec.end_pos or nil
		if not start_p then
			local base_p = pos or (target and H.target_pos(target, state.enemies[target])) or mp_w
			local vr_w = H.spell_cast_range(me, ent, def, "ice_wall")
			if vr_w > 100 and H.dist2d(mp_w, base_p) > vr_w - 25 then
				local sx_w, sy_w, sd_w = H.norm2d(base_p.x - mp_w.x, base_p.y - mp_w.y)
				if sd_w < 0.001 then
					sx_w, sy_w = H.hero_forward_2d(me)
					if not sx_w then sx_w, sy_w = 1, 0 end
				end
				start_p = Vector(mp_w.x + sx_w * (vr_w - 25), mp_w.y + sy_w * (vr_w - 25), base_p.z)
			else
				start_p = H.copy_vec(base_p)
			end
		end
		if not end_p or H.dist2d(start_p, end_p) < 200 then
			local dx_w, dy_w, dl_w = H.norm2d(start_p.x - mp_w.x, start_p.y - mp_w.y)
			if dl_w < 0.001 then
				dx_w, dy_w = H.hero_forward_2d(me)
				if not dx_w then dx_w, dy_w = 1, 0 end
			end
			local ex_w, ey_w = start_p.x + dx_w * 600, start_p.y + dy_w * 600
			end_p = Vector(ex_w, ey_w, H.ground_z(ex_w, ey_w, start_p.z))
		end
		Player.PrepareUnitOrders(player, Enum.UnitOrder.DOTA_UNIT_ORDER_VECTOR_TARGET_POSITION, nil, end_p, ent, Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY, me, false, true, false, false, "ivp_vec", false)
		Player.PrepareUnitOrders(player, Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_POSITION, nil, start_p, ent, Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY, me, false, true, false, false, "ivp_vec", false)
		return true
	end
	if id == "ice_wall" and not H.has_quas_scepter(me) then
		Ability.CastNoTarget(ent, false, false, true, "ivp_cast")
		return true
	end
	local beh = Ability.GetBehavior(ent)
	if id == "alacrity" then
		local cast_tgt = me
		if target and Entity.IsAlive(target) and Entity.GetTeamNum(target) == Entity.GetTeamNum(me) then
			cast_tgt = target
		end
		Ability.CastTarget(ent, cast_tgt, false, false, false, "ivp_cast")
		return true
	elseif def.target == "self" then
		Ability.CastTarget(ent, me, false, false, false, "ivp_cast")
		return true
	elseif def.target == "none" or (beh & Enum.AbilityBehavior.DOTA_ABILITY_BEHAVIOR_NO_TARGET) ~= 0 then
		Ability.CastNoTarget(ent, false, false, false, "ivp_cast")
		return true
	elseif def.target == "enemy" and ((beh & Enum.AbilityBehavior.DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) ~= 0) then
		if not target then return false end
		Ability.CastTarget(ent, target, false, false, false, "ivp_cast")
		return true
	elseif pos then
		local cast_pos = pos
		if id == "tornado" then
			local mp_t = Entity.GetAbsOrigin(me)
			local cr_raw = (ent and Ability.GetCastRange(ent)) or 2000
			if cr_raw <= 0 then cr_raw = 2000 end
			local cr_cap = 2000 + (NPC.GetCastRangeBonus(me) or 0)
			local max_cast_d = math.max(400, math.min(cr_raw, cr_cap) - 100)
			if mp_t then
				local dx_t, dy_t, d_t = H.norm2d(pos.x - mp_t.x, pos.y - mp_t.y)
				if d_t > max_cast_d then
					local cx_t = mp_t.x + dx_t * max_cast_d
					local cy_t = mp_t.y + dy_t * max_cast_d
					cast_pos = Vector(cx_t, cy_t, H.ground_z(cx_t, cy_t, pos.z))
				end
			end
		end
		Ability.CastPosition(ent, cast_pos, false, false, false, "ivp_cast", false)
		return true, cast_pos
	end
	return false
end

function H.compute_minimal_orbs(current, recipe)
	local need = { Q = 0, W = 0, E = 0 }
	for _, r in ipairs(recipe) do need[r] = need[r] + 1 end
	local match_tail = 0
	for k = 3, 1, -1 do
		if k <= #current then
			local tc = { Q = 0, W = 0, E = 0 }
			local ok = true
			for i = #current - k + 1, #current do
				local o = current[i]
				tc[o] = tc[o] + 1
				if tc[o] > need[o] then ok = false; break end
			end
			if ok then match_tail = k; break end
		end
	end
	local presses = {}
	local rem = { Q = need.Q, W = need.W, E = need.E }
	if match_tail > 0 then
		for i = #current - match_tail + 1, #current do
			local o = current[i]
			rem[o] = rem[o] - 1
		end
	end
	for _, o in ipairs(recipe) do
		if rem[o] > 0 then
			presses[#presses + 1] = o
			rem[o] = rem[o] - 1
		end
	end
	return presses
end

function H.orbs_match_recipe(cur, recipe)
	if not cur or #cur ~= 3 or not recipe or #recipe ~= 3 then return false end
	local c = { Q = 0, W = 0, E = 0 }
	for i = 1, 3 do
		local o = cur[i]
		if o and c[o] ~= nil then c[o] = c[o] + 1 end
	end
	local r = { Q = 0, W = 0, E = 0 }
	for i = 1, 3 do
		local o = recipe[i]
		if o and r[o] ~= nil then r[o] = r[o] + 1 end
	end
	return c.Q == r.Q and c.W == r.W and c.E == r.E
end

function H.queue_invoke(me, spell_id, prefer_primary, on_done, is_auto_ss, on_fail)
	local def = K.SPELLS[spell_id]
	if not def then
		if on_fail then on_fail("bad_spell") end
		return false
	end
	local lv = state.orb_lv or H.orb_levels(me)
	if not H.recipe_learned(def.recipe, lv) then
		if on_fail then on_fail("unlearned") end
		return false
	end
	local want_d = prefer_primary == true
	local now = GameRules.GetGameTime()
	local prev_q = state.invoke_q
	if prev_q and is_auto_ss and not prev_q.is_auto_ss then
		if on_fail then on_fail("busy") end
		return false
	end
	local inv, slot = H.is_invoked(me, def.ability)
	if inv and (not want_d or slot == 3) then
		if on_done then on_done(true) end
		return true
	end
	if prev_q then
		if prev_q.spell_id == spell_id and prev_q.prefer_primary == want_d and (not prev_q.invoked_sent or now < (prev_q.deadline or (now + 1))) then
			if on_done and not prev_q.on_done then
				prev_q.on_done = on_done
			end
			if on_fail and not prev_q.on_fail then
				prev_q.on_fail = on_fail
			end
			return true
		end
		if prev_q.invoked_sent and not is_auto_ss then
			if on_fail then on_fail("busy") end
			return false
		end
		if prev_q.on_fail then
			prev_q.on_fail("replaced")
		end
		state.invoke_q = nil
	end
	local inv_ab = NPC.GetAbility(me, "invoker_invoke")
	if not inv_ab or Ability.GetCooldown(inv_ab) > 0.05 then
		if inv and (not want_d) and on_done then
			on_done(true)
			return true
		end
		if on_fail then on_fail("inv_cd") end
		return false
	end
	local cur = H.active_orbs(me)
	local exact_ready = (now - (state.last_orb_press_at or 0) >= 0.35) and H.orbs_match_recipe(cur, def.recipe)
	local presses = exact_ready and {} or H.copy_list(def.recipe)
	state.invoke_q = {
		spell_id = spell_id,
		ability = def.ability,
		presses = presses,
		idx = 1,
		prefer_primary = want_d,
		invoked_sent = false,
		invoked_at = 0,
		started_at = now,
		hard_deadline = now + 1.15,
		next_at = now,
		deadline = nil,
		on_done = on_done,
		on_fail = on_fail,
		is_auto_ss = is_auto_ss == true,
	}
	H.tick_invoke(me, now)
	return true
end

function H.is_invis_or_fading(me, now)
	if not me then return false end
	if NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_INVISIBLE) then
		return true
	end
	if NPC.HasModifier(me, "modifier_invoker_ghost_walk_self")
		or NPC.HasModifier(me, "modifier_item_invisibility_edge_windwalk")
		or NPC.HasModifier(me, "modifier_item_silver_edge_windwalk")
		or NPC.HasModifier(me, "modifier_item_glimmer_cape_fade")
		or NPC.HasModifier(me, "modifier_item_shadow_amulet_fade")
		or NPC.HasModifier(me, "modifier_rune_invis")
		or NPC.HasModifier(me, "modifier_invisible")
		or NPC.HasModifier(me, "modifier_mirana_moonlight_shadow")
	then
		return true
	end
	local t = now or GameRules.GetGameTime()
	if (state.ghost_cast_at or 0) > 0 and t >= state.ghost_cast_at and (t - state.ghost_cast_at) < 1.0 then
		return true
	end
	return false
end

function H.tick_invoke(me, now)
	local q = state.invoke_q
	if not q then return false end
	local function abort_q(reason)
		state.invoke_q = nil
		if q.on_fail then q.on_fail(reason) end
		return false
	end
	if now >= (q.hard_deadline or (now + 1)) or now < (q.started_at or now) - 0.1 then
		return abort_q("expired")
	end
	if not q.invoked_sent and (NPC.IsStunned(me) or NPC.IsSilenced(me) or NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_HEXED)) then
		return abort_q("disabled")
	end
	if q.abort_on_invis and H.is_invis_or_fading(me, now) then
		return abort_q("invis")
	end
	local sp = q.is_auto_ss and { orb_gap = 0.016, inv_gap = 0.022, inv_wait = 0.08, fast_exec = true }
		or H.combo_speed_profile(state.wave and state.wave.slot or state.active_slot)
	local lat = NetChannel.GetAvgLatency()
	local inv, slot = H.is_invoked(me, q.ability)
	local done_pos = inv and (not q.prefer_primary or slot == 3)
	if q.invoked_sent and done_pos then
		state.invoke_q = nil
		state.last_cast_at = now
		if q.on_done then q.on_done(true) end
		return false
	end
	if not q.invoked_sent then
		if now < q.next_at or H.queue_len() >= 4 then return true end
		if q.idx <= #q.presses then
			local orb_ab = NPC.GetAbility(me, K.ORBS[q.presses[q.idx]])
			if not orb_ab or Ability.GetLevel(orb_ab) <= 0 then
				return abort_q("no_orb")
			end
			Ability.CastNoTarget(orb_ab, false, false, sp.fast_exec, "ivp_orb")
			state.last_orb_press_at = now
			local is_last_orb = (q.idx == #q.presses)
			q.idx = q.idx + 1
			q.next_at = now + (is_last_orb and sp.inv_gap or sp.orb_gap)
			return true
		end
		local inv_ab = NPC.GetAbility(me, "invoker_invoke")
		if not inv_ab or Ability.GetCooldown(inv_ab) > 0.05 then
			return abort_q("inv_cd")
		end
		Ability.CastNoTarget(inv_ab, false, false, sp.fast_exec, "ivp_inv")
		q.invoked_sent = true
		q.invoked_at = now
		q.deadline = now + math.max(K.INVOKE_TIMEOUT, 0.18 + lat * 2.5)
		return true
	end
	local ping_cd_check = math.max(0.14, 0.08 + lat * 2.2)
	if now >= q.invoked_at + ping_cd_check then
		local inv_ab = NPC.GetAbility(me, "invoker_invoke")
		if inv_ab and Ability.GetCooldown(inv_ab) > 0.15 and not (q.prefer_primary and slot == 3) then
			return abort_q("cd_fail")
		end
	end
	local max_wait = math.max(0.28, 0.18 + lat * 2.5)
	if now >= q.invoked_at + max_wait or now >= (q.deadline or 0) then
		H.log("invoke timeout for " .. tostring(q.spell_id))
		return abort_q("timeout")
	end
	return true
end

function H.has_unit_blink_escape_target(target, ab_name)
	local tp = target and Entity.GetAbsOrigin(target) or nil
	if not tp then return false end
	local me_l = Heroes.GetLocal()
	local mp_l = (me_l and Entity.IsAlive(me_l)) and Entity.GetAbsOrigin(me_l) or nil
	local t_team = Entity.GetTeamNum(target)
	local d_me_t = mp_l and H.dist2d(mp_l, tp) or 9999
	local allies_only = (ab_name == "marci_companion_run")
	local team_filter = allies_only and Enum.TeamType.TEAM_FRIEND or Enum.TeamType.TEAM_BOTH
	for _, u in ipairs(NPCs.InRadius(tp, 1200, t_team, team_filter, false, true) or {}) do
		if u ~= target and u ~= me_l and Entity.IsAlive(u) and not Entity.IsDormant(u)
			and not NPC.IsStructure(u) and not NPC.IsTower(u)
			and (not allies_only or Entity.GetTeamNum(u) == t_team)
		then
			local up = Entity.GetAbsOrigin(u)
			if up then
				local d_u = H.dist2d(tp, up)
				if d_u >= 220 and d_u <= 1150 then
					if not mp_l then
						return true
					end
					local d_me_u = H.dist2d(mp_l, up)
					if d_me_u > d_me_t + 80 or d_me_u >= 480 then
						return true
					end
				end
			end
		end
	end
	return false
end

function H.scan_enemy_buttons(target)
	local res = {
		ready_mobility = false,
		ready_ab_mobility = false,
		ready_item_mobility = false,
		ready_bkb_immune = false,
		ready_ab_bkb = false,
		ready_item_bkb = false,
		ready_dispel = false,
		ready_ab_dispel = false,
		ready_item_dispel = false,
		ready_reflect = false,
		ready_escape = false,
	}
	if not target or not Entity.IsNPC(target) or not Entity.IsAlive(target) or Entity.IsDormant(target) then
		return res
	end
	local mana = NPC.GetMana(target) or 0
	local silenced = NPC.IsSilenced(target) == true
	local muted = NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_MUTED) == true
	for i = 0, 15 do
		local ab = NPC.GetAbilityByIndex(target, i)
		if ab and not Ability.IsHidden(ab) and Ability.GetLevel(ab) > 0 and Ability.GetCooldown(ab) <= 0.1 then
			local nm = Ability.GetName(ab)
			if nm then
				local is_pass = K.PASSIVE_TRIGGERS and K.PASSIVE_TRIGGERS[nm]
				local can_ab = is_pass or (not silenced)
				local cost = Ability.GetManaCost(ab) or 0
				if nm == "storm_spirit_ball_lightning" then
					cost = math.max(cost, 60)
				end
				if can_ab and (is_pass or mana >= cost) then
					if K.BKB_IMMUNE_ABILITIES[nm] then
						res.ready_bkb_immune = true
						res.ready_ab_bkb = true
					elseif K.ESCAPE_ABILITIES[nm] then
						local needs_unit = (nm == "phantom_assassin_phantom_strike" or nm == "riki_blink_strike" or nm == "marci_companion_run")
						if (not needs_unit) or H.has_unit_blink_escape_target(target, nm) then
							res.ready_mobility = true
							res.ready_ab_mobility = true
						end
					end
					if K.DISPEL_ABILITIES[nm] then
						res.ready_dispel = true
						res.ready_ab_dispel = true
					end
					if K.REFLECT_ABILITIES[nm] then
						res.ready_reflect = true
					end
				end
			end
		end
	end
	for _, slot in ipairs({ 0, 1, 2, 3, 4, 5, 16 }) do
		local it = NPC.GetItemByIndex(target, slot)
		if it and Item.IsItemEnabled(it) and Ability.GetCooldown(it) <= 0.1 then
			local nm = Ability.GetName(it)
			if nm then
				local has_ch = (not Item.RequiresCharges(it)) or (Item.GetCurrentCharges(it) > 0)
				local is_pass_it = (nm == "item_mirror_shield")
				local cost = Ability.GetManaCost(it) or 0
				if has_ch and (is_pass_it or (not muted and mana >= cost)) then
					if K.BKB_IMMUNE_ITEMS[nm] then
						res.ready_bkb_immune = true
						res.ready_item_bkb = true
					elseif K.ESCAPE_ITEMS[nm] then
						res.ready_mobility = true
						res.ready_item_mobility = true
					end
					if K.DISPEL_ITEMS[nm] then
						res.ready_dispel = true
						res.ready_item_dispel = true
					end
					if K.REFLECT_ITEMS[nm] then
						res.ready_reflect = true
					end
				end
			end
		end
	end
	res.ready_escape = res.ready_mobility or res.ready_bkb_immune
	return res
end

function H.enemy_has_ready_escape(target)
	return H.scan_enemy_buttons(target).ready_escape
end

function H.count_free_threats_near(me, exclude_target, radius)
	local mp = Entity.GetAbsOrigin(me)
	local my_team = Entity.GetTeamNum(me)
	local count = 0
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and h ~= exclude_target and Entity.GetTeamNum(h) ~= my_team
			and Entity.IsAlive(h) and not Entity.IsDormant(h)
			and not NPC.IsIllusion(h) and not NPC.IsWaitingToSpawn(h)
			and H.dist2d(mp, Entity.GetAbsOrigin(h)) <= radius
		then
			local disabled = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_STUNNED)
				or NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_HEXED)
				or NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
				or NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_SILENCED)
			if not disabled then
				count = count + 1
			end
		end
	end
	return count
end

function H.refresh_my_summons(me, now, force)
	if not force and (now - (state.my_summons.at or 0) < 0.25) then return end
	state.my_summons.at = now
	local forges, illus = {}, {}
	local player = Players.GetLocal()
	local my_team = Entity.GetTeamNum(me)
	for _, u in ipairs(NPCs.GetAll()) do
		if u ~= me and Entity.IsAlive(u) and not Entity.IsDormant(u) and Entity.GetTeamNum(u) == my_team and not NPC.IsStructure(u) then
			local owner = Entity.GetOwner(u) or Entity.RecursiveGetOwner(u)
			if owner == me or (player and owner == player) then
				local un = NPC.GetUnitName(u)
				if un == "npc_dota_invoker_forged_spirit" then
					forges[#forges + 1] = u
				elseif un == K.HERO_NAME and NPC.IsIllusion(u) then
					illus[#illus + 1] = u
				end
			end
		end
	end
	state.my_summons.forges = forges
	state.my_summons.illus = illus
end

function H.sample_velocity_between(samples, from_t, to_t)
	if not samples or #samples < 2 then return nil, nil, 0 end
	local s1, s2 = nil, nil
	for i = #samples, 1, -1 do
		if not s2 and samples[i].t <= to_t then s2 = samples[i] end
		if samples[i].t <= from_t then
			s1 = samples[i]
			break
		end
	end
	if not s1 or not s2 then return nil, nil, 0 end
	local span = s2.t - s1.t
	if span < 0.08 then return nil, nil, 0 end
	local vx = (s2.x - s1.x) / span
	local vy = (s2.y - s1.y) / span
	return vx, vy, math.sqrt(vx * vx + vy * vy)
end

function H.enemy_motion_steady(tr, now)
	if not tr or not tr.samples or #tr.samples < 4 then return false end
	local newest = tr.samples[#tr.samples]
	if not newest or (now - newest.t) > 0.14 then return false end
	if newest.t - tr.samples[1].t < 0.42 then return false end
	local rvx, rvy, rspd = H.sample_velocity_between(tr.samples, newest.t - 0.12, newest.t)
	local evx, evy, espd = H.sample_velocity_between(tr.samples, newest.t - 0.44, newest.t - 0.28)
	if not rvx or not evx or rspd < 140 or espd < 140 then return false end
	local cos_a = (rvx * evx + rvy * evy) / (rspd * espd)
	local spd_ratio = math.min(rspd, espd) / math.max(rspd, espd)
	return cos_a >= 0.94 and spd_ratio >= 0.75
end

function H.enemy_used_blink_recently(h)
	if not h or not Ability or type(Ability.SecondsSinceLastUse) ~= "function" then return false end
	for nm in pairs(K.BLINK_ITEMS) do
		local it = NPC.GetItem(h, nm)
		if it then
			local su = Ability.SecondsSinceLastUse(it)
			if su and su >= 0 and su <= 0.65 then return true end
		end
	end
	for ab_nm in pairs(K.JUMP_ABILITIES) do
		local ab = NPC.GetAbility(h, ab_nm)
		if ab then
			local su = Ability.SecondsSinceLastUse(ab)
			if su and su >= 0 and su <= 0.65 then return true end
		end
	end
	return false
end

function H.spell_time_to_land(me, id, ent, def, target, tr)
	local cp = (ent and Ability.GetCastPoint(ent)) or (def and def.delay) or 0.05
	local turn_t = 0
	local dist = 0
	local mp = Entity.GetAbsOrigin(me)
	local tp = target and H.target_pos(target, tr) or nil
	if mp and tp then
		dist = H.dist2d(mp, tp)
		if target and not (tr and tr.dormant) and NPC.GetTimeToFace then
			turn_t = NPC.GetTimeToFace(me, target) or 0
		elseif NPC.GetTimeToFacePosition then
			turn_t = NPC.GetTimeToFacePosition(me, tp) or 0
		end
	end
	local base_d = H.action_delay(me, id, dist)
	local speed = def and def.speed or 0
	if speed > 0 and dist > 0 and id ~= "tornado" and id ~= "deafening_blast" then
		return cp + turn_t + dist / speed
	end
	return math.max(cp, base_d) + turn_t
end

function H.shield_blocks_action(me, id, ent, def, target, tr, now)
	if not target or not tr or not def then return false end
	if def.target == "enemy" then
		if ui.shield_smart:Get() then
			local cp = (ent and Ability.GetCastPoint(ent)) or 0.05
			local turn_t = (not tr.dormant and NPC.GetTimeToFace) and (NPC.GetTimeToFace(me, target) or 0) or 0
			if (tr.reflect_end or 0) > now + math.max(0, cp + turn_t - 0.05) then
				return true
			end
		elseif tr.lotus then
			return true
		end
	end
	if not def.pierce and tr.immune then
		if ui.shield_smart:Get() and (tr.bkb_end or 0) > now then
			local ttl = H.spell_time_to_land(me, id, ent, def, target, tr)
			if (tr.bkb_end - now) <= ttl - 0.08 then
				return false
			end
		end
		return true
	end
	return false
end

function H.update_enemies(me, now)
	local my_team = Entity.GetTeamNum(me)
	local units = {}
	local has_enemy_ld = false
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and Entity.GetTeamNum(h) ~= my_team then
			units[#units + 1] = h
			if not has_enemy_ld and NPC.GetUnitName(h) == "npc_dota_hero_lone_druid" then
				has_enemy_ld = true
			end
		end
	end
	state.has_enemy_ld = has_enemy_ld
	if has_enemy_ld and ui.target_works_on:Get("Spirit Bear") then
		if now - state.bears_at >= 0.25 then
			state.bears_at = now
			local bears = {}
			for _, u in ipairs(NPCs.GetAll()) do
				if Entity.IsAlive(u) and not Entity.IsDormant(u) and Entity.GetTeamNum(u) ~= my_team
					and not NPC.IsStructure(u) and not NPC.IsLaneCreep(u)
					and NPC.GetUnitName(u) == "npc_dota_lone_druid_bear"
				then
					bears[#bears + 1] = u
				end
			end
			state.cached_bears = bears
		end
		for _, b in ipairs(state.cached_bears) do
			units[#units + 1] = b
		end
	elseif #state.cached_bears > 0 then
		state.cached_bears = {}
	end
	local seen = {}
	for _, h in ipairs(units) do
		if H.is_target_eligible(h, me) then
			seen[h] = true
			local pos = Entity.GetAbsOrigin(h)
			local tr = state.enemies[h]
			if not tr then
				local init_jump = (not NPC.IsIllusion(h)) and H.enemy_used_blink_recently(h)
				tr = {
					pos = H.copy_vec(pos),
					last_seen_pos = H.copy_vec(pos),
					last_seen_at = now,
					dormant = false,
					fog_escaped = false,
					vx = 0,
					vy = 0,
					last_move_vx = 0,
					last_move_vy = 0,
					last_move_spd = 0,
					last_move_at = 0,
					time = now,
					normal_speed = NPC.GetMoveSpeed(h),
					escape_at = 0,
					straight_since = nil,
					idle_since = now,
					last_dir_x = 0,
					last_dir_y = 0,
					zigzag_until = 0,
					ss_misses = 0,
					ss_paused_until = 0,
					samples = { { t = now, x = pos.x, y = pos.y } },
					hp_hist = { { t = now, hp = Entity.GetHealth(h) } },
					reflect_end = 0,
					jump_event_at = init_jump and now or nil,
					jump_pos = init_jump and H.copy_vec(pos) or nil,
				}
				state.enemies[h] = tr
			else
				local dt = now - tr.time
				local was_dormant = tr.dormant == true
				local prev_time = tr.time
				if tr.dormant or dt >= 0.02 then
					local d = H.dist2d(pos, tr.pos)
					local fhx_l, fhy_l = H.hero_forward_2d(h)
					if fhx_l and fhy_l then
						tr.last_fwd_x = fhx_l
						tr.last_fwd_y = fhy_l
					end
					if not NPC.IsIllusion(h) and (tr.cyclone_end or 0) <= now and (tr.blast_kb_end or 0) <= now then
						local is_tp_jump = tr.channel_tp == true or (now - (tr.last_tp_at or -99) <= 1.2) or (d >= 1650 and not H.enemy_used_blink_recently(h))
						if not is_tp_jump and ((not was_dormant and d >= 360 and (now - prev_time) <= 0.35) or (was_dormant and H.enemy_used_blink_recently(h))) then
							tr.jump_event_at = now
							tr.jump_pos = H.copy_vec(pos)
						end
					end
					local max_v = math.max(1050, (NPC.GetMoveSpeed(h) or 320) * 2.15)
					if tr.dormant or (d > 250 and dt < 0.2) or (dt > 0 and (d / dt) > max_v) then
						tr.fog_vx, tr.fog_vy = 0, 0
						if tr.dormant and Entity.IsNPC(h) and NPC.IsRunning(h) then
							local fhx, fhy = H.hero_forward_2d(h)
							local fspd = NPC.GetMoveSpeed(h) or 300
							if fhx and fhy then
								tr.vx, tr.vy = fhx * fspd, fhy * fspd
							else
								tr.vx, tr.vy = 0, 0
							end
						else
							tr.vx, tr.vy = 0, 0
						end
						tr.last_move_vx, tr.last_move_vy, tr.last_move_spd, tr.last_move_at = 0, 0, 0, 0
						tr.straight_since = nil
						tr.idle_since = now
						tr.samples = { { t = now, x = pos.x, y = pos.y } }
						if tr.dormant then
							tr.hp_hist = { { t = now, hp = Entity.GetHealth(h) } }
						end
					elseif d < 2 then
						if Entity.IsNPC(h) and not NPC.IsRunning(h) then
							tr.vx, tr.vy = 0, 0
						else
							tr.vx, tr.vy = tr.vx * 0.4, tr.vy * 0.4
						end
					else
						local nvx = (pos.x - tr.pos.x) / dt
						local nvy = (pos.y - tr.pos.y) / dt
						tr.vx = tr.vx * 0.35 + nvx * 0.65
						tr.vy = tr.vy * 0.35 + nvy * 0.65
						local cur_spd = math.sqrt(tr.vx * tr.vx + tr.vy * tr.vy)
						if cur_spd >= 45 then
							tr.last_move_vx = tr.vx
							tr.last_move_vy = tr.vy
							tr.last_move_spd = cur_spd
							tr.last_move_at = now
						end
					end
					if not tr.samples then tr.samples = {} end
					local slast = tr.samples[#tr.samples]
					if not slast or (now - slast.t) >= 0.035 then
						tr.samples[#tr.samples + 1] = { t = now, x = pos.x, y = pos.y }
						while #tr.samples > 0 and (now - tr.samples[1].t) > 0.68 do
							table.remove(tr.samples, 1)
						end
					end
					tr.pos = H.copy_vec(pos)
					tr.time = now
				end
				tr.last_seen_pos = H.copy_vec(pos)
				tr.last_seen_at = now
				local cur_hp = Entity.GetHealth(h)
				tr.last_hp = cur_hp
				if not tr.hp_hist then tr.hp_hist = {} end
				local hlast = tr.hp_hist[#tr.hp_hist]
				if not hlast or (now - hlast.t) >= 0.08 then
					tr.hp_hist[#tr.hp_hist + 1] = { t = now, hp = cur_hp }
					while #tr.hp_hist > 16 or (#tr.hp_hist > 0 and (now - tr.hp_hist[1].t) > 1.25) do
						table.remove(tr.hp_hist, 1)
					end
				end
				tr.dormant = false
				tr.fog_escaped = false
			end
			if not NPC.IsIllusion(h) then
				local mem = state.enemy_hp_mem[h]
				if not mem then
					mem = { pos = H.copy_vec(pos), meta_at = -1 }
					state.enemy_hp_mem[h] = mem
				else
					mem.pos.x, mem.pos.y, mem.pos.z = pos.x, pos.y, pos.z
				end
				mem.hp = Entity.GetHealth(h)
				mem.max_hp = math.max(1, Entity.GetMaxHealth(h))
				mem.mana = math.max(0, NPC.GetMana(h) or 0)
				mem.max_mana = math.max(mem.mana, NPC.GetMaxMana(h) or mem.mana)
				mem.at = now
				if (not mem.meta_at) or mem.meta_at < 0 or (now - mem.meta_at) >= 0.15 or now < mem.meta_at then
					mem.meta_at = now
					local bar_m = NPC.GetBarriers and NPC.GetBarriers(h) or nil
					local b_all_m = (bar_m and bar_m.all and bar_m.all.current) or 0
					local reg_m = (NPC.GetHealthRegen and NPC.GetHealthRegen(h)) or 0
					local mreg_m = (NPC.GetManaRegen and NPC.GetManaRegen(h)) or 0
					mem.regen = math.max(0, reg_m)
					mem.mana_regen = math.max(0, mreg_m)
					mem.barrier = math.max(0, b_all_m)
					mem.in_fountain = NPC.HasModifier(h, "modifier_fountain_aura_buff") == true
				end
			end
			local is_hex = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_HEXED)
			local cur_ms = NPC.GetMoveSpeed(h)
			if not is_hex and cur_ms > 150 then
				tr.normal_speed = cur_ms
			end
			tr.is_hex = is_hex
			tr.ms = cur_ms
			tr.invuln = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
			tr.stunned = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_STUNNED)
			tr.rooted = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_ROOTED)
			tr.nightmared = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_NIGHTMARED)
			tr.frozen = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_FROZEN)
			tr.taunted = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_TAUNTED)
			tr.out_of_game = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_OUT_OF_GAME)
			tr.feared = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_FEARED)
			tr.immune = NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_MAGIC_IMMUNE)
				or NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_DEBUFF_IMMUNE)
			tr.lotus = NPC.HasModifier(h, "modifier_item_lotus_orb_active") == true
			tr.cold_snapped = NPC.HasModifier(h, "modifier_invoker_cold_snap") == true
			local was_iw = tr.ice_walled == true
			tr.ice_walled = NPC.HasModifier(h, "modifier_invoker_ice_wall_slow_debuff") == true
			if tr.ice_walled then
				if not was_iw or not tr.ice_wall_since then
					tr.ice_wall_since = now
				end
			else
				tr.ice_wall_since = nil
			end
			tr.linken = false
			tr.reflect_end = 0
			tr.cyclone_end = 0
			tr.cc_end = 0
			tr.non_cs_cc_end = 0
			tr.disable_end = 0
			tr.hard_disable_end = 0
			tr.hard_lock_end = 0
			tr.teamfight_lock_end = 0
			tr.curse_end = 0
			tr.curse_is_primary = false
			tr.curse_exact = false
			tr.landing_end = 0
			tr.landing_kind = nil
			tr.bkb_end = 0
			tr.ice_blast_end = 0
			tr.ice_blast_kill_pct = 0
			tr.ice_blast_dps = 0
			tr.aa_stun_end = 0
			tr.nyx_stun_end = 0
			tr.unkillable = false
			tr.dispel_buff = false
			tr.hex_end = 0
			tr.tp_end = 0
			tr.blast_kb_end = 0
			tr.forced_move_end = 0
			tr.lasso_end = 0
			tr.lasso_caster = nil
			tr.channel_tp = false
			tr.channel_spell = false
			tr.channel_end = 0
			tr.ss_disable_end = 0
			tr.ss_hard_lock_end = 0
			tr.ss_landing_end = 0
			tr.ss_cyclone_end = 0
			tr.ss_lasso_end = 0
			tr.ss_aa_stun_end = 0
			tr.ss_nyx_stun_end = 0
			tr.ss_channel_spell = false
			local has_non_cs_stun = false
			local had_blocked_ally_cc = false
			local nyx_exact_end, nyx_air_est = 0, 0
			local ss_nyx_exact_end, ss_nyx_air_est = 0, 0
			for _, m in ipairs(NPC.GetModifiers(h) or {}) do
				local mn = Modifier.GetName(m)
				local dt = Modifier.GetDieTime(m) or 0
				local es = Modifier.GetState(m) or 0
				local m_root = ((es >> Enum.ModifierState.MODIFIER_STATE_ROOTED) & 1) > 0
				local m_stun = ((es >> Enum.ModifierState.MODIFIER_STATE_STUNNED) & 1) > 0
				local m_hex = ((es >> Enum.ModifierState.MODIFIER_STATE_HEXED) & 1) > 0
				local m_inv = ((es >> Enum.ModifierState.MODIFIER_STATE_INVULNERABLE) & 1) > 0
				local m_night = ((es >> Enum.ModifierState.MODIFIER_STATE_NIGHTMARED) & 1) > 0
				local m_froz = ((es >> Enum.ModifierState.MODIFIER_STATE_FROZEN) & 1) > 0
				local m_oog = ((es >> Enum.ModifierState.MODIFIER_STATE_OUT_OF_GAME) & 1) > 0
				local m_taunt = ((es >> Enum.ModifierState.MODIFIER_STATE_TAUNTED) & 1) > 0
				local has_cc_bit = m_root or m_stun or m_hex or m_inv or m_night or m_froz or m_oog or m_taunt
				local is_item_mod = mn ~= nil and mn:sub(1, 14) == "modifier_item_"
				local skip_passive = is_item_mod and dt <= now and not has_cc_bit
					and not K.BKB_MODS[mn]
					and not K.DISPEL_TARGETS[mn]
					and not K.UNKILLABLE_MODS[mn]
					and not K.FORCED_MOVE_MODS[mn]
					and not K.HARD_LOCK_MODS[mn]
					and mn ~= "modifier_item_sphere_target"
					and mn ~= "modifier_item_lotus_orb_active"
				if not skip_passive then
					local is_debuff = nil
					local is_passive_item_cyc = mn ~= nil and (mn == "modifier_item_cyclone" or mn == "modifier_item_wind_waker")
					local has_active_air = m_inv or m_oog or (dt > now and (dt - now) <= 6.5)
					local is_cyc = (not is_passive_item_cyc) and has_active_air and (
						(mn and K.CYCLONE_MODS[mn])
						or (mn and (m_inv or m_oog or not is_item_mod) and (mn:find("cyclone") or mn:find("wind_waker") or mn:find("windwaker")))
					)
					local land_kind = ((not is_passive_item_cyc) and has_active_air) and ((mn and K.LANDING_MODS[mn]) or (is_cyc and "cyclone" or nil)) or nil
					if not land_kind and (m_inv or m_oog) and dt > now and (dt - now) <= 6.5 then
						is_debuff = Modifier.IsDebuff(m) == true
						if is_debuff or (mn and (mn:find("astral") or mn:find("disruption") or mn:find("imprison") or mn:find("reincarnation"))) then
							land_kind = "astral"
						end
					end
					if K.BKB_MODS[mn] and dt > tr.bkb_end then
						tr.bkb_end = dt
					end
					if mn == "modifier_ice_blast" then
						local ib_dt = (dt > now) and dt or (now + 10.0)
						if ib_dt > tr.ice_blast_end then tr.ice_blast_end = ib_dt end
						local ib_ab = Modifier.GetAbility and Modifier.GetAbility(m) or nil
						if ib_ab then
							local kp = Ability.GetLevelSpecialValueFor(ib_ab, "kill_pct") or 0
							local dp = Ability.GetLevelSpecialValueFor(ib_ab, "damage_per_second") or 0
							local lv = Ability.GetLevel and Ability.GetLevel(ib_ab) or 0
							if kp <= 0 and lv >= 1 then kp = 11 + lv end
							if dp <= 0 and lv >= 1 then dp = lv * 12 end
							if kp > tr.ice_blast_kill_pct then tr.ice_blast_kill_pct = kp end
							if dp > tr.ice_blast_dps then tr.ice_blast_dps = dp end
						elseif tr.ice_blast_kill_pct <= 0 then
							tr.ice_blast_kill_pct = 12
						end
					end
					if mn == "modifier_item_lotus_orb_active" or mn == "modifier_antimage_counterspell" then
						local r_dt = (dt > now) and dt or (now + 2.0)
						if r_dt > tr.reflect_end then tr.reflect_end = r_dt end
					end
					if K.DISPEL_TARGETS[mn] then
						tr.dispel_buff = true
					end
					if mn == "modifier_invoker_deafening_blast_knockback" then
						local kb_dt = (dt > now) and dt or (now + 0.55)
						if kb_dt > tr.blast_kb_end then tr.blast_kb_end = kb_dt end
						if kb_dt > tr.forced_move_end then tr.forced_move_end = kb_dt end
					end
					if mn == "modifier_batrider_flaming_lasso" then
						local m_caster = Modifier.GetCaster and Modifier.GetCaster(m) or nil
						local m_ab_src = H.resolve_mod_ability_name(m, mn)
						local m_ss_ok = H.ss_ally_skill_allowed(m_ab_src, m_caster, me)
						local l_dt = (dt > now) and dt or (now + 2.25)
						if l_dt > tr.lasso_end then tr.lasso_end = l_dt end
						if m_ss_ok and l_dt > tr.ss_lasso_end then tr.ss_lasso_end = l_dt end
						if l_dt > tr.forced_move_end then tr.forced_move_end = l_dt end
						if l_dt > tr.teamfight_lock_end then tr.teamfight_lock_end = l_dt end
						tr.lasso_caster = m_caster
					elseif mn and K.FORCED_MOVE_MODS[mn] then
						local fm_dt = (dt > now) and dt or (now + 0.90)
						if fm_dt > tr.forced_move_end then tr.forced_move_end = fm_dt end
					end
					local is_allied_curse = false
					if mn == "modifier_winter_wyvern_winters_curse_aura" or mn == "modifier_winter_wyvern_winters_curse" then
						is_allied_curse = true
						local has_exact = dt > now
						local c_dt = has_exact and dt or (now + 2.5)
						if has_exact then
							if not tr.curse_exact or c_dt > tr.curse_end then
								tr.curse_end = c_dt
							end
							tr.curse_exact = true
						elseif c_dt > tr.curse_end then
							tr.curse_end = c_dt
						end
						if c_dt > tr.teamfight_lock_end then tr.teamfight_lock_end = c_dt end
						if mn == "modifier_winter_wyvern_winters_curse_aura" then
							tr.curse_is_primary = true
						end
					elseif (not is_item_mod) and (mn == "modifier_faceless_void_time_zone_effect" or (mn and mn:find("time_zone"))) then
						local tz_dt = (dt > now) and dt or (now + 1.5)
						if tz_dt > tr.teamfight_lock_end then tr.teamfight_lock_end = tz_dt end
					end
					local is_hl_name = false
					if mn ~= nil then
						if K.HARD_LOCK_MODS[mn] then
							is_hl_name = true
						elseif not is_item_mod then
							if (mn:find("chronosphere") ~= nil and mn:find("speed") == nil)
								or (mn:find("legion_commander_duel") ~= nil and mn:find("damage") == nil and mn:find("immune") == nil and mn:find("buff") == nil)
							then
								is_hl_name = true
							elseif mn:find("black_hole") ~= nil or mn:find("reverse_polarity") ~= nil then
								if is_debuff == nil then is_debuff = (Modifier.IsDebuff(m) == true) end
								if is_debuff then is_hl_name = true end
							end
						end
					end
					local is_cc_name = false
					if mn ~= nil and (dt > now or m_stun or m_hex or m_night or m_froz or m_taunt or m_root) then
						if mn:find("duelist") == nil and mn:find("damage") == nil
							and (mn:find("stun") ~= nil or mn:find("hex") ~= nil or mn == "modifier_sheepstick_debuff" or mn:find("root") ~= nil or mn:find("shackle") ~= nil or mn:find("grip") ~= nil or mn:find("duel") ~= nil or mn:find("sleep") ~= nil or mn:find("pulverize") ~= nil)
						then
							if is_debuff == nil then is_debuff = (Modifier.IsDebuff(m) == true) end
							if is_debuff then is_cc_name = true end
						end
					end
					local is_wk_ghost = (not is_item_mod) and mn ~= nil and mn:find("skeleton_king") ~= nil and (mn:find("wraith") ~= nil or mn:find("scepter_active") ~= nil)
					if mn == "modifier_item_sphere_target" then
						tr.linken = true
					elseif mn == "modifier_teleporting" then
						tr.channel_tp = true
						local tp_dt = (dt > now and (dt - now) <= 10.0) and dt or 0
						if tp_dt <= now then
							local m_ct = Modifier.GetCreationTime and (Modifier.GetCreationTime(m) or 0) or 0
							local m_dur = Modifier.GetDuration and (Modifier.GetDuration(m) or 0) or 0
							if m_ct > 0 and m_dur > 0 and m_dur <= 10.0 and (m_ct + m_dur) > now then
								tp_dt = m_ct + m_dur
							elseif m_ct > 0 then
								local def_tp = NPC.GetItem(h, "item_travel_boots_2") and 2.0 or 3.0
								if (m_ct + def_tp) > now then
									tp_dt = m_ct + def_tp
								end
							end
						end
						if tp_dt > tr.tp_end then tr.tp_end = tp_dt end
						if tp_dt > tr.disable_end then tr.disable_end = tp_dt end
					elseif K.UNKILLABLE_MODS[mn] or is_wk_ghost then
						tr.unkillable = true
					elseif is_allied_curse then
					elseif land_kind then
						local eff_dt = (dt > now) and dt or (now + 0.90)
						if eff_dt > tr.landing_end then
							tr.landing_end = eff_dt
							tr.landing_kind = land_kind
						end
						if is_cyc and eff_dt > tr.cyclone_end then
							tr.cyclone_end = eff_dt
							if state.tornado_flight and state.tornado_flight.target == h then
								state.tornado_flight = nil
							end
						end
						if eff_dt > tr.disable_end then tr.disable_end = eff_dt end
						local m_ss_ok = true
						if land_kind ~= "aegis" then
							local m_caster = Modifier.GetCaster and Modifier.GetCaster(m) or nil
							local m_ab_src = H.resolve_mod_ability_name(m, mn)
							m_ss_ok = H.ss_ally_skill_allowed(m_ab_src, m_caster, me)
						end
						if m_ss_ok then
							if eff_dt > tr.ss_landing_end then tr.ss_landing_end = eff_dt end
							if is_cyc and eff_dt > tr.ss_cyclone_end then tr.ss_cyclone_end = eff_dt end
							if eff_dt > tr.ss_disable_end then tr.ss_disable_end = eff_dt end
						else
							had_blocked_ally_cc = true
						end
					elseif not m_inv and not m_oog and (is_hl_name or m_stun or m_hex or m_night or m_froz or m_taunt or m_root or is_cc_name) then
						local m_caster = Modifier.GetCaster and Modifier.GetCaster(m) or nil
						local m_ab_src = H.resolve_mod_ability_name(m, mn)
						local m_ss_ok = H.ss_ally_skill_allowed(m_ab_src, m_caster, me)
						local recent_cs_h = state.recent_cold_snap ~= nil and state.recent_cold_snap.target == h and now < (state.recent_cold_snap.until_at or 0)
						local is_cs_freeze = (m_ab_src == "invoker_cold_snap")
							or (mn ~= nil and mn:find("cold_snap") ~= nil)
							or ((tr.cold_snapped or recent_cs_h) and (mn == "modifier_stunned" or mn == "modifier_bashed") and (dt <= now or (dt - now) <= 0.75))
						local is_hl = is_hl_name
						local eff_dt = dt
						if eff_dt <= now then
							if is_cs_freeze then
								eff_dt = now + 0.35
							elseif is_hl then
								local est_end = nil
								local m_ab = Modifier.GetAbility and Modifier.GetAbility(m) or nil
								if m_ab then
									if Ability.IsChannelling and Ability.IsChannelling(m_ab) then
										local dur = Ability.GetLevelSpecialValueFor(m_ab, "duration")
										if not dur or dur <= 0 then
											dur = Ability.GetLevelSpecialValueFor(m_ab, "channel_time")
										end
										if not dur or dur <= 0 then
											dur = (mn and mn:find("black_hole")) and 4.0 or 5.0
										end
										local c_st = (Ability.GetChannelStartTime and Ability.GetChannelStartTime(m_ab)) or 0
										if c_st <= 0 and Modifier.GetCreationTime then
											c_st = Modifier.GetCreationTime(m) or 0
										end
										if c_st > 0 and now >= c_st and (c_st + dur) > now then
											est_end = c_st + dur
										end
									elseif mn and mn:find("chronosphere") then
										local dur = Ability.GetLevelSpecialValueFor(m_ab, "duration")
										if not dur or dur <= 0 then dur = 4.5 end
										local su = (Ability.SecondsSinceLastUse and Ability.SecondsSinceLastUse(m_ab)) or -1
										if su and su >= 0 and su < dur then
											est_end = now + (dur - su)
										end
									end
								end
								if not est_end and mn and (mn:find("black_hole") or mn:find("chronosphere")) and Modifier.GetCreationTime then
									local ct = Modifier.GetCreationTime(m) or 0
									local def_d = mn:find("black_hole") and 4.0 or 4.5
									if ct > 0 and now >= ct and (ct + def_d) > now then
										est_end = ct + def_d
									end
								end
								eff_dt = est_end or (now + 2.25)
							else
								eff_dt = now + 0.90
							end
						end
						if eff_dt > tr.cc_end then tr.cc_end = eff_dt end
						if not is_cs_freeze then
							has_non_cs_stun = true
							if eff_dt > tr.non_cs_cc_end then tr.non_cs_cc_end = eff_dt end
						end
						if eff_dt > tr.disable_end then tr.disable_end = eff_dt end
						local is_hard = m_stun or m_hex or m_night or m_froz or m_taunt
							or (is_hl and not m_root)
							or (is_cc_name and not m_root and mn:find("root") == nil)
						if is_hard and eff_dt > tr.hard_disable_end then
							tr.hard_disable_end = eff_dt
						end
						if is_hl then
							if eff_dt > tr.hard_lock_end then tr.hard_lock_end = eff_dt end
							if eff_dt > tr.teamfight_lock_end then tr.teamfight_lock_end = eff_dt end
						end
						if m_ss_ok then
							if eff_dt > tr.ss_disable_end then tr.ss_disable_end = eff_dt end
							if is_hl and not (mn and K.SS_NON_ULT_LOCK_MODS[mn]) and eff_dt > tr.ss_hard_lock_end then
								tr.ss_hard_lock_end = eff_dt
							end
						else
							had_blocked_ally_cc = true
						end
						if m_hex or (is_cc_name and (mn:find("hex") ~= nil or mn == "modifier_sheepstick_debuff")) then
							if eff_dt > tr.hex_end then tr.hex_end = eff_dt end
						end
						if (m_stun or m_froz) and eff_dt > now then
							local m_ab_st = Modifier.GetAbility and Modifier.GetAbility(m) or nil
							local m_ab_n = m_ab_st and Ability.GetName(m_ab_st) or nil
							if m_ab_n == "nyx_assassin_impale" and mn ~= "modifier_nyx_assassin_impale" then
								if eff_dt > nyx_exact_end then nyx_exact_end = eff_dt end
								if m_ss_ok and eff_dt > ss_nyx_exact_end then ss_nyx_exact_end = eff_dt end
							elseif mn == "modifier_nyx_assassin_impale" then
								if (eff_dt - now) > 0.60 then
									if eff_dt > nyx_exact_end then nyx_exact_end = eff_dt end
									if m_ss_ok and eff_dt > ss_nyx_exact_end then ss_nyx_exact_end = eff_dt end
								else
									local est_n = eff_dt
									if m_ab_st then
										local imp_dur = Ability.GetLevelSpecialValueFor(m_ab_st, "duration") or 0
										local ct = Modifier.GetCreationTime and (Modifier.GetCreationTime(m) or 0) or 0
										if imp_dur > 0 and ct > 0 then
											local has_sr = NPC.GetItem(h, "item_sange") ~= nil
												or NPC.GetItem(h, "item_sange_and_yasha") ~= nil
												or NPC.GetItem(h, "item_kaya_and_sange") ~= nil
												or NPC.GetItem(h, "item_heavens_halberd") ~= nil
												or NPC.HasModifier(h, "modifier_ursa_enrage")
												or NPC.HasModifier(h, "modifier_spirit_breaker_bulldoze")
											local sr_mult = has_sr and 0.72 or 0.94
											if (ct + imp_dur * sr_mult) > est_n then
												est_n = ct + imp_dur * sr_mult
											end
										end
									end
									if est_n > nyx_air_est then nyx_air_est = est_n end
									if m_ss_ok and est_n > ss_nyx_air_est then ss_nyx_air_est = est_n end
								end
							elseif mn == "modifier_ancientapparition_coldfeet_freeze"
								or (mn and (mn:find("coldfeet") ~= nil or mn:find("cold_feet") ~= nil))
								or m_ab_n == "ancient_apparition_ice_blast"
								or m_ab_n == "ancient_apparition_cold_feet"
							then
								if eff_dt > tr.aa_stun_end then tr.aa_stun_end = eff_dt end
								if m_ss_ok and eff_dt > tr.ss_aa_stun_end then tr.ss_aa_stun_end = eff_dt end
							end
						end
					end
				end
			end
			tr.nyx_stun_end = (nyx_exact_end > now) and nyx_exact_end or nyx_air_est
			tr.ss_nyx_stun_end = (ss_nyx_exact_end > now) and ss_nyx_exact_end or ss_nyx_air_est
			if tr.lasso_end > now then
				if not tr.lasso_since then tr.lasso_since = now end
			else
				tr.lasso_since = nil
				tr.lasso_caster = nil
			end
			if not tr.ab_probe_at or (now - tr.ab_probe_at) >= 1.5 or now < tr.ab_probe_at then
				tr.ab_probe_at = now
				tr.cs_ab = NPC.GetAbility(h, "antimage_counterspell")
				tr.np_tp = NPC.GetAbility(h, "furion_teleportation")
			end
			local cs_ab = tr.cs_ab
			if cs_ab and Ability.SecondsSinceLastUse then
				local su = Ability.SecondsSinceLastUse(cs_ab)
				if su and su >= 0 then
					local cdur = Ability.GetLevelSpecialValueFor(cs_ab, "duration")
					if not cdur or cdur <= 0 then cdur = 1.2 end
					if su < cdur then
						tr.reflect_end = math.max(tr.reflect_end, now + (cdur - su))
					end
				end
			end
			if NPC.IsMirrorProtected and NPC.IsMirrorProtected(h) and tr.reflect_end <= now then
				tr.reflect_end = now + 2.0
			end
			if NPC.IsLinkensProtected and NPC.IsLinkensProtected(h) then
				tr.linken = true
			end
			if tr.immune and tr.bkb_end <= now and NPC.GetStatesDuration then
				local st_d = NPC.GetStatesDuration(h, K.IMMUNE_STATE_MAP)
				if type(st_d) == "table" then
					local d1 = st_d[Enum.ModifierState.MODIFIER_STATE_DEBUFF_IMMUNE] or 0
					local d2 = st_d[Enum.ModifierState.MODIFIER_STATE_MAGIC_IMMUNE] or 0
					local max_imm = math.max(type(d1) == "number" and d1 or 0, type(d2) == "number" and d2 or 0)
					if max_imm > 0 then
						tr.bkb_end = now + max_imm
					end
				end
			end
			if ui.shield_smart:Get() and (tr.reflect_end or 0) > now then
				tr.lotus = true
			end
			if (tr.stunned or tr.is_hex or tr.nightmared or tr.frozen or tr.taunted) and not tr.invuln and not tr.out_of_game and tr.curse_end <= now and tr.hard_disable_end <= now then
				local recent_cs_h2 = state.recent_cold_snap ~= nil and state.recent_cold_snap.target == h and now < (state.recent_cold_snap.until_at or 0)
				if (tr.cold_snapped or recent_cs_h2) and not has_non_cs_stun and not tr.is_hex and not tr.nightmared and not tr.taunted then
					tr.hard_disable_end = now + 0.35
					if tr.cc_end < tr.hard_disable_end then tr.cc_end = tr.hard_disable_end end
					if tr.disable_end < tr.hard_disable_end then tr.disable_end = tr.hard_disable_end end
					if not had_blocked_ally_cc and tr.ss_disable_end < tr.hard_disable_end then tr.ss_disable_end = tr.hard_disable_end end
				else
					tr.hard_disable_end = now + 0.90
					if tr.cc_end < tr.hard_disable_end then tr.cc_end = tr.hard_disable_end end
					if tr.non_cs_cc_end < tr.hard_disable_end then tr.non_cs_cc_end = tr.hard_disable_end end
					if tr.disable_end < tr.hard_disable_end then tr.disable_end = tr.hard_disable_end end
					if not had_blocked_ally_cc and tr.ss_disable_end < tr.hard_disable_end then tr.ss_disable_end = tr.hard_disable_end end
				end
			end
			if tr.rooted and not tr.invuln and not tr.out_of_game and tr.cc_end <= now then
				tr.cc_end = now + 0.90
				if tr.non_cs_cc_end < tr.cc_end then tr.non_cs_cc_end = tr.cc_end end
				if tr.disable_end < tr.cc_end then tr.disable_end = tr.cc_end end
				if not had_blocked_ally_cc and tr.ss_disable_end < tr.cc_end then tr.ss_disable_end = tr.cc_end end
			end
			local vnx, vny, vlen = H.norm2d(tr.vx, tr.vy)
			if NPC.IsRunning(h) and vlen >= 80 and tr.disable_end <= now and not tr.invuln then
				tr.idle_since = nil
				if not tr.straight_since then
					tr.straight_since = now
					tr.last_dir_x, tr.last_dir_y = vnx, vny
				else
					local dot = vnx * (tr.last_dir_x or vnx) + vny * (tr.last_dir_y or vny)
					if dot < 0.88 then
						tr.straight_since = now
						if dot < 0.35 then
							tr.zigzag_until = now + 1.4
						end
					end
					tr.last_dir_x = (tr.last_dir_x or vnx) * 0.4 + vnx * 0.6
					tr.last_dir_y = (tr.last_dir_y or vny) * 0.4 + vny * 0.6
					local lnx, lny = H.norm2d(tr.last_dir_x, tr.last_dir_y)
					tr.last_dir_x, tr.last_dir_y = lnx, lny
				end
			elseif vlen < 30 and not NPC.IsRunning(h) and not tr.invuln then
				tr.straight_since = nil
				if not tr.idle_since then tr.idle_since = now end
				if (tr.disable_end or 0) <= now and not tr.stunned and not tr.rooted and (now - tr.idle_since) >= 0.45 then
					tr.last_move_vx, tr.last_move_vy, tr.last_move_spd = 0, 0, 0
				end
			else
				tr.straight_since = nil
				tr.idle_since = nil
			end
			local ls = NPC.GetItem(h, "item_sphere")
			if ls and Item.IsItemEnabled(ls) and Ability.GetCooldown(ls) <= 0.05 then
				tr.linken = true
			end
			if NPC.IsChannellingAbility(h) then
				local ch_ab = NPC.GetChannellingAbility(h)
				if ch_ab then
					local ch_nm = Ability.GetName(ch_ab)
					local ch_st = (Ability.GetChannelStartTime and Ability.GetChannelStartTime(ch_ab)) or 0
					if ch_nm == "item_tpscroll" or ch_nm == "tinker_keen_teleport" then
						tr.channel_tp = true
						if tr.tp_end <= now and ch_st > 0 then
							local def_tp = (ch_nm == "item_tpscroll" and NPC.GetItem(h, "item_travel_boots_2")) and 2.0 or 3.0
							if (ch_st + def_tp) > now then
								tr.tp_end = ch_st + def_tp
							end
						end
					end
					if K.CHANNELS[ch_nm] then
						tr.channel_spell = true
						if H.ss_enemy_skill_allowed(ch_nm) then
							tr.ss_channel_spell = true
						end
						if ch_st > 0 then
							local cdur = Ability.GetLevelSpecialValueFor(ch_ab, "channel_time")
							if not cdur or cdur <= 0 then
								cdur = Ability.GetLevelSpecialValueFor(ch_ab, "duration")
							end
							if cdur and cdur > 0 and (ch_st + cdur) > now then
								tr.channel_end = math.max(tr.channel_end, ch_st + cdur)
							end
						end
					end
				end
			else
				local np_tp = tr.np_tp
				if np_tp and Ability.IsInAbilityPhase(np_tp) then
					tr.channel_tp = true
					local cst = (Ability.GetCastStartTime and Ability.GetCastStartTime(np_tp)) or 0
					local cp_np = Ability.GetCastPoint(np_tp) or 3.0
					if cp_np <= 0 then cp_np = 3.0 end
					if cst > 0 and (cst + cp_np) > now then
						tr.tp_end = math.max(tr.tp_end, cst + cp_np)
					end
				end
			end
			if tr.channel_tp then
				tr.last_tp_at = now
				if tr.tp_end <= now then
					for _, tp_st in pairs(state.tp_starts) do
						if tp_st.hero == h and (tp_st.end_at or 0) > now then
							tr.tp_end = math.max(tr.tp_end, tp_st.end_at)
						end
					end
				end
				if tr.tp_end <= now then
					for _, tp_s in pairs(state.tp_spots) do
						if tp_s.hero == h and (tp_s.end_at or 0) > now then
							tr.tp_end = math.max(tr.tp_end, tp_s.end_at)
						end
					end
				end
				if tr.tp_end <= now then
					if not tr.tp_first_seen then tr.tp_first_seen = now end
					local def_tp = NPC.GetItem(h, "item_travel_boots_2") and 2.0 or 3.0
					tr.tp_end = tr.tp_first_seen + def_tp
				end
			else
				tr.tp_first_seen = nil
			end
			if now - (tr.escape_at or 0) >= 0.12 then
				tr.escape_at = now
				local btn = H.scan_enemy_buttons(h)
				tr.ready_escape = btn.ready_escape
				tr.ready_dispel = btn.ready_dispel
				tr.ready_mobility = btn.ready_mobility
				tr.ready_ab_mobility = btn.ready_ab_mobility
				tr.ready_item_mobility = btn.ready_item_mobility
				tr.ready_bkb_immune = btn.ready_bkb_immune
				tr.ready_ab_bkb = btn.ready_ab_bkb
				tr.ready_item_bkb = btn.ready_item_bkb
				tr.ready_ab_dispel = btn.ready_ab_dispel
				tr.ready_item_dispel = btn.ready_item_dispel
				tr.ready_reflect = btn.ready_reflect
			end
			if tr.cyclone_end > now and state.tornado_flight and state.tornado_flight.target == h then
				state.tornado_flight = nil
			end
		end
	end
	if state.tornado_flight and state.tornado_flight.cast_pos and state.tornado_flight.dir_x then
		local tf = state.tornado_flight
		local tf_tr = tf.target and state.enemies[tf.target] or nil
		if tf_tr and not tf_tr.dormant and (tf_tr.cyclone_end or 0) <= now and (tf_tr.landing_end or 0) <= now then
			local tp_live = H.target_pos(tf.target, tf_tr)
			if tp_live then
				local rx, ry = tp_live.x - tf.cast_pos.x, tp_live.y - tf.cast_pos.y
				local proj = rx * tf.dir_x + ry * tf.dir_y
				local perp = math.abs(rx * tf.dir_y - ry * tf.dir_x)
				local traveled = math.max(0, (now - (tf.cast_at or now)) * 1000)
				if (now >= (tf.cast_at or now) + 0.12) and (proj < traveled - 210 or perp > 265 or proj > (tf.max_d or 2000) + 180) then
					if not tf.from_auto and not tf_tr.invuln then
						state.tornado_missed = { target = tf.target, until_at = now + 2.0 }
					end
					state.tornado_flight = nil
				end
			end
		end
	end
	if state.tornado_flight and now >= (state.tornado_flight.expire_at or 0) then
		local tf = state.tornado_flight
		local tf_tr = tf.target and state.enemies[tf.target] or nil
		if not tf.from_auto and tf.target and tf_tr and (tf_tr.cyclone_end or 0) <= now and (tf_tr.landing_end or 0) <= now and not tf_tr.invuln then
			state.tornado_missed = { target = tf.target, until_at = now + 2.0 }
		end
		state.tornado_flight = nil
	end
	if state.auto_tornado_corridor and now >= (state.auto_tornado_corridor.until_at or 0) then
		state.auto_tornado_corridor = nil
	end
	if state.tornado_missed then
		local tm_tr = state.tornado_missed.target and state.enemies[state.tornado_missed.target] or nil
		if now >= (state.tornado_missed.until_at or 0) or (tm_tr and (tm_tr.cyclone_end or 0) > now) then
			state.tornado_missed = nil
		end
	end
	if state.active_emp and now >= (state.active_emp.explode_at or 0) then
		state.active_emp = nil
	end
	if state.active_meteor and now >= (state.active_meteor.end_at or 0) then
		state.active_meteor = nil
	end
	if state.active_ss and now >= (state.active_ss.end_at or 0) then
		state.active_ss = nil
	end
	if state.active_blast and now >= (state.active_blast.end_at or 0) then
		state.active_blast = nil
	end
	if state.active_hammer and now >= (state.active_hammer.stun_end or 0) then
		state.active_hammer = nil
	end
	if state.active_scepter_wall and now >= (state.active_scepter_wall.end_at or 0) then
		state.active_scepter_wall = nil
	end
	local fog_win = ui.fog_combo_time:Get()
	for k, tr in pairs(state.enemies) do
		if not seen[k] then
			local alive = k and Entity.IsNPC(k) and Entity.IsAlive(k) and not NPC.IsWaitingToSpawn(k)
			local flight = state.tornado_flight and state.tornado_flight.target == k and state.tornado_flight.expire_at > now
			local keep = alive and not tr.fog_escaped and (
				(tr.cyclone_end or 0) > now
				or (tr.disable_end or 0) > now
				or flight
				or ((now - (tr.last_seen_at or 0)) <= fog_win)
			)
			if keep then
				if not tr.dormant then
					local fvx = (math.abs(tr.vx or 0) > 15 or math.abs(tr.vy or 0) > 15) and tr.vx or (tr.last_move_vx or 0)
					local fvy = (math.abs(tr.vx or 0) > 15 or math.abs(tr.vy or 0) > 15) and tr.vy or (tr.last_move_vy or 0)
					if tr.last_fwd_x and tr.last_fwd_y then
						local fnx, fny, flen = H.norm2d(fvx, fvy)
						if flen >= 40 and (fnx * tr.last_fwd_x + fny * tr.last_fwd_y) < 0.65 then
							local fspd = math.min(flen, (tr.ms and tr.ms > 40) and tr.ms or flen)
							fvx = tr.last_fwd_x * fspd
							fvy = tr.last_fwd_y * fspd
						end
					end
					tr.fog_vx = fvx
					tr.fog_vy = fvy
				end
				tr.dormant = true
				tr.vx = tr.vx * 0.5
				tr.vy = tr.vy * 0.5
			else
				state.enemies[k] = nil
			end
		end
	end
	for h, mem in pairs(state.enemy_hp_mem) do
		if not h or not Entity.IsNPC(h) or not Entity.IsAlive(h) or (now - (mem.at or 0)) > 60.0 then
			state.enemy_hp_mem[h] = nil
		end
	end
end

function H.predict_enemy_pos(target, seconds, now, opts)
	if not target then return nil end
	local tr = state.enemies[target]
	local pos = H.target_pos(target, tr)
	if not pos then return nil end
	if not tr or seconds <= 0.03 then return pos end
	if tr.cyclone_end > now or tr.invuln or tr.out_of_game then
		return pos
	end
	if tr.dormant then
		local fog_el = now - (tr.last_seen_at or 0)
		if fog_el > 1.25 then
			return pos
		end
		local fnx, fny, flen = H.norm2d(tr.fog_vx or 0, tr.fog_vy or 0)
		if flen >= 45 then
			local use_spd = math.min(flen, (tr.ms or 300) > 40 and tr.ms * 1.02 or flen)
			local fog_cap = (opts and opts.fog_cap) or 1.15
			local allow_det = (opts == nil) or (opts.allow_detour ~= false)
			local ext_t = math.min(fog_cap, math.max(0, fog_el + math.max(0, seconds - math.max(0, (tr.disable_end or 0) - now))))
			if ext_t > 0.02 then
				local raw = Vector(pos.x + fnx * use_spd * ext_t, pos.y + fny * use_spd * ext_t, pos.z)
				return H.clamp_traversable(pos, raw, target, allow_det)
			end
		end
		return pos
	end
	local flight_cap = nil
	if state.tornado_flight and state.tornado_flight.target == target and state.tornado_flight.hit_at > now then
		flight_cap = math.max(0, state.tornado_flight.hit_at - now)
	end
	local pred_t = flight_cap and math.min(seconds, flight_cap) or seconds
	local disable_rem = math.max(0, (tr.disable_end or 0) - now)
	local move_t = math.max(0, pred_t - disable_rem)
	local out = pos
	local emp = state.active_emp
	local emp_drag = (emp and emp.drag_speed and emp.drag_speed > 0) and emp.drag_speed or 150
	local emp_pull_live = emp ~= nil and emp.shard == true and emp.pos ~= nil and emp.explode_at > now and not tr.immune
	local emp_start_in = emp_pull_live and H.dist2d(pos, emp.pos) <= 675
	local emp_in_vel = emp_start_in and (now - (emp.cast_at or 0)) >= 0.15
	if tr.is_hex then
		local hex_rem = math.max(0, (tr.hex_end or 0) - now)
		local nx, ny, vlen = H.norm2d(tr.vx, tr.vy)
		if vlen > 20 then
			if hex_rem > 0 and pred_t > hex_rem then
				local t_slow = math.min(pred_t, hex_rem)
				local t_norm = pred_t - t_slow
				local d1 = math.min(140, tr.ms) * t_slow
				local d2 = (tr.normal_speed or 320) * t_norm
				out = Vector(pos.x + nx * (d1 + d2), pos.y + ny * (d1 + d2), pos.z)
			else
				local spd = math.min(140, tr.ms)
				out = Vector(pos.x + nx * spd * pred_t, pos.y + ny * spd * pred_t, pos.z)
			end
		end
	elseif move_t > 0.02 then
		local is_forced_p = (tr.forced_move_end or 0) > now or (not tr.dormant and Entity.IsNPC(target) and NPC.HasModifier(target, "modifier_spirit_breaker_charge_of_darkness") == true)
		local is_stopped_p = (not tr.dormant) and Entity.IsNPC(target) and (not is_forced_p)
			and ((not NPC.IsRunning(target)) or NPC.IsAttacking(target) or H.is_hero_channelling(target))
		if not is_stopped_p then
			local rvx, rvy = tr.vx or 0, tr.vy or 0
			if emp_in_vel then
				local px_e, py_e, pd_e = H.norm2d(emp.pos.x - pos.x, emp.pos.y - pos.y)
				if pd_e > 5 then
					rvx = rvx - px_e * emp_drag
					rvy = rvy - py_e * emp_drag
				end
			end
			local nx, ny, vlen = H.norm2d(rvx, rvy)
			if vlen < 25 and not tr.dormant and Entity.IsNPC(target) and NPC.IsRunning(target) then
				local fx, fy = H.hero_forward_2d(target)
				if fx and fy then
					nx, ny, vlen = fx, fy, (tr.ms or NPC.GetMoveSpeed(target) or 300)
				end
			end
			local eff_move_t = move_t
			if vlen >= 25 and not tr.dormant and Entity.IsNPC(target) then
				local tfx, tfy = H.hero_forward_2d(target)
				local turning = NPC.IsTurning(target) == true
				if tfx and tfy then
					local dot_f = nx * tfx + ny * tfy
					if turning or dot_f < 0.72 then
						if dot_f < 0.25 and NPC.IsRunning(target) then
							nx, ny = tfx, tfy
						else
							nx, ny = H.norm2d(nx * 0.35 + tfx * 0.65, ny * 0.35 + tfy * 0.65)
						end
						eff_move_t = eff_move_t * ((now < (tr.zigzag_until or 0)) and 0.45 or 0.60)
					elseif now < (tr.zigzag_until or 0) then
						eff_move_t = eff_move_t * 0.58
					end
				elseif now < (tr.zigzag_until or 0) then
					eff_move_t = eff_move_t * 0.58
				end
			end
			if vlen >= 25 then
				local use_spd = math.min(vlen, tr.ms > 40 and tr.ms * 1.05 or vlen)
				out = Vector(pos.x + nx * use_spd * eff_move_t, pos.y + ny * use_spd * eff_move_t, pos.z)
			end
		end
	end
	if emp_pull_live then
		local ex, ey, de = H.norm2d(emp.pos.x - out.x, emp.pos.y - out.y)
		if de > 5 and (de <= 675 or emp_start_in) then
			local pull_t = math.min(pred_t, emp.explode_at - now)
			if de > 675 then
				pull_t = math.min(pull_t, 0.40)
			end
			local step = math.min(de, emp_drag * pull_t)
			out = Vector(out.x + ex * step, out.y + ey * step, out.z)
		end
	end
	return out
end

function H.predict_intercept(me, target, proj_speed, cast_delay, now)
	local my_pos = Entity.GetAbsOrigin(me)
	local t_pos = H.target_pos(target, state.enemies[target])
	if not my_pos or not t_pos then return t_pos, cast_delay end
	local d = H.dist2d(my_pos, t_pos)
	local t = math.min(1.05, cast_delay + d / proj_speed)
	local pred_opts = { fog_cap = 0.68, allow_detour = false }
	for _ = 1, 2 do
		local p = H.predict_enemy_pos(target, t, now, pred_opts)
		if p then
			d = H.dist2d(my_pos, p)
			t = math.min(1.05, cast_delay + d / proj_speed)
		end
	end
	local p = H.predict_enemy_pos(target, t, now, pred_opts) or t_pos
	p = H.clamp_traversable(t_pos, p, target, false) or t_pos
	local tr = state.enemies[target]
	local _, _, vlen_i = 0, 0, 0
	if tr then
		_, _, vlen_i = H.norm2d(tr.vx or 0, tr.vy or 0)
	end
	local erratic = tr ~= nil and (
		tr.dormant
		or now < (tr.zigzag_until or 0)
		or (not tr.dormant and Entity.IsNPC(target) and NPC.IsTurning(target))
		or vlen_i > 580
	)
	local max_shift = erratic and 205 or 310
	local shift = H.dist2d(t_pos, p)
	if shift > max_shift then
		local sx, sy = H.norm2d(p.x - t_pos.x, p.y - t_pos.y)
		p = Vector(t_pos.x + sx * max_shift, t_pos.y + sy * max_shift, t_pos.z)
		p = H.clamp_traversable(t_pos, p, target, false) or p
	end
	if erratic and H.dist2d(my_pos, t_pos) >= 160 then
		local ux, uy = H.norm2d(t_pos.x - my_pos.x, t_pos.y - my_pos.y)
		local px, py = H.norm2d(p.x - my_pos.x, p.y - my_pos.y)
		if (ux * px + uy * py) < 0.76 then
			p = Vector(t_pos.x + (p.x - t_pos.x) * 0.45, t_pos.y + (p.y - t_pos.y) * 0.45, t_pos.z)
		end
	end
	return p, t
end

function H.cluster_aim(me, target, base_pos, aoe_rad, max_shift_ratio, cc_only, avoid_locks)
	if not base_pos or not target then return base_pos end
	if ui.aoe_cluster and not ui.aoe_cluster:Get() then return base_pos end
	local tp = H.target_pos(target, state.enemies[target])
	if not tp then return base_pos end
	local now = (cc_only or avoid_locks) and GameRules.GetGameTime() or 0
	local sr = max_shift_ratio or 0.48
	local best = base_pos
	local best_d = math.huge
	for h, htr in pairs(state.enemies) do
		if h ~= target and htr and not htr.dormant and not htr.invuln and not htr.out_of_game
			and Entity.IsNPC(h) and Entity.IsAlive(h) and not Entity.IsDormant(h)
			and Entity.IsHero(h) and not NPC.IsIllusion(h)
		then
			local lock_skip = avoid_locks and (
				(htr.teamfight_lock_end or 0) > now + 0.10
				or (htr.hard_lock_end or 0) > now + 0.10
				or htr.taunted
				or (htr.curse_end or 0) > now + 0.10
				or NPC.HasModifier(h, "modifier_legion_commander_duel")
			)
			local cc_ok = (not lock_skip) and ((not cc_only)
				or (htr.disable_end or 0) > now + 0.25
				or (htr.cyclone_end or 0) > now
				or htr.ice_walled == true
				or (htr.ms or 300) <= 240)
			if cc_ok then
				local hp = Entity.GetAbsOrigin(h)
				if hp then
					local d2 = H.dist2d(base_pos, hp)
					if d2 <= aoe_rad * 1.75 and d2 < best_d then
						local mid = Vector((base_pos.x + hp.x) * 0.5, (base_pos.y + hp.y) * 0.5, base_pos.z)
						if H.dist2d(mid, base_pos) <= aoe_rad * sr and H.dist2d(mid, tp) <= aoe_rad * (sr + 0.12) then
							best = mid
							best_d = d2
						end
					end
				end
			end
		end
	end
	return best
end

function H.wall_terrain_score(aim_pos, wall_dx, wall_dy)
	if not GridNav or type(GridNav.IsTraversable) ~= "function" then return 0 end
	local score = 0
	for _, s in ipairs({ -180, -90, 90, 180 }) do
		local pt = Vector(aim_pos.x + wall_dx * s, aim_pos.y + wall_dy * s, aim_pos.z)
		if GridNav.IsTraversable(pt) then score = score + 1 end
	end
	return score
end

function H.ice_wall_cast_lead(me)
	return H.clamp(NetChannel.GetAvgLatency() * 0.5 + 0.06, 0.07, 0.16)
end

function H.ice_wall_target_point(me, target, aim_pos, tr, now, for_cast)
	if target and tr and not tr.dormant and not tr.invuln
		and (tr.cyclone_end or 0) <= now and (tr.disable_end or 0) <= now + 0.12
	then
		local _, _, vlen = H.norm2d(tr.vx, tr.vy)
		if vlen >= 45 then
			local lead_t = for_cast and H.ice_wall_cast_lead(me) or (H.ice_wall_cast_lead(me) + 0.12)
			return H.predict_enemy_pos(target, lead_t, now) or aim_pos
		end
	end
	return (target and H.target_pos(target, tr)) or aim_pos
end

function H.ice_wall_proj(me, pt, fx, fy)
	if not me or not pt then return nil, nil end
	local cfx, cfy = H.hero_forward_2d(me)
	local ufx = fx or cfx
	local ufy = fy or cfy
	if not ufx or not ufy then return nil, nil end
	local mp = Entity.GetAbsOrigin(me)
	local drift = 0
	if NPC.IsRunning(me) and state.wall_turn and state.wall_turn.mode == "approach" and cfx and cfy then
		local one_way = H.clamp(NetChannel.GetAvgLatency() * 0.5, 0.01, 0.035)
		drift = math.min(16, (NPC.GetMoveSpeed(me) or 320) * one_way)
	end
	local mx = mp.x + (cfx or ufx) * drift
	local my = mp.y + (cfy or ufy) * drift
	local dx, dy = pt.x - mx, pt.y - my
	local pf = dx * ufx + dy * ufy
	local pr = math.abs(dx * (-ufy) + dy * ufx)
	return pf, pr
end

function H.ice_wall_hits_point(me, pt, loose)
	local pf, pr = H.ice_wall_proj(me, pt)
	if not pf then return false end
	if loose then
		return pf >= 95 and pf <= 265 and pr <= 610
	end
	return pf >= 105 and pf <= 250 and pr <= 585
end

function H.ice_wall_hits_now(me, aim_pos, loose)
	return H.ice_wall_hits_point(me, aim_pos, loose)
end

function H.ice_wall_centered_now(me, pt, ax, ay)
	if not me or not pt then return false end
	if NPC.IsTurning(me) then return false end
	local cfx, cfy = H.hero_forward_2d(me)
	if not cfx then return false end
	local pf, pr = H.ice_wall_proj(me, pt, cfx, cfy)
	if not pf then return false end
	return pf >= 110 and pf <= 245 and pr <= 580
end

function H.preferred_wall_axis(target, tr, now)
	local ab = state.active_blast
	if ab and (not target or ab.target == target) and now < (ab.end_at or 0) + 0.25 and ab.dir_x then
		return ab.dir_x, ab.dir_y, 5.5
	end
	local am = state.active_meteor
	if am and now < (am.end_at or 0) and am.dir_x then
		return am.dir_x, am.dir_y, 5.0
	end
	if tr and not tr.dormant and not tr.invuln and (tr.cyclone_end or 0) <= now and (tr.disable_end or 0) <= now + 0.15 then
		local vx, vy, vlen = H.norm2d(tr.vx, tr.vy)
		if vlen >= 45 then
			return vx, vy, 3.5
		end
	end
	return nil, nil, 0
end

function H.score_ice_wall_dir(me, mp, target, aim_pos, fx, fy, now, lead)
	local score = H.wall_terrain_score(aim_pos, -fy, fx) * 0.35
	local tr = target and state.enemies[target] or nil
	if target and tr then
		local p0 = H.predict_enemy_pos(target, lead, now) or aim_pos
		local cur = p0
		local damp = 1.0
		for _, t_off in ipairs({ 0.0, 0.25, 0.50, 0.75, 1.00 }) do
			if t_off > 0 then
				local pred = H.predict_enemy_pos(target, lead + t_off, now)
				if pred then
					cur = Vector(cur.x + (pred.x - cur.x) * damp, cur.y + (pred.y - cur.y) * damp, pred.z)
				end
			end
			local dx, dy = cur.x - mp.x, cur.y - mp.y
			local pf = dx * fx + dy * fy
			local pr = math.abs(dx * (-fy) + dy * fx)
			if pf >= 132 and pf <= 268 and pr <= 550 then
				score = score + 1.0
				if pf >= 165 and pf <= 235 then
					score = score + 0.5
				end
				damp = 0.45
			end
		end
	end
	for h, htr in pairs(state.enemies) do
		if h ~= target and Entity.IsHero(h) and not NPC.IsIllusion(h) and H.is_target_fog_valid(h, me, now) then
			local hp = H.predict_enemy_pos(h, lead, now) or H.target_pos(h, htr)
			if hp then
				local dx, dy = hp.x - mp.x, hp.y - mp.y
				local pf = dx * fx + dy * fy
				local pr = math.abs(dx * (-fy) + dy * fx)
				if pf >= 132 and pf <= 268 and pr <= 550 then
					score = score + 2.0
				end
			end
		end
	end
	return score
end

function H.compute_ice_wall_dir(me, target, aim_pos, locked_side, now)
	local mp = Entity.GetAbsOrigin(me)
	local ux, uy, d = H.norm2d(aim_pos.x - mp.x, aim_pos.y - mp.y)
	if d <= 0.1 then return nil, nil, 0 end
	now = now or GameRules.GetGameTime()
	local tr = target and state.enemies[target] or nil
	local ax, ay, aw = H.preferred_wall_axis(target, tr, now)
	local runway_fx, runway_fy = nil, nil
	if ax then
		local px, py = -ay, ax
		local dx, dy = aim_pos.x - mp.x, aim_pos.y - mp.y
		local signed_perp = dx * px + dy * py
		local along = math.abs(dx * ax + dy * ay)
		local perp_min = (locked_side == 3) and 130 or 140
		local perp_max = (locked_side == 3) and 270 or 260
		local along_max = (locked_side == 3) and 490 or 460
		if math.abs(signed_perp) >= perp_min and math.abs(signed_perp) <= perp_max and along <= along_max then
			local sgn = (signed_perp >= 0) and 1 or -1
			runway_fx, runway_fy = px * sgn, py * sgn
			if locked_side == 3 then
				return runway_fx, runway_fy, 3
			end
		end
	end
	if d <= 240 and not runway_fx then
		return ux, uy, 0
	end
	local max_d = 615
	if d > max_d then return nil, nil, 0 end
	local c = H.clamp(200 / d, -0.98, 0.98)
	local s = math.sqrt(math.max(0, 1 - c * c))
	local rx, ry = -uy, ux
	local f1x, f1y = ux * c + rx * s, uy * c + ry * s
	local f2x, f2y = ux * c - rx * s, uy * c - ry * s
	if locked_side == 1 then return f1x, f1y, 1 end
	if locked_side == 2 then return f2x, f2y, 2 end
	local lead = H.ice_wall_cast_lead(me)
	local cfx, cfy = H.hero_forward_2d(me)
	local cands = {
		{ x = f1x, y = f1y, side = 1 },
		{ x = f2x, y = f2y, side = 2 },
	}
	if runway_fx then
		cands[#cands + 1] = { x = runway_fx, y = runway_fy, side = 3 }
	end
	local best_c, best_sc = cands[1], -math.huge
	for _, cd in ipairs(cands) do
		local sc = H.score_ice_wall_dir(me, mp, target, aim_pos, cd.x, cd.y, now, lead)
		if ax then
			sc = sc + math.abs((-cd.y) * ax + cd.x * ay) * (aw * 1.4)
			local fwd_ext = (mp.x + 200 * cd.x - aim_pos.x) * ax + (mp.y + 200 * cd.y - aim_pos.y) * ay
			if fwd_ext > 0 then
				sc = sc + 4.0
			end
		end
		if cfx then
			sc = sc + (cd.x * cfx + cd.y * cfy) * 4.5
		end
		if H.turn_path_clear(mp, cd.x, cd.y, 75) then
			sc = sc + 1.5
		end
		if sc > best_sc then
			best_sc = sc
			best_c = cd
		end
	end
	return best_c.x, best_c.y, best_c.side
end

function H.align_ice_wall(me, target, aim_pos, tr, now, prealign, max_walk, is_slot)
	if not aim_pos then return "skip" end
	local pt = H.ice_wall_target_point(me, target, aim_pos, tr, now, false)
	local pt_cast = H.ice_wall_target_point(me, target, aim_pos, tr, now, true)
	if not pt or not pt_cast then return "skip" end
	local mp = Entity.GetAbsOrigin(me)
	local ux, uy, d = H.norm2d(pt.x - mp.x, pt.y - mp.y)
	local rooted = NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_ROOTED)
	local no_walk = rooted or (ui.move_style:Get() == 2)
	local ax, ay = H.preferred_wall_axis(target, tr, now)

	if H.ice_wall_centered_now(me, pt_cast, ax, ay) then
		if prealign then
			local wt_h = state.wall_turn
			if not wt_h or wt_h.target ~= target then
				wt_h = { target = target, mode = "turn", side = nil, stand = nil, turn_started_at = nil, approach_started_at = nil, started_at = now, held = false }
				state.wall_turn = wt_h
			else
				wt_h.turn_started_at = nil
				wt_h.approach_started_at = nil
			end
			if NPC.IsRunning(me) and not wt_h.held and H.queue_len() < 2 then
				local player = Players.GetLocal()
				if player then
					Player.HoldPosition(player, me, false, false, false, "ivp_wall")
					wt_h.held = true
				end
			end
			return "wait"
		end
		state.wall_turn = nil
		return "cast"
	end

	local wt = state.wall_turn
	if not wt or wt.target ~= target or (now - wt.started_at > 2.8) then
		wt = {
			target = target,
			mode = nil,
			side = nil,
			stand = nil,
			locked_fx = nil,
			locked_fy = nil,
			lock_until = 0,
			turn_started_at = nil,
			approach_started_at = nil,
			started_at = now,
			held = false,
			flipped = false,
			init_dot = nil,
			best_dot = -2,
			stuck_moveto = false,
		}
		state.wall_turn = wt
	end
	if prealign then
		wt.turn_started_at = nil
		wt.approach_started_at = nil
		wt.init_dot = nil
		wt.best_dot = -2
		wt.stuck_moveto = false
	end

	local mw_lim = is_slot and 1400 or math.max(595, max_walk or 620)
	if no_walk and d > 605 then
		state.wall_turn = nil
		return "skip"
	end

	local kite_on = ui.hitrun:Get() and ui.kiting:Get()
	local keep_on = ui.hitrun:Get() and ui.keep_distance:Get() > 0
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	local keep_r = keep_on and math.min(atk_r - 25, atk_r * (ui.keep_distance:Get() / 100)) or 0
	local app_start = (kite_on or keep_on) and 595 or 555
	local app_max = mw_lim
	local app_dist = (kite_on or keep_on) and math.max(430, math.min(550, keep_r)) or 450

	if not no_walk and ((wt.mode ~= "turn" and d > app_start) or d > app_max) then
		wt.mode = "approach"
		wt.turn_started_at = nil
		wt.side = nil
		wt.held = false
		if not prealign and not is_slot then
			if not wt.approach_started_at then wt.approach_started_at = now end
			if (now - wt.approach_started_at) >= 1.25 and d > app_start + 30 then
				state.wall_turn = nil
				return "skip"
			end
		end
		if not no_walk and not (tr and tr.dormant and not ui.fog_chase:Get()) and now - state.last_move_at >= 0.18 and H.queue_len() < 2 then
			local move_pt = nil
			if d > 1 then
				move_pt = H.clamp_traversable(pt, Vector(pt.x - ux * app_dist, pt.y - uy * app_dist, pt.z))
			else
				move_pt = pt
			end
			NPC.MoveTo(me, move_pt, false, false, false, false, "ivp_wall", false)
			state.last_move_at = now
			state.last_move_pos = H.copy_vec(move_pt)
		end
		return "wait"
	end

	if d < 102 or (wt.mode == "stepout" and d < 130) then
		wt.mode = "stepout"
		wt.turn_started_at = nil
		wt.approach_started_at = nil
		wt.side = nil
		wt.held = false
		if no_walk and not prealign then
			state.wall_turn = nil
			return "cast"
		end
		if not wt.stand or H.dist2d(pt, wt.stand) < 135 then
			local s_pt = nil
			if ax then
				local px, py = -ay, ax
				local p1 = Vector(pt.x + px * 160, pt.y + py * 160, pt.z)
				local p2 = Vector(pt.x - px * 160, pt.y - py * 160, pt.z)
				local t1 = (not GridNav or not GridNav.IsTraversable or GridNav.IsTraversable(p1))
				local t2 = (not GridNav or not GridNav.IsTraversable or GridNav.IsTraversable(p2))
				if t1 and t2 then
					s_pt = H.dist2d(mp, p1) <= H.dist2d(mp, p2) and p1 or p2
				elseif t1 then
					s_pt = p1
				elseif t2 then
					s_pt = p2
				end
			end
			if not s_pt then
				local bx, by = ux, uy
				if d <= 0.1 then
					local cfx, cfy = H.hero_forward_2d(me)
					bx, by = cfx or 1, cfy or 0
				end
				s_pt = H.clamp_traversable(pt, Vector(pt.x - bx * 160, pt.y - by * 160, pt.z))
			end
			wt.stand = s_pt
		end
		if not no_walk and wt.stand and now - state.last_move_at >= 0.16 and H.queue_len() < 2 then
			NPC.MoveTo(me, wt.stand, false, false, false, false, "ivp_wall", false)
			state.last_move_at = now
			state.last_move_pos = wt.stand
		end
		return "wait"
	end

	wt.mode = "turn"
	wt.approach_started_at = nil
	if not prealign and not wt.turn_started_at then
		wt.turn_started_at = now
	end
	local fx, fy, chosen_side = H.compute_ice_wall_dir(me, target, pt, wt.side, now)
	if chosen_side and chosen_side ~= 0 then
		if not wt.side or (wt.side == 3 and chosen_side ~= 3) then
			wt.side = chosen_side
		end
	end
	if fx and wt.locked_fx and wt.locked_fy and now < (wt.lock_until or 0) then
		if (fx * wt.locked_fx + fy * wt.locked_fy) >= 0.78 then
			fx, fy = wt.locked_fx, wt.locked_fy
		end
	elseif fx then
		wt.locked_fx = fx
		wt.locked_fy = fy
		wt.lock_until = now + 0.22
	end
	local cfx, cfy = H.hero_forward_2d(me)
	local dot = (fx and cfx) and (cfx * fx + cfy * fy) or 0
	if not prealign then
		if wt.init_dot == nil then
			wt.init_dot = dot
		end
		if dot > (wt.best_dot or -2) then
			wt.best_dot = dot
		end
	end
	local pf_now, pr_now = H.ice_wall_proj(me, pt_cast)
	if not prealign then
		local turn_elapsed = wt.turn_started_at and (now - wt.turn_started_at) or 0
		local pf_min = (d > 460) and 140 or 108
		if pf_now and pf_now >= pf_min and pf_now <= 248 and pr_now <= 580 then
			if (not NPC.IsTurning(me)) or (dot >= 0.965 and pf_now >= math.max(120, pf_min) and pf_now <= 240) then
				state.wall_turn = nil
				return "cast"
			end
		end
		if turn_elapsed >= 0.30 and (not NPC.IsTurning(me) or dot >= 0.92) and H.ice_wall_hits_point(me, pt_cast, false) then
			state.wall_turn = nil
			return "cast"
		end
		local stalled = turn_elapsed >= 0.24 and ((wt.best_dot or -2) - (wt.init_dot or 0)) < 0.04 and dot < 0.90
		if stalled then
			wt.stuck_moveto = true
		end
		if turn_elapsed >= 0.42 and not wt.flipped and (wt.side == 1 or wt.side == 2) and not H.ice_wall_hits_point(me, pt_cast, true) then
			wt.side = (wt.side == 1) and 2 or 1
			wt.locked_fx = nil
			wt.locked_fy = nil
			wt.lock_until = 0
			wt.flipped = true
			wt.init_dot = nil
			wt.best_dot = -2
			wt.turn_started_at = now
		elseif turn_elapsed >= (is_slot and 0.85 or 0.50) then
			if (not NPC.IsTurning(me) or dot >= 0.88) and H.ice_wall_hits_point(me, pt_cast, true) then
				state.wall_turn = nil
				return "cast"
			end
			if is_slot and not no_walk and d <= mw_lim and (now - (wt.started_at or now)) < 2.2 then
				if d > 605 or stalled then
					wt.mode = "approach"
					wt.turn_started_at = nil
					wt.side = nil
					wt.init_dot = nil
					wt.best_dot = -2
					wt.stuck_moveto = false
					if stalled and H.queue_len() < 3 then
						local step_pt = H.clamp_traversable(mp, Vector(mp.x + ux * 130, mp.y + uy * 130, mp.z))
						NPC.MoveTo(me, step_pt, false, false, false, true, "ivp_wall", true)
						state.last_move_at = now
						state.last_move_pos = H.copy_vec(step_pt)
					end
					return "wait"
				else
					wt.turn_started_at = now
				end
			else
				state.wall_turn = nil
				return "skip"
			end
		end
	elseif H.ice_wall_hits_point(me, pt_cast, false) and (not fx or dot >= 0.96) then
		if (NPC.IsRunning(me) or NPC.IsTurning(me)) and not wt.held and H.queue_len() < 4 then
			local player = Players.GetLocal()
			if player then
				Player.HoldPosition(player, me, false, false, true, "ivp_wall")
				wt.held = true
			end
		end
		return "wait"
	end
	if fx then
		wt.held = false
		H.turn_hero_to(me, fx, fy, now, "ivp_turn", 40, wt.stuck_moveto == true)
	end
	return "wait"
end

function H.should_skip_ss_after_tornado_miss(target, tr, now)
	local miss = state.tornado_missed
	if not miss or miss.target ~= target or now >= (miss.until_at or 0) or not tr then
		return false
	end
	local controlled = math.max((tr.cc_end or 0) - now, (tr.disable_end or 0) - now, (tr.hard_lock_end or 0) - now) > 0.50
	if controlled or tr.ice_walled or tr.cold_snapped or (tr.ms or 320) < 275 then
		return false
	end
	local _, _, vlen = H.norm2d(tr.vx, tr.vy)
	return vlen >= 45 or (not tr.dormant and Entity.IsNPC(target) and NPC.IsRunning(target))
end

function H.should_skip_delayed_after_tornado_fail(target, tr, now, wave)
	if not target or not tr then return false end
	local miss = state.tornado_missed
	local missed = miss ~= nil and miss.target == target and now < (miss.until_at or 0)
	local skipped = wave ~= nil and wave.tornado_skipped_at ~= nil and (now - wave.tornado_skipped_at) <= 2.0
	if not missed and not skipped then
		return false
	end
	if (tr.cyclone_end or 0) > now or (tr.landing_end or 0) > now then
		return false
	end
	local controlled = math.max((tr.cc_end or 0) - now, (tr.disable_end or 0) - now, (tr.hard_lock_end or 0) - now) > 0.50
	if controlled or tr.ice_walled or tr.cold_snapped or tr.channel_tp or tr.channel_spell or (tr.ms or 320) < 265 then
		return false
	end
	if tr.dormant then
		return true
	end
	local _, _, vlen = H.norm2d(tr.vx, tr.vy)
	return vlen >= 40 or (Entity.IsNPC(target) and NPC.IsRunning(target)) or tr.ready_mobility == true
end

function H.caster_has_reposition_ready(caster)
	if not caster or not Entity.IsNPC(caster) or not Entity.IsAlive(caster) or Entity.IsDormant(caster) then return false end
	if NPC.IsStunned(caster) or NPC.HasState(caster, Enum.ModifierState.MODIFIER_STATE_HEXED) or NPC.HasState(caster, Enum.ModifierState.MODIFIER_STATE_MUTED) then
		return false
	end
	local mana = NPC.GetMana(caster) or 0
	for _, nm in ipairs({ "item_force_staff", "item_hurricane_pike", "item_blink", "item_overwhelming_blink", "item_swift_blink", "item_arcane_blink" }) do
		local it = NPC.GetItem(caster, nm)
		if it and Ability.GetCooldown(it) <= 0.1 and (Ability.GetManaCost(it) or 0) <= mana then
			return true
		end
	end
	return false
end

function H.lasso_ss_aim(me, target, tr, now, allow_detour)
	local tp = target and H.target_pos(target, tr) or nil
	if not tp or not tr or (tr.lasso_end or 0) <= now then return nil, false, false end
	local l_rem = tr.lasso_end - now
	local l_el = tr.lasso_since and (now - tr.lasso_since) or 0
	local caster = tr.lasso_caster
	local caster_ok = caster ~= nil and Entity.IsNPC(caster) and Entity.IsAlive(caster) and not Entity.IsDormant(caster)
	local lat = NetChannel.GetAvgLatency()
	local ss_t = H.action_delay(me, "sun_strike", 0) + math.min(lat, 0.08) * 0.35
	local vx, vy, vlen = H.norm2d(tr.vx, tr.vy)
	local bat_locked = caster_ok and (
		NPC.IsStunned(caster)
		or NPC.HasState(caster, Enum.ModifierState.MODIFIER_STATE_ROOTED)
		or NPC.HasState(caster, Enum.ModifierState.MODIFIER_STATE_HEXED)
		or NPC.HasState(caster, Enum.ModifierState.MODIFIER_STATE_NIGHTMARED)
	)
	local bat_force = caster_ok and (not bat_locked) and H.caster_has_reposition_ready(caster)
	local bat_running = caster_ok and (not bat_locked) and (NPC.IsRunning(caster) == true)
	local bat_turning = caster_ok and (not bat_locked) and (NPC.IsTurning(caster) == true)
	local bat_firefly = caster_ok and NPC.HasModifier(caster, "modifier_batrider_firefly") == true
	local bat_ms = caster_ok and (NPC.GetMoveSpeed(caster) or 0) or 0
	if vlen < 30 and not bat_running then
		local ok_still = (l_rem >= 1.55) and (bat_locked or (l_el >= 0.55 and not bat_force))
		return tp, ok_still, true
	end
	local dx, dy, spd = vx, vy, vlen
	if vlen < 35 and caster_ok then
		local bfx, bfy = H.hero_forward_2d(caster)
		if bfx and bfy then
			dx, dy = bfx, bfy
			spd = bat_ms > 100 and bat_ms or 340
		end
	elseif bat_ms > 100 then
		spd = math.min(vlen, bat_ms * 1.08)
	end
	local drag_t = math.min(ss_t, l_rem)
	local out = Vector(tp.x + dx * spd * drag_t, tp.y + dy * spd * drag_t, tp.z)
	if not bat_firefly then
		out = H.clamp_traversable(tp, out, nil, allow_detour)
	end
	local ok_drag = (l_rem >= 1.55) and (l_el >= 0.55) and (not bat_force) and (not bat_turning)
		and vlen >= 120 and H.enemy_motion_steady(tr, now)
	return out, ok_drag, false
end

function H.sun_strike_aim(me, target, tr, now, allow_detour)
	local tp = H.target_pos(target, tr)
	if not tp then return nil end
	local pred_opts = (allow_detour == false) and { allow_detour = false } or nil
	local lat = NetChannel.GetAvgLatency()
	local ss_t = H.action_delay(me, "sun_strike", 0) + math.min(lat, 0.08) * 0.35
	local ab = state.active_blast
	local live_kb_rem = (tr ~= nil) and math.max(0, (tr.blast_kb_end or 0) - now) or 0
	local ab_stale = ab ~= nil and tr ~= nil and (not tr.dormant) and (tr.cyclone_end or 0) <= now and now > (ab.hit_at or 0) + 0.35 and live_kb_rem <= 0.05
	local has_ab = ab ~= nil and (not ab_stale) and ab.target == target and now < (ab.end_at or 0)
	if not tr or tr.cyclone_end > now or tr.invuln then
		if tr and tr.cyclone_end > now and has_ab and (ab.hit_at or 0) + 0.35 >= tr.cyclone_end then
			local sr_c = H.status_resist_factor(target)
			local dur_c = math.max(0.1, (ab.kb_dur or H.blast_knockback_dur(me)) * sr_c)
			local hit_c = math.max(ab.hit_at or tr.cyclone_end, tr.cyclone_end)
			local t_to_c = math.max(0, (now + ss_t) - hit_c)
			local kb_c = H.blast_dist_between(dur_c, 0, t_to_c)
			local out_c = Vector(tp.x + ab.dir_x * kb_c, tp.y + ab.dir_y * kb_c, tp.z)
			out_c = H.apply_emp_pull(out_c, tr, hit_c + dur_c, now + ss_t)
			return H.clamp_traversable(tp, out_c, target, allow_detour)
		end
		return tp
	end
	if state.tornado_flight and state.tornado_flight.target == target and state.tornado_flight.hit_at > now then
		local fl_t = math.max(0, state.tornado_flight.hit_at - now)
		return H.predict_enemy_pos(target, fl_t, now, pred_opts) or tp
	end
	local sw = state.active_scepter_wall
	local sw_phase = H.scepter_wall_state(me, target, tr, now)
	local sw_forming = (sw_phase == "forming") and sw ~= nil
	if live_kb_rem > 0.05 or has_ab then
		local rem_kb = 0
		local kb_dx, kb_dy = 0, 0
		local sr_f = H.status_resist_factor(target)
		local base_dur = (has_ab and ab.kb_dur) or H.blast_knockback_dur(me)
		local eff_dur = math.max(0.1, base_dur * sr_f)
		local kb_end_t = now
		local vnx, vny, vlen = H.norm2d(tr.vx, tr.vy)
		if live_kb_rem > 0.05 and vlen >= 40 then
			kb_dx, kb_dy = vnx, vny
		elseif has_ab and (ab.dir_x ~= 0 or ab.dir_y ~= 0) then
			kb_dx, kb_dy = ab.dir_x, ab.dir_y
		elseif vlen >= 25 then
			kb_dx, kb_dy = vnx, vny
		end
		local out = tp
		if live_kb_rem > 0.05 then
			eff_dur = math.max(eff_dur, live_kb_rem)
			local elapsed = math.max(0, eff_dur - live_kb_rem)
			rem_kb = H.blast_dist_between(eff_dur, elapsed, elapsed + ss_t)
			kb_end_t = tr.blast_kb_end
			out = Vector(tp.x + kb_dx * rem_kb, tp.y + kb_dy * rem_kb, tp.z)
		elseif has_ab then
			local hit_t = math.max(ab.hit_at or now, now)
			local t_to = math.max(0, (now + ss_t) - hit_t)
			rem_kb = H.blast_dist_between(eff_dur, 0, t_to)
			kb_end_t = hit_t + eff_dur
			local base_p = H.apply_emp_pull(tp, tr, now, math.min(hit_t, now + ss_t))
			out = Vector(base_p.x + kb_dx * rem_kb, base_p.y + kb_dy * rem_kb, base_p.z)
		end
		out = H.apply_emp_pull(out, tr, math.max(now, kb_end_t), now + ss_t)
		local post_t = math.max(0, ss_t - math.max(0, kb_end_t - now))
		local running_kb = (not tr.dormant) and Entity.IsNPC(target) and NPC.IsRunning(target)
		if running_kb and post_t > 0.05 and not tr.ice_walled and not tr.rooted then
			local fx, fy = H.hero_forward_2d(target)
			local dx, dy = (fx and fy) and fx or kb_dx, (fx and fy) and fy or kb_dy
			local step = math.min(140, 0.28 * post_t * (tr.ms or 310))
			out = Vector(out.x + dx * step, out.y + dy * step, out.z)
		end
		return H.clamp_traversable(tp, out, target, allow_detour)
	end
	if (tr.lasso_end or 0) > now then
		local l_aim = H.lasso_ss_aim(me, target, tr, now, allow_detour)
		return l_aim or tp
	end
	if tr.rooted and (tr.disable_end or 0) >= now + 0.80 then
		return H.clamp_traversable(tp, H.apply_emp_pull(tp, tr, now, now + ss_t), target, allow_detour)
	end
	if tr.ice_walled and (tr.disable_end or 0) <= now then
		local rvx, rvy = tr.vx or 0, tr.vy or 0
		local emp_iw = state.active_emp
		if emp_iw and emp_iw.shard and emp_iw.pos and emp_iw.explode_at > now and not tr.immune
			and H.dist2d(tp, emp_iw.pos) <= 675 and (now - (emp_iw.cast_at or 0)) >= 0.15
		then
			local px_e, py_e, pd_e = H.norm2d(emp_iw.pos.x - tp.x, emp_iw.pos.y - tp.y)
			if pd_e > 5 then
				local edrag = (emp_iw.drag_speed and emp_iw.drag_speed > 0) and emp_iw.drag_speed or 150
				rvx = rvx - px_e * edrag
				rvy = rvy - py_e * edrag
			end
		end
		local vx, vy, vlen = H.norm2d(rvx, rvy)
		if vlen < 20 and not tr.dormant and NPC.IsRunning(target) then
			local fx, fy = H.hero_forward_2d(target)
			if fx then
				vx, vy, vlen = fx, fy, tr.ms or 140
			end
		end
		local walk_out = tp
		if vlen >= 20 then
			local spd = H.clamp(tr.ms or vlen, 75, 220)
			local eff_t = ss_t * (tr.cold_snapped and 0.68 or 0.90)
			walk_out = Vector(tp.x + vx * spd * eff_t, tp.y + vy * spd * eff_t, tp.z)
		end
		walk_out = H.apply_emp_pull(walk_out, tr, now, now + ss_t)
		return H.clamp_traversable(tp, walk_out, target, allow_detour)
	end
	local dis_rem = math.max(0, (tr.disable_end or 0) - now)
	local hard_rem = math.max(0, (tr.hard_lock_end or 0) - now)
	local non_cs_rem = math.max(0, (tr.non_cs_cc_end or 0) - now)
	if tr.cold_snapped and hard_rem <= 0 and non_cs_rem <= 0.05 and dis_rem <= 0.55 then
		local vx, vy, vlen = H.norm2d(tr.vx, tr.vy)
		local tfx, tfy = nil, nil
		if not tr.dormant and Entity.IsNPC(target) then
			tfx, tfy = H.hero_forward_2d(target)
		end
		local recent_move = (tr.last_move_spd or 0) >= 45 and (now - (tr.last_move_at or 0)) <= 0.85
		local spd = vlen
		if vlen < 25 or (dis_rem > 0.02 and recent_move and vlen < (tr.last_move_spd or 0) * 0.65) then
			if recent_move then
				vx, vy = H.norm2d(tr.last_move_vx, tr.last_move_vy)
				if tfx and tfy and (vx * tfx + vy * tfy) > 0.35 then
					vx, vy = H.norm2d(vx * 0.45 + tfx * 0.55, vy * 0.45 + tfy * 0.55)
				end
				vlen = tr.last_move_spd
				spd = math.min(tr.last_move_spd, (tr.ms and tr.ms > 40) and tr.ms or tr.last_move_spd)
			elseif tfx and tfy and NPC.IsRunning(target) then
				vx, vy, vlen = tfx, tfy, (tr.ms and tr.ms > 40) and tr.ms or 240
				spd = vlen
			end
		else
			spd = math.min(vlen, (tr.ms and tr.ms > 40) and tr.ms or vlen)
			if tfx and tfy and (NPC.IsTurning(target) or (vx * tfx + vy * tfy) < 0.72) then
				vx, vy = H.norm2d(vx * 0.45 + tfx * 0.55, vy * 0.45 + tfy * 0.55)
			end
		end
		if vlen < 25 then return tp end
		local mp_s = Entity.GetAbsOrigin(me)
		local d_me = mp_s and H.dist2d(mp_s, tp) or 9999
		local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
		local lead_dist
		if sw_forming then
			local erupt_rem = math.max(0, sw.erupt_at - now)
			local pre_t = math.max(0, math.min(ss_t, erupt_rem) - dis_rem)
			local atk_fac = (d_me <= atk_r + 120) and 0.85 or 0.94
			local post_t = math.max(0, ss_t - erupt_rem - 0.40)
			lead_dist = spd * pre_t * atk_fac + math.min(spd, 145) * post_t
		elseif state.active_meteor and now < state.active_meteor.end_at and H.dist2d(tp, state.active_meteor.pos) <= 520 then
			lead_dist = spd * math.max(0, ss_t - dis_rem) * 0.55
		elseif d_me <= atk_r + 120 then
			lead_dist = spd * math.max(0, ss_t - dis_rem - 0.35) * 0.88
		else
			lead_dist = spd * math.max(0, ss_t - dis_rem) * 0.90
		end
		return H.clamp_traversable(tp, Vector(tp.x + vx * lead_dist, tp.y + vy * lead_dist, tp.z), target, allow_detour)
	end
	if tr.is_hex or (tr.disable_end or 0) > now then
		return H.clamp_traversable(tp, H.predict_enemy_pos(target, ss_t, now, pred_opts) or tp, target, allow_detour)
	end
	local vx, vy, vlen = H.norm2d(tr.vx, tr.vy)
	local tfx, tfy = nil, nil
	local turning = false
	if not tr.dormant and Entity.IsNPC(target) then
		tfx, tfy = H.hero_forward_2d(target)
		turning = NPC.IsTurning(target) == true
	end
	if tr.ms and tr.ms > 30 and tr.ms <= 285 then
		if vlen < 20 and not tr.dormant and Entity.IsNPC(target) and NPC.IsRunning(target) and tfx then
			vx, vy, vlen = tfx, tfy, tr.ms
		end
		if vlen < 20 then return tp end
		local dot_s = tfx and (vx * tfx + vy * tfy) or 1.0
		local bx, by = vx, vy
		if (turning or dot_s < 0.72) and tfx then
			bx, by = H.norm2d(vx * 0.55 + tfx * 0.45, vy * 0.55 + tfy * 0.45)
		end
		local spd_s = math.min(vlen, tr.ms)
		local eff_t = ss_t * ((turning or dot_s < 0.72) and 0.62 or 0.94)
		return H.clamp_traversable(tp, Vector(tp.x + bx * spd_s * eff_t, tp.y + by * spd_s * eff_t, tp.z), target, allow_detour)
	end
	if vlen < 25 then
		if not tr.dormant and Entity.IsNPC(target) and NPC.IsRunning(target) and tfx then
			vx, vy, vlen = tfx, tfy, (tr.ms and tr.ms > 40) and tr.ms or 300
		else
			return tp
		end
	end
	local dot = tfx and (vx * tfx + vy * tfy) or 1.0
	if sw_forming then
		local bx, by = vx, vy
		local turn_fac = 1.0
		if turning or dot < 0.72 then
			bx, by = H.norm2d(vx * 0.5 + (tfx or vx) * 0.5, vy * 0.5 + (tfy or vy) * 0.5)
			turn_fac = 0.72
		end
		local spd_r = math.min(vlen, (tr.ms and tr.ms > 40) and tr.ms or vlen)
		local pre_t = math.min(ss_t, math.max(0, sw.erupt_at - now))
		local post_t = math.max(0, ss_t - pre_t)
		local lead = (spd_r * pre_t * 0.92 + math.min(spd_r, 165) * post_t) * turn_fac
		return H.clamp_traversable(tp, Vector(tp.x + bx * lead, tp.y + by * lead, tp.z), target, allow_detour)
	end
	if turning or dot < 0.72 then
		local bx, by = H.norm2d(vx * 0.5 + (tfx or vx) * 0.5, vy * 0.5 + (tfy or vy) * 0.5)
		local spd = math.min(vlen, (tr.ms and tr.ms > 40) and tr.ms or vlen)
		local lead = spd * ss_t * 0.58
		return H.clamp_traversable(tp, Vector(tp.x + bx * lead, tp.y + by * lead, tp.z), target, allow_detour)
	end
	return H.clamp_traversable(tp, H.predict_enemy_pos(target, ss_t * 0.90, now, pred_opts) or tp, target, allow_detour)
end

function H.point_in_danger_zone(me, pos)
	if not pos then return false, nil, 0 end
	for _, u in ipairs(NPCs.GetAll() or {}) do
		local cmod = NPC.GetModifier(u, "modifier_faceless_void_chronosphere")
			or NPC.GetModifier(u, "modifier_faceless_void_chronosphere_thinker")
		if cmod then
			local cp = Entity.GetAbsOrigin(u)
			if cp then
				local ab = Modifier.GetAbility(cmod)
				local caster = Modifier.GetCaster(cmod)
				local r = ab and Ability.GetLevelSpecialValueFor(ab, "radius") or 0
				if r <= 0 then r = 500 end
				if caster then
					r = r + (NPC.GetModifierProperty(caster, Enum.ModifierFunction.MODIFIER_PROPERTY_AOE_BONUS_CONSTANT) or 0)
				end
				r = r + 85
				if H.dist2d(pos, cp) <= r then
					return true, cp, r
				end
			end
		end
		local bmod = NPC.GetModifier(u, "modifier_enigma_black_hole_thinker")
		if bmod then
			local caster = Modifier.GetCaster(bmod)
			if caster and not Entity.IsSameTeam(me, caster) then
				local cp = Entity.GetAbsOrigin(u)
				if cp and H.dist2d(pos, cp) <= 480 then
					return true, cp, 480
				end
			end
		end
	end
	for _, h in ipairs(Heroes.GetAll() or {}) do
		if Entity.IsAlive(h) and not NPC.IsIllusion(h) and NPC.HasModifier(h, "modifier_faceless_void_chronosphere_freeze") then
			local hp = Entity.GetAbsOrigin(h)
			if hp and H.dist2d(pos, hp) <= 560 then
				return true, hp, 560
			end
		end
	end
	return false, nil, 0
end

function H.aim_for_action(me, id, target, locked_point, now)
	if not target and locked_point then
		if id == "chaos_meteor" then
			local mp = Entity.GetAbsOrigin(me)
			local nx, ny, d = H.norm2d(locked_point.x - mp.x, locked_point.y - mp.y)
			if d > 160 then
				return Vector(locked_point.x - nx * 135, locked_point.y - ny * 135, locked_point.z), nil
			end
		elseif id == "ice_wall" and H.has_quas_scepter(me) then
			local mp = Entity.GetAbsOrigin(me)
			local nx, ny, dl = H.norm2d(locked_point.x - mp.x, locked_point.y - mp.y)
			if dl < 0.001 then
				nx, ny = H.hero_forward_2d(me)
				if not nx then nx, ny = 1, 0 end
			end
			local sp = H.copy_vec(locked_point)
			local iw_ent = NPC.GetAbility(me, K.SPELLS.ice_wall.ability)
			local vr = H.spell_cast_range(me, iw_ent, K.SPELLS.ice_wall, "ice_wall")
			if vr > 100 and ui.move_style:Get() == 2 and H.dist2d(mp, sp) > vr - 25 then
				sp = Vector(mp.x + nx * (vr - 25), mp.y + ny * (vr - 25), locked_point.z)
			end
			local ex, ey = sp.x + nx * 600, sp.y + ny * 600
			return sp, {
				start_pos = sp,
				end_pos = Vector(ex, ey, H.ground_z(ex, ey, sp.z)),
			}
		end
		return locked_point, nil
	end
	if not target then return nil, nil end
	local mp = Entity.GetAbsOrigin(me)
	local tr = state.enemies[target]
	local tp = H.target_pos(target, tr)
	if not tp then return nil, nil end
	local lat = NetChannel.GetAvgLatency()
	if id == "tornado" then
		local p = H.predict_intercept(me, target, 1000, 0.05 + lat, now) or tp
		return H.cluster_aim(me, target, p, 200, 0.30, false, true), nil
	elseif id == "emp" then
		local d = H.action_delay(me, "emp", 0) + lat
		if H.target_is_manaless(target) then
			local mh = H.emp_find_mana_target(me, target, tr, now)
			if mh then
				local p_m = H.predict_enemy_pos(mh, d, now) or Entity.GetAbsOrigin(mh)
				if p_m then
					p_m = H.cluster_aim(me, mh, p_m, 360)
					local emp_ab = NPC.GetAbility(me, "invoker_emp")
					local emp_r = H.spell_cast_range(me, emp_ab, K.SPELLS.emp, "emp")
					local mx_d = math.max(500, emp_r - 15)
					local dx_e, dy_e, de_e = H.norm2d(p_m.x - mp.x, p_m.y - mp.y)
					if de_e > mx_d then
						local cx_e = mp.x + dx_e * mx_d
						local cy_e = mp.y + dy_e * mx_d
						p_m = Vector(cx_e, cy_e, H.ground_z(cx_e, cy_e, p_m.z))
					end
					return p_m, nil
				end
			end
		end
		local p = H.predict_enemy_pos(target, d, now) or tp
		return H.cluster_aim(me, target, p, 360), nil
	elseif id == "sun_strike" then
		return H.sun_strike_aim(me, target, tr, now), nil
	elseif id == "chaos_meteor" then
		local d = H.action_delay(me, "chaos_meteor", 0) + lat
		local m_ent = select(1, H.get_action_entity(me, "chaos_meteor"))
		local m_max_r = math.max(700, H.spell_cast_range(me, m_ent, K.SPELLS.chaos_meteor, "chaos_meteor")) - 15
		local p = tp
		local tnx, tny, tdist = H.norm2d(tp.x - mp.x, tp.y - mp.y)
		local ab = state.active_blast
		local live_kb_rem = tr and math.max(0, (tr.blast_kb_end or 0) - now) or 0
		local ab_stale_m = ab ~= nil and tr ~= nil and (not tr.dormant) and (tr.cyclone_end or 0) <= now and now > (ab.hit_at or 0) + 0.35 and live_kb_rem <= 0.05
		local has_ab = ab ~= nil and (not ab_stale_m) and ab.target == target and now < (ab.end_at or 0)
		local locked_air = tr and (tr.cyclone_end > now or tr.landing_end > now)
		if locked_air then
			p = tp
		elseif state.tornado_flight and state.tornado_flight.target == target and state.tornado_flight.expire_at > now then
			p = H.predict_enemy_pos(target, math.max(0, state.tornado_flight.hit_at - now), now) or tp
		elseif live_kb_rem > 0.05 or has_ab then
			local vnx, vny, vlen = 0, 0, 0
			if tr then
				vnx, vny, vlen = H.norm2d(tr.vx, tr.vy)
			end
			local sr_f = H.status_resist_factor(target)
			local base_dur = (has_ab and ab.kb_dur) or H.blast_knockback_dur(me)
			local eff_dur = math.max(0.1, base_dur * sr_f)
			local rem_kb, kb_dx, kb_dy = 0, 0, 0
			if live_kb_rem > 0.05 and vlen >= 40 then
				kb_dx, kb_dy = vnx, vny
			elseif has_ab and (ab.dir_x ~= 0 or ab.dir_y ~= 0) then
				kb_dx, kb_dy = ab.dir_x, ab.dir_y
			elseif vlen >= 25 then
				kb_dx, kb_dy = vnx, vny
			end
			if live_kb_rem > 0.05 then
				eff_dur = math.max(eff_dur, live_kb_rem)
				local elapsed = math.max(0, eff_dur - live_kb_rem)
				rem_kb = H.blast_dist_between(eff_dur, elapsed, elapsed + d)
			elseif has_ab then
				local hit_t = math.max(ab.hit_at or now, now)
				rem_kb = H.blast_dist_between(eff_dur, 0, math.max(0, (now + d) - hit_t))
			end
			p = Vector(tp.x + kb_dx * rem_kb, tp.y + kb_dy * rem_kb, tp.z)
		else
			local lead_d = d
			local max_shift = 290
			local dis_m = tr and math.max(0, (tr.disable_end or 0) - now) or 0
			if tr and tr.cold_snapped and (tr.non_cs_cc_end or 0) <= now + 0.05 then
				local _, _, cs_v = H.norm2d(tr.vx or 0, tr.vy or 0)
				local cs_run = cs_v >= 110 or (not tr.dormant and Entity.IsNPC(target) and NPC.IsRunning(target))
				local cs_press = H.cold_snap_pressure_active(me, target, tr, now)
				if cs_run and not cs_press then
					lead_d = math.min(d * 0.92, 1.25)
					max_shift = 400
				else
					lead_d = math.min(lead_d, dis_m + (cs_run and 0.78 or 0.45))
					max_shift = 260
				end
			elseif tr and not tr.dormant and Entity.IsNPC(target) and (tr.disable_end or 0) <= now then
				local vx, vy, vlen = H.norm2d(tr.vx, tr.vy)
				local tfx, tfy = H.hero_forward_2d(target)
				local dot_m = (tfx and tfy and vlen >= 25) and (vx * tfx + vy * tfy) or 1.0
				local away_dot = (tdist > 25 and vlen >= 25) and (vx * tnx + vy * tny) or 0
				local is_still_or_busy = vlen < 65 or NPC.IsAttacking(target) or H.is_hero_channelling(target)
				if is_still_or_busy then
					lead_d = d * 0.25
					max_shift = 95
				elseif NPC.IsTurning(target) or dot_m < 0.78 or now < (tr.zigzag_until or 0) then
					lead_d = d * 0.42
					max_shift = 180
				elseif away_dot > 0.35 then
					lead_d = math.min(d * 0.96, 1.32)
					max_shift = 440
				else
					lead_d = math.min(d * 0.80, 1.00)
					max_shift = 320
				end
			end
			p = H.predict_enemy_pos(target, lead_d, now) or tp
			local shift_d = H.dist2d(tp, p)
			if shift_d > max_shift then
				local sx, sy = H.norm2d(p.x - tp.x, p.y - tp.y)
				p = Vector(tp.x + sx * max_shift, tp.y + sy * max_shift, tp.z)
			end
		end
		if tdist > 25 then
			local proj_fwd = (p.x - mp.x) * tnx + (p.y - mp.y) * tny
			if proj_fwd < 90 then
				local use_d = H.clamp(tdist * 0.75, 130, 320)
				p = Vector(mp.x + tnx * use_d, mp.y + tny * use_d, tp.z)
			end
		end
		local meteor_locked = locked_air or (tr ~= nil and ((tr.disable_end or 0) > now + 0.35 or tr.ice_walled == true))
		if meteor_locked and H.dist2d(mp, p) >= 420 then
			p = H.cluster_aim(me, target, p, 115, 0.42, true)
		end
		local nx, ny, dist = H.norm2d(p.x - mp.x, p.y - mp.y)
		if dist > 180 then
			local wl_m = (state.orb_lv and state.orb_lv.W) or 1
			local max_pull = H.clamp(85 + 28 * wl_m, 105, 195)
			local away_run = false
			local side_run = false
			if not locked_air and tr and (tr.disable_end or 0) <= now + 0.35 and not tr.ice_walled then
				local mvx, mvy, mvlen = H.norm2d(tr.vx or 0, tr.vy or 0)
				if mvlen < 25 and not tr.dormant and Entity.IsNPC(target) and NPC.IsRunning(target) then
					local tfx_m, tfy_m = H.hero_forward_2d(target)
					if tfx_m and tfy_m then mvx, mvy, mvlen = tfx_m, tfy_m, (tr.ms or 300) end
				end
				if mvlen >= 100 and (mvx * nx + mvy * ny) > 0.35 then
					away_run = true
				elseif mvlen >= 90 and math.abs(mvx * (-ny) + mvy * nx) >= 0.55 then
					side_run = true
				end
			end
			local pull_cap = away_run and 0 or (side_run and math.min(max_pull, 75) or max_pull)
			local pull = math.min(pull_cap, dist - 135)
			p = Vector(p.x - nx * pull, p.y - ny * pull, p.z)
			if H.dist2d(mp, p) > m_max_r then
				p = Vector(mp.x + nx * m_max_r, mp.y + ny * m_max_r, p.z)
			end
		elseif dist < 70 then
			local rx, ry, rl = 0, 0, 0
			if tdist > 15 then
				rx, ry, rl = tnx, tny, tdist
			else
				rx, ry, rl = H.norm2d(tr and tr.vx or 0, tr and tr.vy or 0)
				if rl < 20 then
					local tfx, tfy = H.hero_forward_2d(target)
					if tfx and tfy then rx, ry, rl = tfx, tfy, 1 end
				end
				if rl < 0.5 then
					local mfx, mfy = H.hero_forward_2d(me)
					if mfx and mfy then rx, ry = mfx, mfy else rx, ry = 1, 0 end
				end
			end
			p = Vector(mp.x + rx * 135, mp.y + ry * 135, tp.z)
		end
		return p, nil
	elseif id == "deafening_blast" then
		local p = H.predict_intercept(me, target, 1100, 0.05 + lat, now) or tp
		return H.cluster_aim(me, target, p, 210), nil
	elseif id == "ice_wall" then
		if H.has_quas_scepter(me) then
			local hfx, hfy = nil, nil
			if (not tr or not tr.dormant) and Entity.IsNPC(target) then
				hfx, hfy = H.hero_forward_2d(target)
			end
			local in_air = tr and ((tr.cyclone_end or 0) > now or (tr.landing_end or 0) > now or tr.invuln or tr.out_of_game)
			local long_lock = in_air or (tr and ((tr.non_cs_cc_end or 0) > now + 0.90 or tr.rooted or tr.is_hex or tr.stunned or tr.frozen or tr.nightmared))
			local forced_move = (tr and (tr.blast_kb_end or 0) > now)
				or (state.active_blast and state.active_blast.target == target and now < (state.active_blast.end_at or 0))
				or (state.active_emp and state.active_emp.shard and state.active_emp.pos and now < (state.active_emp.explode_at or 0) and H.dist2d(tp, state.active_emp.pos) <= 690)
			local is_turning = (not tr or not tr.dormant) and Entity.IsNPC(target) and NPC.IsTurning(target) == true
			local nx, ny, v, eff_spd, moving_intent = 0, 0, 0, 0, false
			if tr and not tr.dormant and not in_air and not forced_move then
				local vnx, vny, vlen = H.norm2d(tr.vx, tr.vy)
				if vlen >= 65 then
					nx, ny, v = vnx, vny, vlen
					if hfx and hfy then
						local dot_f = nx * hfx + ny * hfy
						if is_turning or dot_f < 0.72 then
							if dot_f > 0.15 then
								nx, ny = H.norm2d(nx * 0.45 + hfx * 0.55, ny * 0.45 + hfy * 0.55)
							else
								nx, ny = hfx, hfy
							end
						end
					end
					eff_spd = (tr.ms and tr.ms > 40) and math.min(tr.ms, vlen) or vlen
					moving_intent = not long_lock
				end
			end
			if not moving_intent and tr and tr.cold_snapped and not tr.dormant and not in_air and not long_lock and not forced_move
				and (tr.last_move_spd or 0) >= 85 and (now - (tr.last_move_at or 0)) <= 0.65
			then
				local lnx, lny, lspd = H.norm2d(tr.last_move_vx, tr.last_move_vy)
				if lspd >= 85 then
					nx, ny, v = lnx, lny, lspd
					if hfx and hfy and (nx * hfx + ny * hfy) > 0.35 then
						nx, ny = H.norm2d(nx * 0.50 + hfx * 0.50, ny * 0.50 + hfy * 0.50)
					end
					eff_spd = math.min(tr.last_move_spd, (tr.ms and tr.ms > 40) and tr.ms or tr.last_move_spd)
					moving_intent = true
				end
			end
			local sp_base = H.copy_vec(tp)
			if not moving_intent then
				local best2_pos, best2_d = nil, 560
				for h, htr in pairs(state.enemies) do
					if h ~= target and Entity.IsHero(h) and not NPC.IsIllusion(h) and H.is_target_fog_valid(h, me, now) then
						local hp = H.target_pos(h, htr)
						if hp then
							local d2 = H.dist2d(tp, hp)
							if d2 > 35 and d2 < best2_d then
								best2_d = d2
								best2_pos = hp
							end
						end
					end
				end
				if best2_pos then
					nx, ny, v = H.norm2d(best2_pos.x - tp.x, best2_pos.y - tp.y)
					if best2_d <= 260 then
						sp_base = Vector((tp.x + best2_pos.x) * 0.5, (tp.y + best2_pos.y) * 0.5, tp.z)
					end
				else
					local tdx, tdy, tdl = H.norm2d(tp.x - mp.x, tp.y - mp.y)
					if tdl > 0.001 then
						nx, ny = tdx, tdy
					else
						local mfx, mfy = H.hero_forward_2d(me)
						nx, ny = mfx or 1, mfy or 0
					end
				end
			end
			if (nx * nx + ny * ny) < 0.001 then
				local mfx, mfy = H.hero_forward_2d(me)
				nx, ny = mfx or 1, mfy or 0
			end
			local fwd = 0
			if moving_intent and eff_spd >= 65 then
				local dis_rem = math.max(0, math.min(0.45, (tr and tr.disable_end or 0) - now))
				local raw_t = math.max(0.30, 1.30 + lat - dis_rem)
				if tr and tr.cold_snapped then
					fwd = H.clamp(eff_spd * (raw_t * 0.50), 60, 220)
				else
					local mult = is_turning and 0.45 or 0.72
					fwd = H.clamp(eff_spd * (raw_t * mult), 70, 320)
				end
			end
			local sp_want = Vector(sp_base.x + nx * fwd, sp_base.y + ny * fwd, sp_base.z)
			local iw_ent = NPC.GetAbility(me, K.SPELLS.ice_wall.ability)
			local vr = H.spell_cast_range(me, iw_ent, K.SPELLS.ice_wall, "ice_wall")
			local sp = sp_want
			if vr > 100 then
				local max_r = vr - 25
				if H.dist2d(mp, sp_want) > max_r then
					local d_tp = H.dist2d(mp, sp_base)
					if d_tp <= max_r then
						local ox, oy = sp_base.x - mp.x, sp_base.y - mp.y
						local b = ox * nx + oy * ny
						local c = ox * ox + oy * oy - max_r * max_r
						local t_max = -b + math.sqrt(math.max(0, b * b - c))
						local t_use = H.clamp(fwd, 0, t_max)
						sp = Vector(sp_base.x + nx * t_use, sp_base.y + ny * t_use, sp_base.z)
					elseif ui.move_style:Get() == 2 and d_tp <= vr + 120 then
						local sx, sy = H.norm2d(sp_base.x - mp.x, sp_base.y - mp.y)
						sp = Vector(mp.x + sx * max_r, mp.y + sy * max_r, sp_base.z)
					else
						sp = H.copy_vec(sp_base)
					end
				end
			end
			local ex, ey = sp.x + nx * 600, sp.y + ny * 600
			return sp, {
				start_pos = sp,
				end_pos = Vector(ex, ey, H.ground_z(ex, ey, sp.z)),
			}
		end
		local iw_t = H.ice_wall_cast_lead(me)
		if tr and not tr.dormant and not tr.invuln and (tr.cyclone_end or 0) <= now and (tr.disable_end or 0) <= now + 0.15 then
			local _, _, vlen = H.norm2d(tr.vx, tr.vy)
			if vlen > 45 then
				iw_t = iw_t + 0.12
			end
		end
		local p = H.predict_enemy_pos(target, iw_t, now) or tp
		if state.active_blast and state.active_blast.target == target and now < state.active_blast.end_at then
			local ab = state.active_blast
			local rem_kb = math.min(0.18, ab.end_at - now)
			local off = math.min(45, 140 * rem_kb)
			p = Vector(p.x + ab.dir_x * off, p.y + ab.dir_y * off, p.z)
		end
		return p, nil
	elseif id == "gleipnir" then
		return H.predict_enemy_pos(target, 0.20 + lat, now) or tp, nil
	elseif id == "meteor_hammer" or id == "starforge" then
		local base_mh = tp
		if not (tr and ((tr.cyclone_end or 0) > now or (tr.hard_disable_end or 0) > now or (tr.cc_end or 0) > now)) then
			base_mh = H.predict_enemy_pos(target, 0.45 + lat, now) or tp
		end
		return H.hammer_edge_aim(me, id, base_mh), nil
	elseif id == "bloodslinger" then
		local bs_p = H.predict_intercept(me, target, 1400, 0.20 + lat, now)
		return bs_p or tp, nil
	elseif id == "fallen_sky" then
		return H.predict_enemy_pos(target, 1.0 + lat, now) or tp, nil
	elseif id == "heavy_blade" then
		return H.predict_enemy_pos(target, 0.15 + lat, now) or tp, nil
	elseif id == "blink" then
		local nx, ny, dist = H.norm2d(tp.x - mp.x, tp.y - mp.y)
		local b_ent = select(1, H.get_action_entity(me, "blink"))
		local raw_r = b_ent and Ability.GetCastRange(b_ent) or 0
		local max_jump = math.min(1180, raw_r > 200 and (raw_r - 20) or 1180)
		local off = H.clamp(ui.blink_safe_dist:Get(), 0, 350)
		local want_jump = math.max(0, dist - off)
		if want_jump > max_jump then
			want_jump = max_jump
		end
		if want_jump < 55 then
			return nil, nil
		end
		local cand = Vector(mp.x + nx * want_jump, mp.y + ny * want_jump, tp.z)
		local b_pt = H.clamp_traversable(tp, cand)
		local d_bp = b_pt and H.dist2d(mp, b_pt) or 9999
		local nav_ok = not GridNav or type(GridNav.IsTraversable) ~= "function"
		if not b_pt or d_bp < 55 or d_bp > max_jump + 25 or (not nav_ok and not GridNav.IsTraversable(b_pt)) then
			if (nav_ok or GridNav.IsTraversable(cand)) and H.dist2d(mp, cand) <= max_jump and H.dist2d(mp, cand) >= 55 then
				b_pt = cand
			else
				return nil, nil
			end
		end
		if not H.blink_point_safe(me, b_pt) then
			local in_dz, dz_c, dz_r = H.point_in_danger_zone(me, b_pt)
			if not in_dz or not dz_c then
				return nil, nil
			end
			local cx, cy, cd = H.norm2d(dz_c.x - mp.x, dz_c.y - mp.y)
			if cd <= 1 then return nil, nil end
			local safe_d = cd - (dz_r + 40)
			if safe_d < 110 then
				return nil, nil
			end
			safe_d = math.min(safe_d, max_jump)
			local safe_pt = H.clamp_traversable(mp, Vector(mp.x + cx * safe_d, mp.y + cy * safe_d, tp.z))
			if not safe_pt or not H.blink_point_safe(me, safe_pt) or H.dist2d(mp, safe_pt) < 90 then
				return nil, nil
			end
			return safe_pt, nil
		end
		return b_pt, nil
	end
	return tp, nil
end

function H.blink_point_safe(me, pt)
	if not pt then return false end
	if H.point_in_danger_zone(me, pt) then return false end
	local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
	if hp_pct < 0.60 then
		local my_team = Entity.GetTeamNum(me)
		local n_close = 0
		for _, h in ipairs(Heroes.GetAll()) do
			if h ~= me and Entity.IsAlive(h) and not NPC.IsIllusion(h) and Entity.GetTeamNum(h) ~= my_team and not Entity.IsDormant(h) then
				local hp = Entity.GetAbsOrigin(h)
				if hp and H.dist2d(pt, hp) <= 520 then
					n_close = n_close + 1
					if n_close >= 3 then
						return false
					end
				end
			end
		end
	end
	return true
end

function H.is_blink_ready(me)
	if not ui.items_enable:Get() or ui.blink_mode:Get() == 0 then return false, nil end
	if NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_ROOTED) then return false, nil end
	local ok, ent = H.can_cast_action(me, "blink", false)
	return ok == true, ent
end

function H.select_target(me)
	local now = GameRules.GetGameTime()
	local my_pos = Entity.GetAbsOrigin(me)
	local rad = ui.target_radius:Get()
	local eff_rad = rad
	if H.is_blink_ready(me) then
		eff_rad = math.max(rad, 1600)
	end
	local lv_t = state.orb_lv or H.orb_levels(me)
	if H.recipe_learned(K.SPELLS.tornado.recipe, lv_t) then
		local t_ab = NPC.GetAbility(me, K.SPELLS.tornado.ability)
		if t_ab and Ability.GetCooldown(t_ab) <= 0.15 then
			eff_rad = math.max(eff_rad, 1500)
		end
	end
	if H.recipe_learned(K.SPELLS.cold_snap.recipe, lv_t) then
		local cs_ab = NPC.GetAbility(me, K.SPELLS.cold_snap.ability)
		if cs_ab and Ability.GetCooldown(cs_ab) <= 0.15 then
			local cs_r = H.spell_cast_range(me, cs_ab, K.SPELLS.cold_snap, "cold_snap")
			if cs_r > 0 and cs_r < 50000 then
				eff_rad = math.max(eff_rad, cs_r + 120)
			end
		end
	end
	if (lv_t.W or 0) == 0 and H.recipe_learned(K.SPELLS.sun_strike.recipe, lv_t) then
		local ss_ab = NPC.GetAbility(me, K.SPELLS.sun_strike.ability)
		if ss_ab and Ability.GetCooldown(ss_ab) <= 0.15 then
			eff_rad = math.max(eff_rad, 1050)
		end
	end
	if ui.target_style:Get() == 0 and state.locked_target and state.enemies[state.locked_target] and H.is_target_fog_valid(state.locked_target, me, now) then
		local l_tr = state.enemies[state.locked_target]
		local lpos = H.target_pos(state.locked_target, l_tr)
		local l_torn = l_tr and (
			(l_tr.cyclone_end or 0) > now
			or H.is_tornado_incoming(state.locked_target, l_tr, now)
			or (state.pending_cast ~= nil and state.pending_cast.id == "tornado" and state.pending_cast.target == state.locked_target)
		)
		local l_max = l_torn and math.max(eff_rad + 450, 2400) or math.max(eff_rad + 450, 1850)
		if lpos and H.dist2d(my_pos, lpos) <= l_max then
			local keep_lock = true
			if l_tr and l_tr.dormant and state.tornado_missed and state.tornado_missed.target == state.locked_target and now < (state.tornado_missed.until_at or 0) then
				for h, htr in pairs(state.enemies) do
					if h ~= state.locked_target and not htr.dormant and H.is_target_fog_valid(h, me, now) then
						local hp = H.target_pos(h, htr)
						if hp and H.dist2d(my_pos, hp) <= eff_rad then
							keep_lock = false
							break
						end
					end
				end
			end
			if keep_lock then
				return state.locked_target
			end
		end
	end
	local cpos = Input.GetWorldCursorPos()
	local best, best_score = nil, math.huge
	for h, htr in pairs(state.enemies) do
		if H.is_target_fog_valid(h, me, now) then
			local hp = H.target_pos(h, htr)
			if hp then
				local d_hero = H.dist2d(my_pos, hp)
				local h_torn = (htr.cyclone_end or 0) > now or H.is_tornado_incoming(h, htr, now)
				local h_rad = h_torn and math.max(eff_rad, 2000) or eff_rad
				if d_hero <= h_rad then
					local score = (ui.target_unsafe:Get() or not cpos) and d_hero or H.dist2d(cpos, hp)
					if not NPC.IsIllusion(h) then score = score * 0.85 end
					if htr.dormant then score = score + 220 end
					if score < best_score then
						best_score = score
						best = h
					end
				end
			end
		end
	end
	state.locked_target = best
	return best
end

function H.is_linken_breaker_enabled(id)
	if id == "cold_snap" then
		return ui.linkens:Get("Cold Snap")
	end
	local d = K.ITEMS[id]
	if d then return ui.linkens:Get(d.menu) end
	return false
end

function H.pick_linken_breaker(me, target)
	local mp = Entity.GetAbsOrigin(me)
	local tp = Entity.GetAbsOrigin(target)
	local dist = H.dist2d(mp, tp)
	for _, menu_name in ipairs(ui.linkens:ListEnabled()) do
		if menu_name == "Cold Snap" then
			local ok, ent, def = H.can_cast_action(me, "cold_snap", true)
			if ok and ent then
				local inv = H.is_invoked(me, def.ability)
				local inv_ab = NPC.GetAbility(me, "invoker_invoke")
				if (inv or (inv_ab and Ability.GetCooldown(inv_ab) <= 0.05)) and dist <= H.spell_cast_range(me, ent, def, "cold_snap") + 40 then
					return "cold_snap"
				end
			end
		elseif ui.items_enable:Get() then
			local id, def = H.find_item_by_menu(menu_name)
			if id and def then
				local ok, ent = H.can_cast_action(me, id, false)
				if ok and ent then
					local r = H.spell_cast_range(me, ent, def, id)
					if dist <= r + 40 then
						return id
					end
				end
			end
		end
	end
	return nil
end

function H.is_protected_from_linken(id)
	return id == "hex" or id == "bloodthorn" or id == "orchid" or id == "nullifier"
		or id == "ethereal" or id == "dagon" or id == "eul" or id == "wind_waker"
		or id == "abyssal" or id == "skypiercer"
end

function H.hammer_total_delay(me, id)
	local ent = select(1, H.get_action_entity(me, id))
	if ent then
		local ch = Ability.GetLevelSpecialValueFor(ent, "max_duration") or 0
		if ch <= 0 then
			ch = Ability.GetLevelSpecialValueFor(ent, "channel_time") or 0
		end
		local lt = Ability.GetLevelSpecialValueFor(ent, "land_time") or 0
		if ch > 0.5 and lt > 0.05 and (ch + lt) >= 1.2 and (ch + lt) <= 4.0 then
			return ch + lt
		end
	end
	return 2.50
end

function H.cyclone_wait_seconds(me, target, id, dist, now)
	local tr = target and state.enemies[target] or nil
	local lat = NetChannel.GetAvgLatency()
	local one_way = H.clamp(lat * 0.5, 0.01, 0.08)
	local off = ui.timing_offset:Get() / 1000
	local margin = H.cyclone_cmd_margin()
	local lift_end = 0
	local tf_hit, tf_lift, tf_pos = H.tornado_flight_eta(me, target, tr, now)
	if tr and tr.cyclone_end > now then
		lift_end = tr.cyclone_end
	elseif tr and tr.landing_end > now and (tr.invuln or tr.out_of_game) then
		lift_end = tr.landing_end
	elseif tf_hit then
		local flight_rem = math.max(0, tf_hit - now)
		local lift_dur = tf_lift
		if id == "forge_spirit" or id == "alacrity" or (K.ITEMS[id] and K.ITEMS[id].target == "none" and id ~= "meteor_hammer" and id ~= "starforge" and id ~= "shiva") then
			return 0
		end
		local mh_pre = (id == "meteor_hammer" or id == "starforge") and (lift_dur >= 1.15) and (lift_dur < H.hammer_total_delay(me, id) + 0.15) and (flight_rem <= 0.35) and not (tr and tr.ready_bkb_immune)
		local t_now_pos = H.target_pos(target, tr)
		local torn_on_track = t_now_pos and tf_pos and H.dist2d(t_now_pos, tf_pos) <= 120
		local ss_pre = ((id == "sun_strike" or id == "cataclysm") and lift_dur < 1.65 and flight_rem <= 0.08 and torn_on_track)
		local emp_pre = (id == "emp") and (flight_rem <= 0.45) and torn_on_track
		if ss_pre or mh_pre or emp_pre then
			lift_end = tf_hit + lift_dur
		elseif flight_rem > 0.02 then
			return math.max(0.05, flight_rem)
		else
			return 0.05
		end
	end
	if lift_end <= now then
		if id == "sun_strike" or id == "cataclysm" then
			local sw_phase, sw_rem = H.scepter_wall_state(me, target, tr, now)
			if sw_phase then
				return sw_rem
			end
		end
		if id == "deafening_blast" and state.active_hammer and (not state.active_hammer.target or state.active_hammer.target == target) then
			if now > state.active_hammer.impact_at + 0.12 and not (tr and (tr.stunned or (tr.hard_disable_end or 0) > now)) then
				state.active_hammer = nil
			elseif (state.active_hammer.stun_end or 0) > now then
				local blast_arr = H.blast_travel_time(dist) + one_way + off
				local want_at = (tr and (tr.hard_disable_end or 0) > now) and math.min(state.active_hammer.stun_end, tr.hard_disable_end) or state.active_hammer.stun_end
				if (want_at - now) > blast_arr + 0.06 then
					return (want_at - now) - (blast_arr + 0.06)
				end
			end
		end
		if tr and tr.immune and (tr.bkb_end or 0) > now then
			local brem = tr.bkb_end - now
			if id == "emp" and brem <= 3.15 then
				return math.max(0, brem - (2.90 + lat + margin - 0.04))
			elseif id == "chaos_meteor" and brem <= 2.00 then
				return math.max(0, brem - (1.30 + lat + margin - 0.03))
			elseif id == "deafening_blast" and brem <= 1.80 then
				return math.max(0, brem - (H.blast_travel_time(dist) + lat + margin - 0.02))
			elseif id == "ice_wall" and not H.has_quas_scepter(me) and brem <= 1.60 then
				return math.max(0, brem - (0.38 + math.max(0, margin)))
			elseif id == "ice_wall" and H.has_quas_scepter(me) and brem <= 2.15 then
				return math.max(0, brem - (1.65 + lat + margin))
			elseif id == "tornado" and brem <= 1.80 then
				return math.max(0, brem - (H.action_delay(me, "tornado", dist) + lat + margin - 0.02))
			end
		end
		return 0
	end
	local rem = lift_end - now
	if (K.ITEMS[id] and K.ITEMS[id].target == "enemy") or id == "cold_snap" then
		if tr and (tr.invuln or tr.out_of_game) then
			return math.max(0.03, rem)
		end
		if id == "cold_snap" then
			return 0
		end
		return math.max(0, rem - (0.04 + lat + margin))
	elseif id == "alacrity" or id == "forge_spirit" or (K.ITEMS[id] and K.ITEMS[id].target == "none" and id ~= "meteor_hammer" and id ~= "starforge" and id ~= "shiva") then
		return 0
	elseif id == "meteor_hammer" or id == "starforge" then
		local mh_turn = 0
		local cfx, cfy = H.hero_forward_2d(me)
		local tp_m = H.target_pos(target, tr)
		local mp_m = Entity.GetAbsOrigin(me)
		if cfx and tp_m and mp_m then
			local tx, ty, tl = H.norm2d(tp_m.x - mp_m.x, tp_m.y - mp_m.y)
			if tl > 1 then
				local ang = math.acos(H.clamp(cfx * tx + cfy * ty, -1, 1))
				if ang > 0.18 then
					mh_turn = H.clamp(ang / 10.5, 0, 0.14)
				end
			end
		end
		local mh_lead = H.hammer_total_delay(me, id) - 0.04 + one_way + mh_turn + off
		if rem > mh_lead + 0.02 then
			return rem - mh_lead
		end
		return 0
	elseif id == "fallen_sky" then
		local fs_lead = 1.00 - 0.03 + one_way + off
		if rem > fs_lead + 0.02 then
			return rem - fs_lead
		end
		return 0
	elseif id == "ice_wall" and not H.has_quas_scepter(me) then
		return math.max(0, rem - 1.50)
	elseif id == "ice_wall" and H.has_quas_scepter(me) then
		local iw_lead = math.max(2.45, H.action_delay(me, "ice_wall", dist) + 1.05) + one_way + off
		return math.max(0, rem - iw_lead)
	elseif id == "sun_strike" or id == "cataclysm" then
		local ss_lead = math.max(0.05, H.action_delay(me, id, dist) - 0.03 + one_way + off)
		return math.max(0, rem - ss_lead)
	elseif id == "chaos_meteor" then
		local cm_lead = math.max(0.05, H.action_delay(me, id, dist) - 0.02 + one_way + off)
		return math.max(0, rem - cm_lead)
	elseif id == "deafening_blast" then
		if state.active_hammer and (not state.active_hammer.target or state.active_hammer.target == target) and (state.active_hammer.stun_end or 0) > now then
			local blast_arr = H.blast_travel_time(dist) + one_way + off
			local target_hit = state.active_hammer.stun_end - 0.06
			if (target_hit - now) > blast_arr + 0.02 then
				return (target_hit - now) - blast_arr
			end
			return 0
		end
		local m = state.active_meteor
		if m and (m.land_at or 0) > now then
			local has_inst_esc = tr and (tr.ready_bkb_immune or tr.ready_escape or tr.ready_dispel)
			local sync_t = has_inst_esc and math.min(m.land_at, lift_end + 0.16) or math.min(m.land_at + 0.06, lift_end + 0.70)
			if sync_t > lift_end then
				rem = sync_t - now
			end
		end
		local blast_lead = math.max(0.04, H.blast_travel_time(dist) - 0.03 + one_way + off)
		return math.max(0, rem - blast_lead)
	end
	local delay = H.action_delay(me, id, dist)
	return math.max(0, rem - (delay + lat + math.max(0, margin)))
end

function H.meteor_blast_wait(me, target, dist, tr, now)
	if tr and ((tr.cyclone_end or 0) > now or (tr.landing_end or 0) > now) then return 0 end
	if not target or not tr then return 0 end
	if not tr.dormant and Entity.IsNPC(target) then
		local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
		if hp_pct < 0.45 or (dist <= 280 and hp_pct < 0.65 and NPC.IsAttacking(target)) then
			return 0
		end
		if Entity.GetHealth(target) <= 340 then
			return 0
		end
	end
	local one_way = H.clamp(NetChannel.GetAvgLatency() * 0.5, 0.01, 0.08)
	local off = ui.timing_offset:Get() / 1000
	local blast_arr = H.blast_travel_time(dist) + one_way + off
	local hard_rem = math.max(0, (tr.hard_disable_end or 0) - now)
	local real_hard_rem = (tr.non_cs_cc_end and tr.non_cs_cc_end > now) and math.min(hard_rem, tr.non_cs_cc_end - now) or 0
	if state.active_hammer and (not state.active_hammer.target or state.active_hammer.target == target) and now <= (state.active_hammer.impact_at or 0) + 0.12 then
		real_hard_rem = math.max(real_hard_rem, (state.active_hammer.stun_end or 0) - now)
	end
	local has_inst_esc = tr.ready_bkb_immune or tr.ready_dispel or (tr.ready_escape and not tr.rooted)
	local sp = H.combo_speed_profile(state.wave and state.wave.slot or state.active_slot)
	local wait = 0
	local m = state.active_meteor
	local has_falling_meteor = m ~= nil and (m.land_at or 0) > now
	if has_falling_meteor then
		local meteor_rem = m.land_at - now
		local target_after = has_inst_esc and 0.00 or (0.08 + sp.blast_extra)
		local desired_wait = (meteor_rem + target_after) - blast_arr
		if desired_wait > 0 then
			wait = math.max(wait, math.min(sp.blast_cap, desired_wait))
		end
	end
	if real_hard_rem > 0 and has_inst_esc and wait > 0 then
		wait = math.min(wait, math.max(0, real_hard_rem - blast_arr - 0.05))
	end
	return wait
end

function H.try_self_items(me, now)
	if not ui.items_enable:Get() then return false end
	if now - state.last_self_item_at < 0.40 or H.queue_len() >= 3 then return false end
	local mp = Entity.GetAbsOrigin(me)
	local my_team = Entity.GetTeamNum(me)
	local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me)) * 100
	local nearby = 0
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and Entity.GetTeamNum(h) ~= my_team and H.is_target_eligible(h, me) and H.dist2d(mp, Entity.GetAbsOrigin(h)) <= 850 then
			nearby = nearby + 1
		end
	end
	if nearby == 0 then return false end
	local bkb_hp_thr = ui.bkb_hp:Get()
	for _, menu_name in ipairs(ui.self_items:ListEnabled()) do
		local id = H.find_item_by_menu(menu_name)
		if id then
			local ok = H.can_cast_action(me, id, false)
			if ok then
				local fire = false
				if id == "bkb" then
					fire = (nearby >= ui.bkb_enemies:Get() or hp_pct <= bkb_hp_thr) and not NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_MAGIC_IMMUNE)
				elseif id == "lotus" then
					fire = not NPC.HasModifier(me, "modifier_item_lotus_orb_active")
				elseif id == "glimmer" or id == "ghost" or id == "bloodstone" then
					fire = hp_pct <= bkb_hp_thr
				elseif id == "blade_mail" or id == "pipe" or id == "crimson" then
					fire = hp_pct <= bkb_hp_thr + 20
				elseif id == "manta" then
					fire = NPC.IsSilenced(me) or NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_ROOTED) or hp_pct <= bkb_hp_thr
				elseif id == "solar" or id == "mjollnir" then
					fire = true
				end
				if fire and H.cast_order(me, id, me, mp, nil) then
					H.mark_auto_order_tick()
					state.last_order_at = now
					state.last_cast_at = now
					state.last_self_item_at = now
					return true
				end
			end
		end
	end
	return false
end

function H.try_neutral_saves(me, in_combo, now)
	if not ui.neutrals_enable:Get() then return false end
	if now - (state.last_neutral_save_at or 0) < 0.35 or H.queue_len() >= 3 then return false end
	if H.is_hero_channelling(me) or NPC.IsStunned(me) or NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_MUTED) then return false end
	if not in_combo and H.is_invis_or_fading(me, now) then return false end

	local owned = state.owned_neu_def_list
	if not owned or not state.owned_neu_def_at or state.owned_neu_def_at < 0 or (now - state.owned_neu_def_at) >= 0.75 or now < state.owned_neu_def_at then
		owned = {}
		for _, menu_name in ipairs(ui.neutral_def:ListEnabled()) do
			local id = H.find_item_by_menu(menu_name)
			if id and H.get_action_entity(me, id) then
				owned[#owned + 1] = id
			end
		end
		state.owned_neu_def_list = owned
		state.owned_neu_def_at = now
	end
	if #owned == 0 then return false end
	local ready_ids = {}
	for _, id in ipairs(owned) do
		if H.can_cast_action(me, id, false) then
			ready_ids[#ready_ids + 1] = id
		end
	end
	if #ready_ids == 0 then return false end

	local mp = Entity.GetAbsOrigin(me)
	local my_team = Entity.GetTeamNum(me)
	local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me)) * 100
	local max_mana = NPC.GetMaxMana(me)
	local mana_pct = max_mana > 0 and (NPC.GetMana(me) / max_mana * 100) or 100
	local save_hp = ui.neutral_save_hp:Get()
	local nearby = 0
	local closest_enemy, closest_d = nil, math.huge
	local enemy_attacking_me = false
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and Entity.GetTeamNum(h) ~= my_team and H.is_target_eligible(h, me) then
			local hd = H.dist2d(mp, Entity.GetAbsOrigin(h))
			if hd <= 850 then
				nearby = nearby + 1
				if hd < closest_d then
					closest_d = hd
					closest_enemy = h
				end
				if hd <= 650 and NPC.IsAttacking(h) then
					enemy_attacking_me = true
				end
			end
		end
	end

	for _, id in ipairs(ready_ids) do
		local fire = false
		local tgt = me
		local pos = mp
		if id == "minotaur_horn" then
			fire = nearby > 0 and (nearby >= ui.bkb_enemies:Get() or hp_pct <= save_hp) and not NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_MAGIC_IMMUNE)
		elseif id == "psychic_headband" then
			if closest_enemy and closest_d <= 340 then
				local ctr = state.enemies[closest_enemy]
				local c_safe = ctr and (not ctr.immune and not ctr.invuln and not ctr.out_of_game and not ctr.lotus and not ctr.linken and not ctr.dormant)
				if c_safe and (hp_pct <= save_hp or (closest_d <= 260 and NPC.IsAttacking(closest_enemy))) then
					fire = true
					tgt = closest_enemy
					pos = Entity.GetAbsOrigin(closest_enemy)
				end
			end
		elseif id == "idol_of_screeauk" then
			fire = nearby > 0 and (hp_pct <= save_hp + 20 or enemy_attacking_me)
		elseif id == "ash_legion_shield" then
			fire = nearby > 0 and hp_pct <= save_hp + 25
		elseif id == "metamorphic_mandible" then
			fire = nearby > 0 and hp_pct <= save_hp
		elseif id == "seeds_of_serenity" then
			fire = (nearby > 0 and hp_pct <= save_hp + 15) or hp_pct <= math.min(50, save_hp)
			tgt = nil
		elseif id == "polliwog_charm" then
			fire = (nearby > 0 and hp_pct <= save_hp + 20) or hp_pct <= math.min(55, save_hp)
		elseif id == "mana_draught" then
			fire = mana_pct <= 60
		elseif id == "flicker" then
			fire = nearby > 0 and closest_d <= 450 and hp_pct <= save_hp and not NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_ROOTED)
		end
		if fire and H.cast_order(me, id, tgt, pos, nil) then
			H.mark_auto_order_tick()
			state.last_order_at = now
			state.last_cast_at = now
			state.last_neutral_save_at = now
			return true
		end
	end
	return false
end

function H.tornado_unsafe_for_ally_lock(me, target, aim_pos, now)
	if not me then return false end
	local t_now = now or GameRules.GetGameTime()
	local mp = Entity.GetAbsOrigin(me)
	local tr = target and state.enemies[target] or nil
	if target and Entity.IsNPC(target) then
		if NPC.HasModifier(target, "modifier_legion_commander_duel")
			or NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_TAUNTED)
		then
			return true
		end
		if tr and ((tr.teamfight_lock_end or 0) > t_now + 0.10
			or (tr.hard_lock_end or 0) > t_now + 0.10
			or (tr.curse_end or 0) > t_now + 0.10
			or tr.taunted)
		then
			return true
		end
	end
	local ref_p = aim_pos or (target and H.target_pos(target, tr)) or nil
	if not mp or not ref_p then return false end
	local ux, uy, ulen = H.norm2d(ref_p.x - mp.x, ref_p.y - mp.y)
	local wl = (state.orb_lv and state.orb_lv.W) or 1
	local torn_r = math.max(1500, 1200 + 300 * wl) + 220
	if ulen > 1 then
		for eh, etr in pairs(state.enemies) do
			if not etr.dormant and Entity.IsAlive(eh) and not NPC.IsIllusion(eh) then
				local locked = (etr.teamfight_lock_end or 0) > t_now + 0.10
					or (etr.hard_lock_end or 0) > t_now + 0.10
					or (etr.curse_end or 0) > t_now + 0.10
					or etr.taunted
					or NPC.HasModifier(eh, "modifier_legion_commander_duel")
				if locked then
					local ep = H.target_pos(eh, etr)
					if ep then
						local dx, dy = ep.x - mp.x, ep.y - mp.y
						local proj = dx * ux + dy * uy
						local perp = math.abs(dx * (-uy) + dy * ux)
						if proj >= -220 and proj <= torn_r and perp <= 290 then
							return true
						end
					end
				end
			end
		end
	end
	local my_team = Entity.GetTeamNum(me)
	for _, ah in ipairs(Heroes.GetAll()) do
		if ah ~= me and Entity.GetTeamNum(ah) == my_team and Entity.IsAlive(ah) and not NPC.IsIllusion(ah) then
			local ap = Entity.GetAbsOrigin(ah)
			if ap then
				local un = NPC.GetUnitName(ah)
				local block_r, ray_r = 0, 0
				if un == "npc_dota_hero_legion_commander" then
					local d_ab = NPC.GetAbility(ah, "legion_commander_duel")
					if NPC.HasModifier(ah, "modifier_legion_commander_duel") or (d_ab and Ability.IsInAbilityPhase(d_ab)) then
						block_r, ray_r = 440, 310
					end
				elseif un == "npc_dota_hero_faceless_void" or NPC.HasModifier(ah, "modifier_faceless_void_chronosphere_speed") or NPC.HasModifier(ah, "modifier_faceless_void_time_zone_effect") then
					local c_ab = NPC.GetAbility(ah, "faceless_void_chronosphere")
					if NPC.HasModifier(ah, "modifier_faceless_void_chronosphere_speed")
						or NPC.HasModifier(ah, "modifier_faceless_void_time_zone_effect")
						or (c_ab and Ability.IsInAbilityPhase(c_ab))
					then
						block_r, ray_r = 700, 380
					end
				else
					local check_ab, br, rr = nil, 0, 0
					if un == "npc_dota_hero_enigma" then check_ab, br, rr = "enigma_black_hole", 680, 360
					elseif un == "npc_dota_hero_bane" then check_ab, br, rr = "bane_fiends_grip", 650, 320
					elseif un == "npc_dota_hero_pudge" then check_ab, br, rr = "pudge_dismember", 420, 300
					elseif un == "npc_dota_hero_shadow_shaman" then check_ab, br, rr = "shadow_shaman_shackles", 520, 300
					elseif un == "npc_dota_hero_batrider" then check_ab, br, rr = "batrider_flaming_lasso", 420, 300
					elseif un == "npc_dota_hero_axe" then check_ab, br, rr = "axe_berserkers_call", 420, 300
					elseif un == "npc_dota_hero_magnataur" then check_ab, br, rr = "magnataur_reverse_polarity", 520, 340
					elseif un == "npc_dota_hero_winter_wyvern" then check_ab, br, rr = "winter_wyvern_winters_curse", 650, 340
					end
					if check_ab then
						local ab = NPC.GetAbility(ah, check_ab)
						if ab and (Ability.IsInAbilityPhase(ab) or Ability.IsChannelling(ab)) then
							block_r, ray_r = br, rr
						end
					end
				end
				if block_r > 0 then
					if H.dist2d(ap, ref_p) <= block_r then
						return true
					end
					if ulen > 1 then
						local dx, dy = ap.x - mp.x, ap.y - mp.y
						local proj = dx * ux + dy * uy
						local perp = math.abs(dx * (-uy) + dy * ux)
						if proj >= -220 and proj <= torn_r and perp <= ray_r then
							return true
						end
					end
				end
			end
		end
	end
	return false
end

function H.should_cast_tornado(me, target, dist, tr, now, crafted_force)
	if not target or not tr then return true end
	if tr.invuln or tr.out_of_game then
		if crafted_force then H.log("crafted tornado skip: invuln/oog") end
		return false
	end
	local cc_rem = math.max(0, (tr.non_cs_cc_end or 0) - now)
	local cyclone_rem = math.max(0, (tr.cyclone_end or 0) - now)
	local landing_rem = math.max(0, (tr.landing_end or 0) - now)
	if cyclone_rem > 0.05 or landing_rem > 0.05 then
		if crafted_force then H.log("crafted tornado skip: cyclone/landing") end
		return false
	end
	local tp = H.target_pos(target, tr)
	local is_cs_t = tr.cold_snapped or (state.recent_cold_snap ~= nil and state.recent_cold_snap.target == target and now < (state.recent_cold_snap.until_at or 0))
	if H.tornado_unsafe_for_ally_lock(me, target, tp, now) then
		if crafted_force then H.log("crafted tornado skip: ally_lock") end
		return false
	end
	if tr.channel_tp or tr.channel_spell then
		if cc_rem > 0.25 then return false end
		return true
	end
	if not crafted_force and state.combo_did_cast and now < (state.no_tornado_until or 0) then return false end
	local allow_cs_cc = crafted_force and is_cs_t and not tr.rooted and not tr.is_hex and not tr.nightmared and not tr.taunted
	local cc_limit = allow_cs_cc and 0.65 or 0.25
	if cc_rem > cc_limit or tr.taunted or (tr.hard_lock_end or 0) > now + 0.15 then
		if crafted_force then H.log("crafted tornado skip: cc_rem=" .. string.format("%.2f", cc_rem)) end
		return false
	end
	if not allow_cs_cc and (tr.rooted or tr.is_hex or tr.nightmared or tr.frozen or tr.taunted or (tr.stunned and cc_rem > 0.18)) and cc_rem > 0.18 then
		if crafted_force then H.log("crafted tornado skip: cc_rem=" .. string.format("%.2f", cc_rem)) end
		return false
	end
	if not tp then return true end
	local mp = Entity.GetAbsOrigin(me)
	local my_team = Entity.GetTeamNum(me)
	if not crafted_force and state.combo_did_cast and not tr.dispel_buff then
		local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
		if dist <= atk_r + 140 then
			local lift_d = H.tornado_lift_duration(me, target)
			local has_followup = false
			for _, fsid in ipairs({ "sun_strike", "cataclysm", "chaos_meteor", "emp", "deafening_blast", "ice_wall", "refresher" }) do
				local f_valid = (fsid ~= "emp") or H.emp_has_value(me, target, tr, state.orb_lv or H.orb_levels(me), now)
				if f_valid then
					local ok_f = H.can_cast_action(me, fsid, true)
					if ok_f then
						if fsid == "refresher" or H.dyn_spell_can_use(me, fsid) then
							has_followup = true
							break
						end
					else
						local ent_f = H.get_action_entity(me, fsid)
						if ent_f and Ability.GetCooldown(ent_f) <= lift_d and (fsid == "refresher" or H.dyn_spell_can_use(me, fsid)) then
							has_followup = true
							break
						end
					end
				end
			end
			if not has_followup then
				local thp = Entity.GetHealth(target)
				local tmax = math.max(1, Entity.GetMaxHealth(target))
				if thp <= math.max(420, tmax * 0.28) then
					return false
				end
				for _, ah in ipairs(Heroes.GetAll()) do
					if ah ~= me and Entity.GetTeamNum(ah) == my_team and Entity.IsAlive(ah) and not NPC.IsIllusion(ah) then
						if H.dist2d(Entity.GetAbsOrigin(ah), tp) <= 550 then
							return false
						end
					end
				end
			end
		end
	end
	if state.active_meteor and now < state.active_meteor.end_at and H.dist2d(tp, state.active_meteor.pos) <= 1150 then
		if crafted_force then H.log("crafted tornado skip: meteor") end
		return false
	end
	if state.active_ss and now < state.active_ss.end_at and (state.active_ss.target == target or H.dist2d(tp, state.active_ss.pos) <= 650) then
		if crafted_force then H.log("crafted tornado skip: ss") end
		return false
	end
	if state.active_emp and now < state.active_emp.explode_at and H.dist2d(tp, state.active_emp.pos) <= 680 and (state.active_emp.explode_at - now) <= H.tornado_lift_duration(me, target) + 0.15 then
		if crafted_force then H.log("crafted tornado skip: emp") end
		return false
	end
	if state.active_blast and now < state.active_blast.end_at + 0.35 and (not state.active_blast.target or state.active_blast.target == target) then
		if crafted_force then H.log("crafted tornado skip: blast") end
		return false
	end
	if state.atos_flight and state.atos_flight.target == target and now < (state.atos_flight.until_at or 0) then
		if crafted_force then H.log("crafted tornado skip: atos") end
		return false
	end
	if not crafted_force and tr.ice_walled then
		return false
	end
	if not crafted_force and is_cs_t and dist <= 740 and (not tr.ready_escape or state.combo_did_cast or H.can_dyn_spell(me, "chaos_meteor", target, tr, false, dist)) then
		return false
	end
	if not crafted_force and ui.smart_tornado:Get() then
		local allies_fighting = 0
		for _, h in ipairs(Heroes.GetAll()) do
			if h ~= me and Entity.GetTeamNum(h) == my_team and Entity.IsAlive(h) and not NPC.IsIllusion(h) then
				local da = H.dist2d(Entity.GetAbsOrigin(h), tp)
				if da <= 750 and NPC.IsChannellingAbility(h) then
					return false
				end
				local atk_h = NPC.IsAttacking(h)
				if da <= 650 and atk_h and (H.unit_attack_damage(h) >= 125 or da <= 260) then
					return false
				end
				if da <= 550 and (atk_h or da <= 300) then
					allies_fighting = allies_fighting + 1
				end
			end
		end
		if allies_fighting >= 2 then
			return false
		end
	end
	if not crafted_force and ui.tornado_escape_check:Get() and (tr.ready_escape or tr.ready_dispel) and not tr.lotus and not tr.linken then
		local melee_ready_torn = dist <= 360 and H.is_invoked(me, K.SPELLS.tornado.ability) and not tr.dormant and Entity.IsNPC(target) and not NPC.IsRanged(target)
		local check_ctrls = melee_ready_torn and { "hex" } or { "hex", "bloodthorn", "orchid" }
		for _, ctrl_id in ipairs(check_ctrls) do
			if H.is_hud_item_enabled(ctrl_id, "off") and ui.items_enable:Get() then
				local ok, ent, def = H.can_cast_action(me, ctrl_id, false)
				if ok and ent and dist <= H.spell_cast_range(me, ent, def, ctrl_id) + 50 then
					return false
				end
			end
		end
	end
	return true
end

function H.should_cast_slot_tornado(me, target, dist, tr, now, prev_action, wave_started_at)
	if not target or not tr then return true end
	if tr.invuln or tr.out_of_game then
		H.log("slot tornado skip: invuln/oog")
		return false
	end
	local cyclone_rem = math.max(0, (tr.cyclone_end or 0) - now)
	local landing_rem = math.max(0, (tr.landing_end or 0) - now)
	if cyclone_rem > 0.05 or landing_rem > 0.05 then
		H.log("slot tornado skip: already lifted")
		return false
	end
	if not ui.smart_tornado:Get() then return true end
	if state.atos_flight and state.atos_flight.target == target and now < (state.atos_flight.until_at or 0) then
		H.log("slot tornado skip: atos flight")
		return false
	end
	if tr.rooted and (tr.non_cs_cc_end or 0) > now + 0.35 and not (tr.channel_tp or tr.channel_spell) then
		H.log("slot tornado skip: rooted")
		return false
	end
	if H.tornado_unsafe_for_ally_lock(me, target, H.target_pos(target, tr), now) then
		H.log("slot tornado skip: ally lock")
		return false
	end
	if (tr.hard_lock_end or 0) > now + 0.35 or (tr.teamfight_lock_end or 0) > now + 0.35 then
		H.log("slot tornado skip: hard lock")
		return false
	end
	if prev_action ~= "cold_snap" then
		local cc_rem = math.max(0, (tr.non_cs_cc_end or 0) - now)
		if cc_rem > 0.85 or tr.taunted then
			H.log("slot tornado skip: long cc")
			return false
		end
	end
	local tp = H.target_pos(target, tr)
	if not tp then return true end
	local ws = wave_started_at or 0
	if state.active_meteor and (state.active_meteor.cast_at or 0) >= ws and now < state.active_meteor.end_at and H.dist2d(tp, state.active_meteor.pos) <= 1150 then
		H.log("slot tornado skip: active meteor in wave")
		return false
	end
	if state.active_ss and (state.active_ss.cast_at or 0) >= ws and now < state.active_ss.end_at and (state.active_ss.target == target or H.dist2d(tp, state.active_ss.pos) <= 650) then
		H.log("slot tornado skip: active ss in wave")
		return false
	end
	if state.active_emp and (state.active_emp.cast_at or 0) >= ws and now < state.active_emp.explode_at and H.dist2d(tp, state.active_emp.pos) <= 680 and (state.active_emp.explode_at - now) <= H.tornado_lift_duration(me, target) + 0.15 then
		H.log("slot tornado skip: active emp in wave")
		return false
	end
	return true
end

function H.enemy_has_nearby_save_support(me, target, tp)
	if not tp then return false end
	local my_team = Entity.GetTeamNum(me)
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= target and Entity.GetTeamNum(h) ~= my_team and Entity.IsAlive(h) and not NPC.IsIllusion(h) and not Entity.IsDormant(h) then
			if H.dist2d(tp, Entity.GetAbsOrigin(h)) <= 1100 and not NPC.IsStunned(h) and not NPC.IsSilenced(h) and not NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_HEXED) then
				local hn = NPC.GetUnitName(h)
				if hn == "npc_dota_hero_dazzle" or hn == "npc_dota_hero_oracle" or hn == "npc_dota_hero_shadow_demon"
					or hn == "npc_dota_hero_obsidian_destroyer" or hn == "npc_dota_hero_abaddon" or hn == "npc_dota_hero_omniknight"
					or hn == "npc_dota_hero_vengefulspirit" or hn == "npc_dota_hero_tusk" or hn == "npc_dota_hero_pugna"
					or hn == "npc_dota_hero_phoenix" or hn == "npc_dota_hero_wisp" or hn == "npc_dota_hero_ringmaster"
					or hn == "npc_dota_hero_snapfire" or hn == "npc_dota_hero_pudge"
				then
					return true
				end
				for _, sn in ipairs({ "item_glimmer_cape", "item_force_staff", "item_hurricane_pike", "item_lotus_orb", "item_solar_crest", "item_wind_waker", "item_cyclone", "item_pavise", "item_guardian_greaves" }) do
					local it = NPC.GetItem(h, sn, true)
					if it and Ability.GetCooldown(it) <= 0.05 then
						return true
					end
				end
			end
		end
	end
	return false
end

function H.should_open_with_hard_cc_item(me, target, dist, tr, now, slot_opens_tornado)
	if not tr then return true end
	if tr.ready_escape or tr.ready_dispel or tr.channel_tp or tr.channel_spell then
		return true
	end
	local tp = H.target_pos(target, tr)
	if H.enemy_has_nearby_save_support(me, target, tp) then
		return true
	end
	if not tr.dormant and Entity.IsNPC(target) and not NPC.IsRanged(target) and (NPC.GetAttackRange(target) or 150) <= 260 and dist <= 320 then
		return true
	end
	if state.combo_did_cast then
		return true
	end
	if slot_opens_tornado then
		return false
	end
	if H.can_dyn_spell(me, "tornado", target, tr, false, dist) and H.should_cast_tornado(me, target, dist, tr, now) then
		return false
	end
	return true
end

function H.count_enemies_near_pos(me, pos, rad)
	if not pos then return 0 end
	local cnt = 0
	for eh, etr in pairs(state.enemies) do
		if H.is_target_eligible(eh, me) and not NPC.IsIllusion(eh) and not etr.dormant and not etr.invuln and not etr.out_of_game then
			local ep = H.target_pos(eh, etr)
			if ep and H.dist2d(pos, ep) <= rad then
				cnt = cnt + 1
			end
		end
	end
	return cnt
end

function H.target_is_fighting_or_still(me, target, tr, now)
	if not target or not tr or tr.dormant or not Entity.IsNPC(target) then return false end
	if tr.channel_tp or tr.channel_spell then return true end
	if NPC.IsAttacking(target) then return true end
	if tr.idle_since and (now - tr.idle_since) >= 0.35 then return true end
	return false
end

function H.dyn_has_setup_ready(me, target, tr, dist, now)
	if H.can_dyn_spell(me, "tornado", target, tr, false, dist) and H.should_cast_tornado(me, target, dist, tr, now) then
		return true
	end
	if not (tr and tr.cold_snapped) and H.can_dyn_spell(me, "cold_snap", target, tr, false, dist) then
		return true
	end
	if not (tr and tr.ice_walled) and (H.has_quas_scepter(me) or dist <= 520) and H.can_dyn_spell(me, "ice_wall", target, tr, false, dist) then
		return true
	end
	if ui.items_enable:Get() and target and tr and not tr.dormant then
		for _, iid in ipairs({ "hex", "atos", "gleipnir", "abyssal" }) do
			if H.is_hud_item_enabled(iid, "off") then
				local ok_i, ent_i, def_i = H.can_cast_action(me, iid, false)
				if ok_i and ent_i and def_i and not H.shield_blocks_action(me, iid, ent_i, def_i, target, tr, now) then
					if dist <= H.spell_cast_range(me, ent_i, def_i, iid) + 60 then
						return true
					end
				end
			end
		end
	end
	return false
end

function H.cold_snap_pressure_active(me, target, tr, now)
	if not me or not target then return false end
	local mp = Entity.GetAbsOrigin(me)
	local tp = H.target_pos(target, tr)
	if not mp or not tp then return false end
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	local me_disarmed = NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_DISARMED) == true
	if not me_disarmed and not NPC.IsStunned(me) and not NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_HEXED) then
		if H.dist2d(mp, tp) <= atk_r + 120 then
			return true
		end
	end
	if tr and tr.ice_walled then
		return true
	end
	if state.active_meteor and (now or GameRules.GetGameTime()) < (state.active_meteor.end_at or 0) and H.dist2d(tp, state.active_meteor.pos) <= 520 then
		return true
	end
	for _, u in ipairs((state.my_summons and state.my_summons.forges) or {}) do
		if u and Entity.IsNPC(u) and Entity.IsAlive(u) and not Entity.IsDormant(u) then
			local up = Entity.GetAbsOrigin(u)
			if up and H.dist2d(up, tp) <= 560 then
				return true
			end
		end
	end
	local my_team = Entity.GetTeamNum(me)
	for _, h in ipairs(Heroes.GetAll() or {}) do
		if h ~= me and Entity.GetTeamNum(h) == my_team and Entity.IsAlive(h) and not Entity.IsDormant(h) and not NPC.IsIllusion(h) then
			local hp = Entity.GetAbsOrigin(h)
			if hp and H.dist2d(hp, tp) <= 500 and (NPC.IsAttacking(h) or NPC.IsRunning(h)) then
				return true
			end
		end
	end
	return false
end

function H.meteor_target_motion(me, target, tr)
	if not me or not target or not tr then return 0, 0, 0, 0, 0, 9999 end
	local mp = Entity.GetAbsOrigin(me)
	local tp = H.target_pos(target, tr)
	if not mp or not tp then return 0, 0, 0, 0, 0, 9999 end
	local rnx, rny, dist = H.norm2d(tp.x - mp.x, tp.y - mp.y)
	local vx, vy, vlen = tr.vx or 0, tr.vy or 0, 0
	local _, _, raw_len = H.norm2d(vx, vy)
	vlen = raw_len
	if vlen < 25 and not tr.dormant and Entity.IsNPC(target) and NPC.IsRunning(target) then
		local fx, fy = H.hero_forward_2d(target)
		if fx and fy then
			local ms_f = tr.ms or NPC.GetMoveSpeed(target) or 300
			vx, vy, vlen = fx * ms_f, fy * ms_f, ms_f
		end
	end
	if vlen < 1 then
		return 0, 0, 0, rnx, rny, dist
	end
	local spd = math.min(vlen, (tr.ms and tr.ms > 40) and (tr.ms * 1.02) or vlen)
	local scale = spd / vlen
	vx, vy = vx * scale, vy * scale
	local v_away = (dist > 1) and (vx * rnx + vy * rny) or 0
	local v_side = (dist > 1) and math.abs(vx * (-rny) + vy * rnx) or 0
	return v_away, v_side, spd, rnx, rny, dist
end

function H.meteor_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, now, ctx)
	if not target or not tr then return false end
	local m_ent = select(1, H.get_action_entity(me, "chaos_meteor"))
	local meteor_r = math.max(700, H.spell_cast_range(me, m_ent, K.SPELLS.chaos_meteor, "chaos_meteor"))
	if cyclone_rem >= 0.85 and cyclone_rem <= 1.95 then return true end
	if ctrl_rem >= 0.55 or tr.ice_walled then return true end
	if tr.ms < 250 or tr.channel_tp or tr.channel_spell then return true end
	local t_now = now or GameRules.GetGameTime()
	if H.should_skip_delayed_after_tornado_fail(target, tr, t_now, nil) then return false end
	local land_t = H.action_delay(me, "chaos_meteor", 0) + NetChannel.GetAvgLatency()
	local max_land_r = meteor_r - 15
	local v_away, v_side = H.meteor_target_motion(me, target, tr)
	local is_cs = tr.cold_snapped or (state.recent_cold_snap ~= nil and state.recent_cold_snap.target == target and t_now < (state.recent_cold_snap.until_at or 0))
	if is_cs and dist <= meteor_r then
		local cs_press = H.cold_snap_pressure_active(me, target, tr, t_now)
		local eff_away = math.max(0, v_away) * (cs_press and 0.58 or 1.0)
		local eff_side = v_side * (cs_press and 0.58 or 1.0)
		local pred_rad = dist + eff_away * land_t
		if pred_rad <= max_land_r + 210
			and not (not cs_press and eff_away >= 310 and pred_rad > max_land_r + 95)
			and not (not cs_press and eff_side >= 300 and dist > 620)
		then
			return true
		end
		return false
	end
	local has_setup = H.dyn_has_setup_ready(me, target, tr, dist, t_now)
	if H.target_is_fighting_or_still(me, target, tr, t_now) and dist <= meteor_r and (not has_setup or state.combo_did_cast or dist <= 560) then
		return true
	end
	local tp = H.target_pos(target, tr)
	if tp and not tr.dormant and dist <= meteor_r and H.count_enemies_near_pos(me, tp, 350) >= 2 then
		return true
	end
	if not has_setup and not tr.dormant and dist <= meteor_r then
		local pred_rad = dist + math.max(0, v_away) * land_t
		local impact_ok = (pred_rad <= max_land_r + 145) and (v_side * land_t <= 225)
		if H.can_dyn_spell(me, "deafening_blast", target, tr, false, dist) and impact_ok and pred_rad <= max_land_r + 65 then
			return true
		end
		if impact_ok and (v_away < 260 or dist <= 360) and (v_side < 190 or dist <= 380)
			and t_now >= (tr.zigzag_until or 0)
			and (state.combo_did_cast or (not tr.ready_mobility and not tr.ready_bkb_immune))
		then
			return true
		end
	end
	return false
end

function H.emp_is_justified(me, target, dist, tr, lv, ctrl_rem, now)
	if not target or not tr then return false end
	if not H.emp_has_value(me, target, tr, lv, now) then return false end
	if H.target_is_manaless(target) and H.emp_find_mana_target(me, target, tr, now) ~= nil then
		return true
	end
	if ctrl_rem >= 0.70 or tr.ice_walled or tr.cold_snapped or (tr.ms and tr.ms <= 265) then return true end
	if tr.channel_tp or tr.channel_spell then return true end
	if H.should_skip_delayed_after_tornado_fail(target, tr, now, nil) then return false end
	local tp = H.target_pos(target, tr)
	if tp and not tr.dormant and H.count_enemies_near_pos(me, tp, 550) >= 2 then return true end
	local has_setup = H.dyn_has_setup_ready(me, target, tr, dist, now)
	if H.target_is_fighting_or_still(me, target, tr, now) and dist <= 850 and (not has_setup or dist <= 650) then
		return true
	end
	if H.has_emp_shard(me) and dist <= 900 and (not has_setup or (tr.ms and tr.ms <= 340)) then
		return true
	end
	if not has_setup and not tr.dormant and dist <= 760 and now >= (tr.zigzag_until or 0) and not tr.ready_mobility and (tr.ms or 300) <= 345 then
		return true
	end
	return false
end

function H.blast_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, target_hp, now, ctx)
	if not target or not tr then return false end
	if cyclone_rem > 0.05 and cyclone_rem <= 0.90 then return true end
	if state.active_meteor and now < state.active_meteor.end_at then return true end
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	local dmg_b = (ctx and ctx.dmg_blast) or 220
	local eff_hp = (ctx and ctx.target_eff_hp) or target_hp
	if eff_hp <= math.max(340, dmg_b * 1.15) then return true end
	if eff_hp <= dmg_b + 160 and dist > atk_r - 40 then return true end
	if not tr.dormant and dist <= 300 then
		local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
		if NPC.IsAttacking(target) or hp_pct < 0.65 then
			return true
		end
	end
	if not tr.dormant and dist <= 360 and Entity.IsNPC(target) and not NPC.IsRanged(target) and (NPC.GetAttackRange(target) or 150) <= 260 then
		return true
	end
	if tr.channel_tp or tr.channel_spell then return true end
	if H.has_quas_scepter(me) and (tr.ice_walled or H.scepter_wall_state(me, target, tr, now) ~= nil) and not tr.rooted and dist > 280 then
		return false
	end
	local meteor_ok = H.dyn_spell_can_use(me, "chaos_meteor") and H.can_cast_action(me, "chaos_meteor", true)
	if tr.ice_walled or tr.cold_snapped or ctrl_rem > 0.25 then
		if not meteor_ok then
			return true
		end
	end
	if not meteor_ok then
		if not tr.dormant and Entity.IsNPC(target) and NPC.IsAttacking(target) and dist <= 780 then
			return true
		end
		local tp = H.target_pos(target, tr)
		if tp and dist <= 850 and H.count_enemies_near_pos(me, tp, 320) >= 2 then
			return true
		end
		if not H.dyn_has_setup_ready(me, target, tr, dist, now) then
			if H.target_is_fighting_or_still(me, target, tr, now) then return true end
			local my_ms = NPC.GetMoveSpeed(me) or 300
			if dist <= 520 or dist >= atk_r - 60 or (tr.ms or 300) > my_ms then
				return true
			end
		end
	end
	return false
end

function H.pick_cursor_cold_snap_target(me, cursor_pos, now, allow_air)
	local cp = cursor_pos or Input.GetWorldCursorPos()
	if not me or not cp then return nil end
	local mp = Entity.GetAbsOrigin(me)
	if not mp then return nil end
	local t_now = now or GameRules.GetGameTime()
	local cs_ent = NPC.GetAbility(me, K.SPELLS.cold_snap.ability)
	local cs_r = H.spell_cast_range(me, cs_ent, K.SPELLS.cold_snap, "cold_snap")
	if cs_r <= 0 or cs_r >= 50000 then cs_r = 1000 end
	local max_me_d = (ui.move_style:Get() == 2) and (cs_r + 15) or (cs_r + 220)
	local best, best_score = nil, math.huge
	for h, tr in pairs(state.enemies) do
		if tr and not tr.dormant and H.is_target_eligible(h, me) and not tr.out_of_game and not tr.cold_snapped then
			local in_air = tr.invuln or (tr.cyclone_end or 0) > t_now or (tr.landing_end or 0) > t_now
			if (not in_air) or allow_air then
				local blocked = (not in_air) and (
					tr.lotus
					or H.shield_blocks_action(me, "cold_snap", cs_ent, K.SPELLS.cold_snap, h, tr, t_now)
				)
				if not blocked then
					local hp = H.target_pos(h, tr)
					if hp then
						local d_cur = H.dist2d(cp, hp)
						local d_me = H.dist2d(mp, hp)
						if d_cur <= 650 and d_me <= max_me_d then
							local sc = d_cur * (NPC.IsIllusion(h) and 1.35 or 1.0)
							if sc < best_score then
								best_score = sc
								best = h
							end
						end
					end
				end
			end
		end
	end
	return best
end

function H.pick_cursor_cata_sync_target(me, cursor_pos, now)
	local cp = cursor_pos
	if not me or not cp then return nil end
	local t_now = now or GameRules.GetGameTime()
	local best, best_end = nil, math.huge
	for h, tr in pairs(state.enemies) do
		if tr and not tr.dormant and H.is_target_eligible(h, me)
			and not NPC.IsIllusion(h)
			and not NPC.IsMeepoClone(h)
			and not NPC.HasModifier(h, "modifier_arc_warden_tempest_double")
		then
			local hp = H.target_pos(h, tr)
			if hp and H.dist2d(cp, hp) <= 650 then
				local lift_end = 0
				if (tr.cyclone_end or 0) > t_now then
					lift_end = tr.cyclone_end
				elseif (tr.landing_end or 0) > t_now and (tr.invuln or tr.out_of_game) then
					lift_end = tr.landing_end
				end
				if lift_end <= t_now then
					return nil
				end
				if lift_end < best_end then
					best_end = lift_end
					best = h
				end
			end
		end
	end
	return best
end

function H.should_respawn_forge(me, target, now)
	if not me then return true end
	local t_now = now or GameRules.GetGameTime()
	H.refresh_my_summons(me, t_now, false)
	local forges = (state.my_summons and state.my_summons.forges) or {}
	local alive_cnt = 0
	for _, u in ipairs(forges) do
		if u and Entity.IsAlive(u) then
			alive_cnt = alive_cnt + 1
		end
	end
	local lv = state.orb_lv or H.orb_levels(me)
	local min_qe = math.min(lv.Q or 0, lv.E or 0)
	local max_cnt = (min_qe >= 8 and 3) or (min_qe >= 4 and 2) or 1
	local ab = NPC.GetAbility(me, K.SPELLS.forge_spirit.ability)
	if ab and Ability.GetLevelSpecialValueFor then
		local qv = tonumber(Ability.GetLevelSpecialValueFor(ab, "extra_spirit_count_quas")) or 0
		local ev = tonumber(Ability.GetLevelSpecialValueFor(ab, "extra_spirit_count_exort")) or 0
		if qv > 0 and ev > 0 then
			max_cnt = math.max(1, math.min(qv, ev))
		end
	end
	if alive_cnt < max_cnt then
		return true
	end
	local mp = Entity.GetAbsOrigin(me)
	local tp = target and Entity.IsNPC(target) and not Entity.IsDormant(target) and Entity.GetAbsOrigin(target) or nil
	for _, u in ipairs(forges) do
		if u and Entity.IsAlive(u) then
			local up = Entity.GetAbsOrigin(u)
			if up then
				local d_me = mp and H.dist2d(mp, up) or 9999
				local d_tg = tp and H.dist2d(tp, up) or 9999
				if d_me > 1000 and d_tg > 1000 then
					return true
				end
			end
		end
	end
	return false
end

function H.can_dyn_spell(me, sid, target, tr, is_cursor, dist)
	if not H.dyn_spell_can_use(me, sid) then return false end
	if sid == "ice_wall" and GameRules.GetGameTime() < (state.wall_skip_until or 0) then return false end
	local ok, ent, def = H.can_cast_action(me, sid, true)
	if not ok or not ent then return false end
	local inv = H.is_invoked(me, def.ability)
	local inv_ab = NPC.GetAbility(me, "invoker_invoke")
	if not inv and (not inv_ab or Ability.GetCooldown(inv_ab) > 0.05) then
		return false
	end
	if is_cursor and (def.target == "self" or (def.target == "enemy" and sid ~= "cold_snap")) then
		return false
	end
	if is_cursor and sid == "cold_snap" then
		if not H.pick_cursor_cold_snap_target(me, state.locked_cursor, GameRules.GetGameTime(), false) then
			return false
		end
	end
	if target and tr then
		local now_t = GameRules.GetGameTime()
		if tr.dormant and def.target == "enemy" then return false end
		if def.target == "enemy" and H.shield_blocks_action(me, sid, ent, def, target, tr, now_t) then
			return false
		end
		if def.target == "enemy" and tr.linken and not H.pick_linken_breaker(me, target) and not H.is_linken_breaker_enabled(sid) and H.is_protected_from_linken(sid) then
			return false
		end
		if tr.immune then
			local brem = (tr.bkb_end and tr.bkb_end > 0) and (tr.bkb_end - now_t) or 0
			local allow_bkb = (sid == "alacrity" or sid == "forge_spirit" or sid == "sun_strike" or sid == "cataclysm")
				or (brem > 0 and (
					(sid == "emp" and brem <= 3.05)
					or (sid == "chaos_meteor" and brem <= 1.85)
					or (sid == "deafening_blast" and brem <= 1.40)
					or (sid == "tornado" and brem <= 1.40)
					or (sid == "ice_wall" and brem <= (H.has_quas_scepter(me) and 1.85 or 1.20))
				))
			if not allow_bkb then return false end
		end
		if def.target == "enemy" and tr.lotus then return false end
		if sid == "alacrity" and NPC.HasModifier(me, "modifier_invoker_alacrity") then
			local can_ally = ui.auto_alacrity:Get() and ui.alacrity_ally:Get() and ui.alacrity_in_combo:Get() and H.pick_alacrity_ally(me, target, now_t, true) ~= nil
			if not can_ally then return false end
		end
	end
	if sid == "emp" and not is_cursor and target then
		local lv_e = state.orb_lv or H.orb_levels(me)
		if not H.emp_has_value(me, target, tr or state.enemies[target], lv_e, GameRules.GetGameTime()) then
			return false
		end
	end
	if sid == "alacrity" then
		if not target then return true end
		local atk_r_a = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
		return dist <= atk_r_a + 420 or H.is_blink_ready(me)
	end
	if sid == "forge_spirit" then
		if not is_cursor and not H.should_respawn_forge(me, target, GameRules.GetGameTime()) then
			return false
		end
		return true
	end
	if sid == "sun_strike" or sid == "cataclysm" then
		return true
	end
	local slack = H.is_blink_ready(me) and 1160 or 60
	if not is_cursor and target and tr and ui.move_style:Get() ~= 2 and (sid == "chaos_meteor" or sid == "emp" or sid == "deafening_blast" or sid == "cold_snap" or (sid == "ice_wall" and H.has_quas_scepter(me))) then
		local now_t = GameRules.GetGameTime()
		local cyc_r = math.max(0, (tr.cyclone_end or 0) - now_t)
		local torn_inc = H.is_tornado_incoming(target, tr, now_t)
		if cyc_r > 0.25 or torn_inc then
			local walk_t = math.max(cyc_r, torn_inc and 1.35 or 0)
			local air_slack = H.clamp(walk_t * (NPC.GetMoveSpeed(me) or 300) * 0.72, 60, 520)
			slack = math.max(slack, air_slack)
		end
	end
	local eff_r = H.spell_cast_range(me, ent, def, sid)
	if sid == "ice_wall" and not H.has_quas_scepter(me) then
		local has_ranged = H.dyn_spell_can_use(me, "tornado") or H.dyn_spell_can_use(me, "cold_snap") or H.dyn_spell_can_use(me, "emp") or H.dyn_spell_can_use(me, "chaos_meteor") or H.dyn_spell_can_use(me, "deafening_blast")
		eff_r = has_ranged and 565 or 660
	end
	if dist <= eff_r + slack then
		return true
	end
	return false
end

function H.hammer_edge_reach(me, ent, def, id)
	local r = H.spell_cast_range(me, ent, def, id)
	local rad = (ent and Ability.GetLevelSpecialValueFor(ent, "impact_radius")) or 400
	if not rad or rad <= 0 then rad = 400 end
	local aoe_b = 0
	if me and NPC.GetModifierProperty and Enum.ModifierFunction and Enum.ModifierFunction.MODIFIER_PROPERTY_AOE_BONUS_CONSTANT then
		aoe_b = math.max(0, NPC.GetModifierProperty(me, Enum.ModifierFunction.MODIFIER_PROPERTY_AOE_BONUS_CONSTANT) or 0)
	end
	rad = rad + aoe_b
	local safe_rad = math.max(0, rad - 75)
	return r, math.max(r, r - 12 + safe_rad), rad
end

function H.hammer_edge_aim(me, id, target_pos)
	if not me or not target_pos then return target_pos end
	local mp = Entity.GetAbsOrigin(me)
	if not mp then return target_pos end
	local ent, def = H.get_action_entity(me, id)
	local r, edge_r = H.hammer_edge_reach(me, ent, def, id)
	local max_cast = math.max(200, r - 12)
	local dx, dy, dist = H.norm2d(target_pos.x - mp.x, target_pos.y - mp.y)
	if dist <= max_cast or dist > edge_r + 60 then
		return target_pos
	end
	local cx = mp.x + dx * max_cast
	local cy = mp.y + dy * max_cast
	return Vector(cx, cy, H.ground_z(cx, cy, target_pos.z))
end

function H.hammer_ready_for_target(me, id, target, tr, dist, r, now, air_rem, hard_rem, cc_rem)
	local confirmed_air = (tr ~= nil and ((tr.cyclone_end or 0) > now or ((tr.landing_end or 0) > now and (tr.invuln or tr.out_of_game)))) or false
	local me_hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
	local threats = H.count_free_threats_near(me, target, 720)
	if me_hp_pct < 0.25 or threats > (me_hp_pct >= 0.35 and 2 or 1) then
		return false
	end
	local invuln = tr and tr.invuln or false
	local oog = tr and tr.out_of_game or false
	local mh_d = H.hammer_total_delay(me, id)
	local ent_mh, def_mh = H.get_action_entity(me, id)
	local _, edge_r = H.hammer_edge_reach(me, ent_mh, def_mh or K.ITEMS[id], id)
	local walk_t = math.max(0, dist - edge_r) / math.max(200, NPC.GetMoveSpeed(me) or 300)
	local flight_rem = (state.tornado_flight and state.tornado_flight.target == target and state.tornado_flight.hit_at > now) and (state.tornado_flight.hit_at - now) or nil
	local lift_dur = H.tornado_lift_duration(me, target)
	local tgt_esc = tr ~= nil and (tr.ready_escape or tr.ready_bkb_immune or tr.ready_dispel)
	local pre_torn_ok = (not confirmed_air) and flight_rem ~= nil and flight_rem <= 0.35 and (lift_dur >= 1.15) and (lift_dur < mh_d + 0.15) and not (tr and tr.ready_bkb_immune)
	if confirmed_air or pre_torn_ok then
		if not ui.mhammer_control_only:Get() then return true end
		local air_slack = tgt_esc and 0.35 or 1.15
		return (air_rem - walk_t) >= (mh_d - air_slack) and air_rem <= mh_d + 1.25
	elseif not flight_rem then
		if not ui.mhammer_control_only:Get() then
			return not invuln and not oog
		end
		if invuln or oog then return false end
		local c_slack = tgt_esc and 0.30 or 0.70
		return (hard_rem - walk_t >= mh_d - c_slack)
			or ((cc_rem - walk_t >= mh_d - 0.85) and not (tr and tr.ready_bkb_immune))
			or (tr and tr.ice_walled and dist <= edge_r + 40)
			or (tr and tr.cold_snapped and not tgt_esc and dist <= edge_r + 40)
			or (tr and (tr.channel_tp or tr.channel_spell))
	end
	return false
end

function H.pick_smart_item_internal(me, target, dist, tr, now, explicit_skip, defer_for_tornado)
	if (not ui.items_enable:Get() and not ui.neutrals_enable:Get()) or not target then return nil end
	local invuln = tr and tr.invuln or false
	local oog = tr and tr.out_of_game or false
	local cc_rem = tr and math.max(0, (tr.cc_end or 0) - now) or 0
	local hard_rem = tr and math.max(0, (tr.hard_disable_end or 0) - now) or 0
	local cyclone_rem = tr and math.max(0, (tr.cyclone_end or 0) - now) or 0
	local confirmed_air = (tr and ((tr.cyclone_end or 0) > now or ((tr.landing_end or 0) > now and (tr.invuln or tr.out_of_game)))) or false
	local air_rem = math.max(cyclone_rem, tr and math.max(0, (tr.landing_end or 0) - now) or 0)
	local tf_hit_i, tf_lift_i = H.tornado_flight_eta(me, target, tr, now)
	if tf_hit_i then
		cyclone_rem = math.max(cyclone_rem, math.max(0, tf_hit_i - now) + tf_lift_i)
		air_rem = math.max(air_rem, cyclone_rem)
	end
	if state.atos_flight and state.atos_flight.target == target and state.atos_flight.until_at > now then
		cc_rem = math.max(cc_rem, (state.atos_flight.until_at - now) + 1.5)
	end
	local has_breaker = (not tr or not tr.linken) or (H.pick_linken_breaker(me, target) ~= nil)
	if ui.items_enable:Get() then
		for _, menu_name in ipairs(ui.items:ListEnabled()) do
			local id, def = H.find_item_by_menu(menu_name)
			if id and def and H.is_hud_item_enabled(id, "off") and (not explicit_skip or not explicit_skip[id]) and id ~= "refresher" and id ~= "eul" and id ~= "wind_waker" and id ~= "blink" then
				local is_ch_hammer = (id == "meteor_hammer" or id == "starforge")
				if (not invuln and not oog) or is_ch_hammer then
					local ok, ent = H.can_cast_action(me, id, false)
					if ok and ent and not H.shield_blocks_action(me, id, ent, def, target, tr, now) and not (def.target == "enemy" and tr and tr.dormant) then
						local r = H.spell_cast_range(me, ent, def, id)
						local is_ch_hammer = (id == "meteor_hammer" or id == "starforge")
						local eff_reach = r + 40
						if is_ch_hammer then
							local _, edge_r = H.hammer_edge_reach(me, ent, def, id)
							eff_reach = edge_r + 80
						end
						if dist <= eff_reach then
							local item_ok = true
							local force_pre_torn = defer_for_tornado and ui.items_before_tornado and ui.items_before_tornado:Get(def.menu) == true
							local allow_root_in_hex = (id == "atos" or id == "gleipnir") and ui.root_in_hex and ui.root_in_hex:Get() and tr and tr.is_hex and hard_rem > 0.20
							if is_ch_hammer then
								if defer_for_tornado and not force_pre_torn and not confirmed_air and hard_rem < 0.90 and cc_rem < 0.90 then
									item_ok = false
								else
									item_ok = H.hammer_ready_for_target(me, id, target, tr, dist, r, now, air_rem, hard_rem, cc_rem)
								end
							elseif id == "hex" or id == "abyssal" then
								if defer_for_tornado and not force_pre_torn and not H.should_open_with_hard_cc_item(me, target, dist, tr, now, true) then
									item_ok = false
								elseif ui.hex_no_overlap:Get() and (hard_rem > 0.35 or air_rem > 0.20 or (cc_rem > 0.35 and not (tr and tr.ready_dispel))) then
									item_ok = false
								end
							elseif id == "atos" or id == "gleipnir" then
								if defer_for_tornado and not force_pre_torn and not (tr and ((tr.ready_mobility and not tr.ready_dispel) or tr.channel_tp or tr.channel_spell)) then
									item_ok = false
								elseif air_rem > 0.25 or (cc_rem > 0.35 and not allow_root_in_hex) then
									item_ok = false
								else
									if not (tr and (tr.linken or tr.lotus or tr.dormant or allow_root_in_hex)) then
										if H.is_hud_item_enabled("hex", "off") or (explicit_skip and explicit_skip.hex) then
											local ok_hx, ent_hx, def_hx = H.can_cast_action(me, "hex", false)
											if ok_hx and ent_hx and def_hx and dist <= H.spell_cast_range(me, ent_hx, def_hx, "hex") + 40 then
												item_ok = false
											end
										end
									end
									if item_ok and not allow_root_in_hex and tr and tr.ready_dispel and not (not tr.dormant and Entity.IsNPC(target) and NPC.IsSilenced(target)) then
										for _, sil_id in ipairs({ "hex", "bloodthorn", "orchid" }) do
											if H.is_hud_item_enabled(sil_id, "off") then
												local ok_s, ent_s, def_s = H.can_cast_action(me, sil_id, false)
												if ok_s and ent_s and dist <= H.spell_cast_range(me, ent_s, def_s, sil_id) + 40 then
													item_ok = false
													break
												end
											end
										end
									end
								end
							elseif id == "orchid" or id == "bloodthorn" then
								if tr and (tr.ready_item_dispel or tr.ready_item_bkb) and hard_rem < 0.35 and not (tr.linken or tr.lotus or tr.dormant) then
									if H.is_hud_item_enabled("hex", "off") and not (explicit_skip and explicit_skip.hex) then
										local ok_hx, ent_hx, def_hx = H.can_cast_action(me, "hex", false)
										if ok_hx and ent_hx and def_hx and dist <= H.spell_cast_range(me, ent_hx, def_hx, "hex") + 40 then
											item_ok = false
										end
									end
								end
							elseif id == "bloodslinger" then
								if (defer_for_tornado and not force_pre_torn) or air_rem > 0.25 then
									item_ok = false
								end
							elseif id == "shiva" then
								if (defer_for_tornado and not force_pre_torn) or tf_hit_i ~= nil or air_rem > 0.35 then
									item_ok = false
								elseif dist > 640 and not (cc_rem >= 0.60 and dist <= 780) then
									item_ok = false
								end
							end
							local is_catch_override = (id == "orchid" or id == "bloodthorn" or id == "nullifier") and H.should_open_with_hard_cc_item(me, target, dist, tr, now, true)
							if item_ok and defer_for_tornado and not force_pre_torn and (not is_ch_hammer) and id ~= "hex" and id ~= "abyssal" and id ~= "atos" and id ~= "gleipnir" and not is_catch_override then
								item_ok = false
							end
							if item_ok and tr and tr.linken and def.target == "enemy" and not has_breaker and H.is_protected_from_linken(id) and not H.is_linken_breaker_enabled(id) then
								item_ok = false
							end
							if item_ok then
								return id
							end
						end
					end
				end
			end
		end
	end
	if ui.neutrals_enable:Get() then
		for _, menu_name in ipairs(ui.neutral_off:ListEnabled()) do
			local id, def = H.find_item_by_menu(menu_name)
			if id and def and (not explicit_skip or not explicit_skip[id]) then
				if id == "fallen_sky" then
					if ((not invuln and not oog) or air_rem > 0.25) and not NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_ROOTED) then
						local ok, ent = H.can_cast_action(me, id, false)
						if ok and ent and not (tr and tr.immune) then
							local r = H.spell_cast_range(me, ent, def, id)
							if dist <= r + 40 then
								local me_hp = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
								local safe = not (H.count_free_threats_near(me, target, 720) >= 3 and me_hp < 0.60)
								local ctrl_ok = (not ui.fallen_sky_control_only:Get())
									or (air_rem >= 0.45 and air_rem <= 1.25)
									or (not invuln and not oog and (hard_rem >= 0.70 or cc_rem >= 0.70 or (tr and tr.ice_walled)))
								if safe and ctrl_ok then
									return id
								end
							end
						end
					end
				elseif not invuln and not oog then
					local self_buff = (id == "demonicon" or id == "riftshadow_prism" or id == "kobold_cup")
					local ok, ent = H.can_cast_action(me, id, false)
					if ok and ent and (self_buff or not (tr and tr.immune)) and not (def.target == "enemy" and tr and (tr.lotus or tr.dormant)) then
						local r = H.spell_cast_range(me, ent, def, id)
						if dist <= r + 40 then
							local neu_ok = true
							if id == "riftshadow_prism" then
								neu_ok = (Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))) >= 0.25
							end
							if neu_ok and tr and tr.linken and def.target == "enemy" and not has_breaker and H.is_protected_from_linken(id) and not H.is_linken_breaker_enabled(id) then
								neu_ok = false
							end
							if neu_ok then
								return id
							end
						end
					end
				end
			end
		end
	end
	return nil
end

function H.pick_smart_slot_item(me, target, sl, start_idx, now)
	if not sl or sl.smart_items == false or not target then return nil end
	local skip = {}
	local acts = sl.actions or {}
	local defer_hammer = false
	for i = start_idx, #acts do
		local act_id = acts[i]
		if K.ITEMS[act_id] then
			skip[act_id] = true
			local pair = K.PAIRED_ITEMS and K.PAIRED_ITEMS[act_id]
			if pair and pair.priority then
				for _, p_id in ipairs(pair.priority) do
					skip[p_id] = true
				end
			end
		end
		if act_id == "emp" then
			local ab = K.SPELLS.emp and select(1, H.get_action_entity(me, "emp"))
			if ab and H.can_cast_action(me, "emp", true) and H.is_invoked(me, K.SPELLS.emp.ability) then
				local tr_e = state.enemies[target]
				local air_e = tr_e and math.max(math.max(0, (tr_e.cyclone_end or 0) - now), math.max(0, (tr_e.landing_end or 0) - now)) or 0
				if air_e >= 2.85 then
					defer_hammer = true
				end
			end
		end
	end
	if defer_hammer then
		skip.starforge = true
		skip.meteor_hammer = true
	end
	local tr = state.enemies[target]
	local tp = H.target_pos(target, tr)
	if not tp then return nil end
	local dist = H.dist2d(Entity.GetAbsOrigin(me), tp)
	local next_is_tornado = acts[start_idx] == "tornado"
	local defer_for_tornado = false
	if next_is_tornado and H.can_cast_action(me, "tornado", true) and H.should_cast_slot_tornado(me, target, dist, tr, now, acts[start_idx - 1], state.wave and state.wave.started_at or now) then
		defer_for_tornado = true
	end
	local air_rem = tr and math.max(math.max(0, (tr.cyclone_end or 0) - now), math.max(0, (tr.landing_end or 0) - now)) or 0
	if acts[start_idx] == "cold_snap" and not (tr and tr.cold_snapped) and (air_rem > 0 or (state.wave and state.wave.prev_action == "tornado")) then
		if air_rem <= 0.55 and tr and (tr.ready_escape or tr.ready_bkb_immune or tr.ready_dispel) then
			local catch_cs = H.pick_air_landing_item(me, target, dist, tr, now, skip)
			if catch_cs == "hex" or catch_cs == "abyssal" or catch_cs == "bloodthorn" or catch_cs == "orchid" then
				return catch_cs
			end
		end
		return nil
	end
	if air_rem > 0.05 and air_rem <= 0.55 then
		local cur_act = acts[start_idx]
		local cur_aoe_busy = (cur_act == "sun_strike" or cur_act == "cataclysm" or cur_act == "chaos_meteor" or cur_act == "emp") and H.can_cast_action(me, cur_act, true)
		if not cur_aoe_busy then
			local catch_id = H.pick_air_landing_item(me, target, dist, tr, now, skip)
			if catch_id then return catch_id end
		end
	end
	return H.pick_smart_item_internal(me, target, dist, tr, now, skip, defer_for_tornado)
end

function H.count_alive_enemy_heroes(me, ref_pos, now)
	local my_team = Entity.GetTeamNum(me)
	local t_now = now or GameRules.GetGameTime()
	local alive_total, near_count = 0, 0
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and Entity.GetTeamNum(h) ~= my_team and Entity.IsAlive(h)
			and not NPC.IsIllusion(h) and not NPC.IsWaitingToSpawn(h)
			and not NPC.IsMeepoClone(h) and not NPC.HasModifier(h, "modifier_arc_warden_tempest_double")
		then
			alive_total = alive_total + 1
			if ref_pos then
				local tr_h = state.enemies[h]
				local fresh = (not Entity.IsDormant(h)) or (tr_h ~= nil and (t_now - (tr_h.last_seen_at or 0)) <= 3.0)
				if fresh then
					local hp = H.target_pos(h, tr_h) or (not Entity.IsDormant(h) and Entity.GetAbsOrigin(h) or nil)
					if hp and H.dist2d(ref_pos, hp) <= 1200 then
						near_count = near_count + 1
					end
				end
			end
		end
	end
	return alive_total, near_count
end

function H.has_map_teamfight_for_cata(me, target, ref_pos, now)
	local my_team = Entity.GetTeamNum(me)
	local allies = {}
	local vis_others = {}
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and Entity.IsAlive(h) and not NPC.IsIllusion(h) and not NPC.IsWaitingToSpawn(h) then
			if Entity.GetTeamNum(h) == my_team then
				local ap = Entity.GetAbsOrigin(h)
				if ap then allies[#allies + 1] = { u = h, pos = ap } end
			elseif h ~= target and not Entity.IsDormant(h)
				and not NPC.IsMeepoClone(h) and not NPC.HasModifier(h, "modifier_arc_warden_tempest_double")
			then
				local ep = Entity.GetAbsOrigin(h)
				if ep then
					vis_others[#vis_others + 1] = { u = h, pos = ep, tr = state.enemies[h] }
				end
			end
		end
	end
	for i = 1, #vis_others do
		local e = vis_others[i]
		local etr = e.tr
		if etr then
			if (etr.hard_lock_end or 0) > now + 0.50
				or (etr.teamfight_lock_end or 0) > now + 0.50
				or (etr.curse_end or 0) > now + 0.50
				or (etr.cyclone_end or 0) > now + 0.45
				or (etr.disable_end or 0) > now + 0.85
				or etr.channel_tp or etr.channel_spell
			then
				return true
			end
		end
		for _, a in ipairs(allies) do
			if H.dist2d(e.pos, a.pos) <= 950 then
				if NPC.IsAttacking(e.u) or NPC.IsAttacking(a.u) then
					return true
				end
				if etr and etr.hp_hist and #etr.hp_hist >= 2 then
					local first_s = etr.hp_hist[1]
					local last_s = etr.hp_hist[#etr.hp_hist]
					if first_s and last_s and (last_s.t - first_s.t) <= 1.5 and (first_s.hp - last_s.hp) >= 90 then
						return true
					end
				end
			end
		end
		for j = i + 1, #vis_others do
			if H.dist2d(e.pos, vis_others[j].pos) <= 1100 then
				for _, a in ipairs(allies) do
					if H.dist2d(e.pos, a.pos) <= 1250 or H.dist2d(vis_others[j].pos, a.pos) <= 1250 then
						return true
					end
				end
			end
		end
	end
	return false
end

function H.should_use_cataclysm(me, target, tr, target_hp, dist, now)
	if not H.has_scepter(me) or not H.dyn_spell_can_use(me, "cataclysm") then return false end
	if not target or not tr then return false end
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	if target_hp < 280 and dist <= atk_r + 120 then return false end
	local ref_pos = H.target_pos(target, tr)
	local _, near_count = H.count_alive_enemy_heroes(me, ref_pos, now)
	if near_count >= 2 then
		return true
	end
	if H.has_map_teamfight_for_cata(me, target, ref_pos, now) then
		return true
	end
	return false
end

function H.should_use_cursor_cataclysm(me, ref_pos, now)
	if not H.has_scepter(me) or not H.dyn_spell_can_use(me, "cataclysm") then return false end
	local _, near_count = H.count_alive_enemy_heroes(me, ref_pos, now)
	if near_count >= 2 then return true end
	local my_team = Entity.GetTeamNum(me)
	local allies = {}
	local vis_enemies = {}
	local cursor_enemy, cursor_d = nil, 700
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and Entity.IsAlive(h) and not NPC.IsIllusion(h) and not NPC.IsWaitingToSpawn(h) then
			if Entity.GetTeamNum(h) == my_team then
				local ap = Entity.GetAbsOrigin(h)
				if ap then allies[#allies + 1] = ap end
			elseif not Entity.IsDormant(h)
				and not NPC.IsMeepoClone(h)
				and not NPC.HasModifier(h, "modifier_arc_warden_tempest_double")
			then
				local etr = state.enemies[h]
				if etr and (
					(etr.teamfight_lock_end or 0) > now + 0.50
					or (etr.hard_lock_end or 0) > now + 0.50
					or (etr.curse_end or 0) > now + 0.50
				) then
					return true
				end
				local ep = Entity.GetAbsOrigin(h)
				if ep then
					vis_enemies[#vis_enemies + 1] = ep
					if ref_pos then
						local d_c = H.dist2d(ref_pos, ep)
						if d_c <= cursor_d then
							cursor_d = d_c
							cursor_enemy = h
						end
					end
				end
			end
		end
	end
	if cursor_enemy ~= nil then
		if H.has_map_teamfight_for_cata(me, cursor_enemy, ref_pos, now) then
			return true
		end
		return false
	end
	for i = 1, #vis_enemies do
		for j = i + 1, #vis_enemies do
			if H.dist2d(vis_enemies[i], vis_enemies[j]) <= 1100 then
				for _, ap in ipairs(allies) do
					if H.dist2d(vis_enemies[i], ap) <= 1250 or H.dist2d(vis_enemies[j], ap) <= 1250 then
						return true
					end
				end
			end
		end
	end
	return false
end

function H.dyn_heavy_spell_ready(me, sid)
	if not H.dyn_spell_can_use(me, sid) then return false end
	local ok, ent, def = H.can_cast_action(me, sid, true)
	if not ok or not ent or not def then return false end
	if H.is_invoked(me, def.ability) then return true end
	local inv_ab = NPC.GetAbility(me, "invoker_invoke")
	return inv_ab ~= nil and Ability.GetCooldown(inv_ab) <= 0.05
end

function H.target_is_manaless(u)
	if not u or not Entity.IsNPC(u) then
		return false
	end
	if NPC.GetUnitName(u) == "npc_dota_hero_huskar" then
		return true
	end
	if not Entity.IsDormant(u) and (NPC.GetMaxMana(u) or 0) <= 0 then
		return true
	end
	return false
end

function H.emp_find_mana_target(me, target, tr, now)
	local tp = target and H.target_pos(target, tr)
	if not tp then return nil end
	local mp = Entity.GetAbsOrigin(me)
	local emp_ab = NPC.GetAbility(me, "invoker_emp")
	local emp_r = H.spell_cast_range(me, emp_ab, K.SPELLS.emp, "emp")
	local t_now = now or GameRules.GetGameTime()
	local my_team = Entity.GetTeamNum(me)
	local best_h, best_score = nil, -1
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and h ~= target and Entity.GetTeamNum(h) ~= my_team
			and not Entity.IsDormant(h) and not NPC.IsIllusion(h)
			and H.is_target_eligible(h, me) and not H.target_is_manaless(h)
		then
			local hm = NPC.GetMana(h) or 0
			if hm >= 150 then
				local hp = Entity.GetAbsOrigin(h)
				if hp then
					local htr = state.enemies[h]
					local imm = htr and htr.immune and not (htr.bkb_end and (htr.bkb_end - t_now) <= 3.05)
					if not imm then
						local h_locked = htr ~= nil and ((htr.disable_end or 0) > t_now + 0.35 or (htr.cyclone_end or 0) > t_now or htr.ice_walled == true)
						local max_tp_d = h_locked and 620 or 540
						local d_tp = H.dist2d(tp, hp)
						local d_mp = mp and H.dist2d(mp, hp) or 0
						if d_tp <= max_tp_d and d_mp <= emp_r + 220 then
							local sc = hm - d_tp * 0.4 + (h_locked and 300 or 0)
							if sc > best_score then
								best_score = sc
								best_h = h
							end
						end
					end
				end
			end
		end
	end
	return best_h
end

function H.emp_has_value(me, target, tr, lv, now)
	local manaless = target ~= nil and H.target_is_manaless(target)
	if not manaless then
		if target and tr and not tr.dormant and Entity.IsNPC(target) then
			local t_mana = NPC.GetMana(target) or 0
			if t_mana >= 120 then return true end
			if ((lv and lv.W or 0) >= 5 or H.has_emp_shard(me)) and t_mana >= 60 then return true end
		elseif (lv and lv.W or 0) >= 5 or H.has_emp_shard(me) then
			return true
		end
	end
	return H.emp_find_mana_target(me, target, tr, now) ~= nil
end

function H.pick_air_landing_item(me, target, dist, tr, now, explicit_skip)
	if not ui.items_enable:Get() or not target or not tr or tr.dormant then return nil end
	local hard_rem = math.max(0, (tr.hard_disable_end or 0) - now)
	local has_breaker = (not tr.linken) or (H.pick_linken_breaker(me, target) ~= nil)
	local function item_ready_for_landing(id, def)
		if explicit_skip and explicit_skip[id] then return false end
		if not H.is_hud_item_enabled(id, "off") then return false end
		local ok, ent = H.can_cast_action(me, id, false)
		if not ok or not ent then return false end
		if not (def.pierce or not tr.immune) then return false end
		if def.target == "enemy" and tr.lotus then return false end
		local r = H.spell_cast_range(me, ent, def, id)
		if dist > r + 40 then return false end
		if tr.linken and def.target == "enemy" and not has_breaker and H.is_protected_from_linken(id) and not H.is_linken_breaker_enabled(id) then
			return false
		end
		if (id == "hex" or id == "abyssal") and ui.hex_no_overlap:Get() and hard_rem > 0.35 then
			return false
		end
		return true
	end
	if H.is_hud_item_enabled("hex", "off") and K.ITEMS.hex and item_ready_for_landing("hex", K.ITEMS.hex) then
		return "hex"
	end
	for _, menu_name in ipairs(ui.items:ListEnabled()) do
		local id, def = H.find_item_by_menu(menu_name)
		if id and def and H.is_hud_item_enabled(id, "off") and (id == "hex" or id == "bloodthorn" or id == "orchid" or id == "nullifier" or id == "ethereal" or id == "dagon" or id == "atos" or id == "gleipnir" or id == "abyssal") then
			if item_ready_for_landing(id, def) then
				return id
			end
		end
	end
	return nil
end

function H.assess_dynamic_context(me, target, tr, lv, dist, near_count, cyclone_rem, air_rem, ctrl_rem, now)
	local my_mana = NPC.GetMana(me) or 0
	local visible = target and tr and not tr.dormant and Entity.IsNPC(target)
	local target_eff_hp = 9999
	local mag_mult = 0.75
	if visible then
		local bar = NPC.GetBarriers and NPC.GetBarriers(target) or nil
		local b_all = (bar and bar.all and bar.all.current) or 0
		local b_mag = (bar and bar.magic and bar.magic.current) or 0
		target_eff_hp = H.apply_medusa_mana_shield(target, Entity.GetHealth(target) + math.max(0, b_all) + math.max(0, b_mag), 0)
		mag_mult = H.clamp(NPC.GetMagicalArmorDamageMultiplier(target) or 0.75, 0.15, 1.5)
	end
	local spell_amp = (NPC.GetModifierProperty(me, Enum.ModifierFunction.MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE) or 0)
		+ (NPC.GetModifierPropertyHighest(me, Enum.ModifierFunction.MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE_UNIQUE) or 0)
	local amp_m = H.clamp(1 + spell_amp / 100, 0.5, 4.0)
	local qv, wv, ev = lv.Q or 0, lv.W or 0, lv.E or 0
	local mm = mag_mult * amp_m
	local dmg_ss = (ev > 0) and (135 + 40 * H.clamp(ev, 1, 9)) * amp_m or 0
	local dmg_meteor = (ev > 0 and wv > 0) and (150 + 55 * H.clamp(ev, 1, 9) + 35 * H.clamp(wv, 1, 9)) * mm or 0
	local emp_burn = (wv > 0) and (25 + 75 * H.clamp(wv, 1, 9)) or 0
	if target and H.target_is_manaless(target) then
		emp_burn = 0
	elseif visible then
		emp_burn = math.min(emp_burn, math.max(0, NPC.GetMana(target) or 0))
	end
	local dmg_emp = emp_burn * (H.has_emp_shard(me) and 1.10 or 0.60) * mm
	local dmg_blast = (qv > 0 and wv > 0 and ev > 0) and (30 + 40 * H.clamp(ev, 1, 9)) * mm or 0
	local dmg_torn = (qv > 0 and wv > 0) and (50 + 45 * H.clamp(wv, 1, 9)) * mm or 0
	local dmg_snap = (qv > 0) and (120 + 25 * H.clamp(qv, 1, 9)) * mm or 0
	local short_burst = 2 * (NPC.GetTrueDamage(me) or 65) * 0.72
	if H.dyn_heavy_spell_ready(me, "tornado") then short_burst = short_burst + dmg_torn end
	if H.dyn_heavy_spell_ready(me, "emp") then short_burst = short_burst + dmg_emp end
	if H.dyn_heavy_spell_ready(me, "cold_snap") then short_burst = short_burst + dmg_snap end
	local is_elusive = (tr and (tr.ready_escape or tr.ready_dispel)) == true
	local ready_mobility = (tr and tr.ready_mobility) == true
	local ready_bkb_immune = (tr and tr.ready_bkb_immune) == true
	local ready_dispel = (tr and tr.ready_dispel) == true
	local ready_item_dispel = (tr and tr.ready_item_dispel) == true
	local ready_item_bkb = (tr and tr.ready_item_bkb) == true
	local ready_ab_bkb = (tr and tr.ready_ab_bkb) == true
	local ready_ab_dispel = (tr and tr.ready_ab_dispel) == true
	local ready_reflect = (tr and tr.ready_reflect) == true
	local has_catch_hex = ui.items_enable:Get() and H.is_hud_item_enabled("hex", "off") and H.can_cast_action(me, "hex", false)
	local has_catch_silence = ui.items_enable:Get() and ((H.is_hud_item_enabled("bloodthorn", "off") and H.can_cast_action(me, "bloodthorn", false)) or (H.is_hud_item_enabled("orchid", "off") and H.can_cast_action(me, "orchid", false)))
	local is_melee_threat = false
	local mana_heavy = false
	if visible then
		local atk_r_t = NPC.GetAttackRange(target) or 150
		if not NPC.IsRanged(target) and atk_r_t <= 260 then
			if (NPC.GetTrueDamage(target) or 0) >= 95 or Entity.GetMaxHealth(target) >= 1300 or is_elusive then
				is_melee_threat = true
			end
		end
		if (NPC.GetMaxMana(target) or 0) >= 900 and (NPC.GetMana(target) or 0) >= 350 then
			mana_heavy = true
		end
	end
	local is_squishy = visible and target_eff_hp <= math.max(540, short_burst * 1.10) and target_eff_hp < 1200 and near_count <= 1
	local is_tanky = visible and (target_eff_hp >= 2100 or (target_eff_hp >= 1500 and target_eff_hp > short_burst * 1.8))
	local meteor_ready = my_mana >= 200 and H.can_dyn_spell(me, "chaos_meteor", target, tr, false, dist)
	local meteor_just = H.meteor_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, now, nil) or air_rem >= 0.25
	local ss_ready = my_mana >= 175 and H.can_dyn_spell(me, "sun_strike", target, tr, false, dist)
	local is_stationary = visible and (not tr.invuln) and (not tr.out_of_game) and (tr.idle_since ~= nil) and ((now - tr.idle_since) >= 0.35)
	local qe_cs_ss = (wv == 0) and visible and tr.cold_snapped and H.cold_snap_pressure_active(me, target, tr, now) and now >= (tr.zigzag_until or 0)
	local ss_usable = air_rem >= 1.10 or ctrl_rem >= 0.85 or (not ui.smart_dyn_ss:Get()) or (tr and (tr.ice_walled or qe_cs_ss or (tr.cold_snapped and tr.ms < 275) or (is_stationary and not is_elusive) or (tr.ms and tr.ms <= 255 and not tr.ready_escape)))
	local ss_lethal_ready = visible and ss_ready and dmg_ss >= target_eff_hp and ss_usable
	local kite_on = ui.hitrun:Get() and ui.kiting:Get()
	local has_ranged_dyn = H.dyn_spell_can_use(me, "tornado") or H.dyn_spell_can_use(me, "cold_snap") or H.dyn_spell_can_use(me, "emp") or H.dyn_spell_can_use(me, "chaos_meteor") or H.dyn_spell_can_use(me, "deafening_blast")
	return {
		my_mana = my_mana,
		target_eff_hp = target_eff_hp,
		dmg_ss = dmg_ss,
		dmg_meteor = dmg_meteor,
		dmg_emp = dmg_emp,
		dmg_blast = dmg_blast,
		is_melee_threat = is_melee_threat,
		is_elusive = is_elusive,
		ready_mobility = ready_mobility,
		ready_bkb_immune = ready_bkb_immune,
		ready_dispel = ready_dispel,
		ready_item_dispel = ready_item_dispel,
		ready_item_bkb = ready_item_bkb,
		ready_ab_bkb = ready_ab_bkb,
		ready_ab_dispel = ready_ab_dispel,
		ready_reflect = ready_reflect,
		has_catch_hex = has_catch_hex,
		has_catch_silence = has_catch_silence,
		mana_heavy = mana_heavy,
		is_squishy = is_squishy,
		is_tanky = is_tanky,
		save_mana_for_meteor = my_mana < 420 and meteor_ready and meteor_just and dmg_meteor >= dmg_emp * 1.35,
		save_mana_for_ss = my_mana < 360 and ss_lethal_ready,
		wall_max_d = (not has_ranged_dyn) and 700 or (kite_on and 605 or (is_melee_threat and 520 or 590)),
		target_silenced = visible and NPC.IsSilenced(target) == true or false,
		target_muted = visible and NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_MUTED) == true or false,
	}
end

function H.dyn_mana_skip_filler(me, sid, ctx, lv)
	if not ctx or (not ctx.save_mana_for_ss and not ctx.save_mana_for_meteor) then return false end
	if sid ~= "emp" and sid ~= "alacrity" and sid ~= "forge_spirit" and sid ~= "ice_wall" then
		return false
	end
	local def = K.SPELLS[sid]
	local ab = def and NPC.GetAbility(me, def.ability) or nil
	local cost = ab and Ability.GetManaCost(ab) or 0
	if ctx.save_mana_for_ss and (ctx.my_mana - cost) < 175 then
		return true
	end
	if ctx.save_mana_for_meteor and (ctx.my_mana - cost) < 200 then
		if sid == "emp" and ctx.mana_heavy and (lv.W or 0) >= (lv.E or 0) then
			return false
		end
		return true
	end
	return false
end

function H.slot_ability_to_id(ab_name, want_cata, me)
	if not ab_name then return nil end
	if ab_name == "invoker_sun_strike" then
		if want_cata and me and H.has_scepter(me) then
			return "cataclysm"
		end
		return "sun_strike"
	end
	for id, def in pairs(K.SPELLS) do
		if id ~= "cataclysm" and def.ability == ab_name then
			return id
		end
	end
	return nil
end

function H.evade_ratio(me, target, tr, sid, now)
	if not target or not tr then return 0 end
	local delay_s, eff_aoe
	if sid == "sun_strike" or sid == "cataclysm" then
		delay_s = 1.70
		eff_aoe = 175
	elseif sid == "chaos_meteor" then
		delay_s = 1.30
		eff_aoe = 260
	elseif sid == "emp" then
		delay_s = 2.90
		eff_aoe = 675
	else
		return 0
	end
	if tr.channel_tp or tr.channel_spell then
		return 0
	end
	local ctrl_end = math.max(tr.disable_end or 0, tr.cyclone_end or 0, tr.landing_end or 0)
	local ctrl_win = math.max(0, ctrl_end - now)
	if ctrl_win >= delay_s - 0.12 then
		return 0
	end
	local ms = tr.ms or 320
	if tr.ice_walled then
		ms = math.min(ms, 115)
	elseif tr.cold_snapped then
		ms = ms * 0.65
	end
	if sid == "emp" and me and H.has_emp_shard(me) then
		ms = math.max(0, ms - 150)
	end
	local escape_r = 0
	local silenced = Entity.IsNPC(target) and not tr.dormant and NPC.IsSilenced(target)
	local muted = Entity.IsNPC(target) and not tr.dormant and NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_MUTED)
	if (not tr.rooted) and (((not silenced) and tr.ready_ab_mobility) or ((not muted) and tr.ready_item_mobility)) then
		escape_r = 450
	end
	local walk_t = math.max(0, delay_s - ctrl_win)
	return (ms * walk_t + escape_r) / math.max(1, eff_aoe)
end

function H.is_slot2_high_value(sid)
	return sid == "chaos_meteor" or sid == "sun_strike" or sid == "cataclysm" or sid == "emp" or sid == "deafening_blast" or sid == "tornado"
end

function H.slot2_spell_justified_now(me, target, tr, sid, dist, now, ctx, cyclone_rem, ctrl_rem, target_hp, overkill_low, ss_free_ok, cata_free_ok, lv)
	if not sid or not target or not tr then return false end
	if sid == "chaos_meteor" then
		return (not overkill_low) and H.meteor_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, now, ctx)
	elseif sid == "deafening_blast" then
		return H.blast_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, target_hp, now, ctx)
	elseif sid == "emp" then
		return H.emp_is_justified(me, target, dist, tr, lv, ctrl_rem, now)
	elseif sid == "tornado" then
		return H.should_cast_tornado(me, target, dist, tr, now)
	elseif sid == "cataclysm" then
		return cata_free_ok == true
	elseif sid == "sun_strike" then
		return ss_free_ok == true
	end
	return false
end

function H.apply_slot2_protection(me, target, tr, chosen_id, info, now)
	if not info or not target or not tr or tr.invuln or tr.out_of_game or (info.air_rem or 0) > 0.05 then
		return chosen_id, nil
	end
	if chosen_id and K.ITEMS[chosen_id] then
		return chosen_id, nil
	end
	local dist = info.dist or 9999
	if (tr.channel_tp or tr.channel_spell) and (chosen_id == "cold_snap" or chosen_id == "tornado") then
		return chosen_id, nil
	end
	local lp = state.lift_plan
	if lp then
		local setup_def = K.SPELLS[lp.setup]
		local pay_def = K.SPELLS[lp.payload]
		local setup_inv = setup_def and state.d_name == setup_def.ability and state.f_name == (pay_def and pay_def.ability)
		local in_swap = pay_def and state.d_name == pay_def.ability
		local valid_lp = lp.target == target and lp.setup == "tornado" and now < (lp.expires or 0) and setup_def and pay_def
			and (in_swap or setup_inv)
			and H.can_dyn_spell(me, lp.setup, target, tr, false, dist)
			and H.should_cast_tornado(me, target, dist, tr, now)
		if valid_lp then
			return lp.setup, nil
		else
			state.lift_plan = nil
		end
	end

	local lv = info.lv or state.orb_lv or H.orb_levels(me)
	local ctx = info.ctx
	local inv_cd = info.inv_cd or 99
	local ctrl_rem = info.ctrl_rem or 0
	local cyclone_rem = info.cyclone_rem or 0
	local target_hp = info.target_hp or 9999
	local overkill_low = info.overkill_low == true
	local want_cata = info.want_cata == true
	local ss_free_ok = info.ss_free_ok == true
	local cata_free_ok = info.cata_free_ok == true
	local f_sid = H.slot_ability_to_id(state.f_name, want_cata, me)
	local d_sid = H.slot_ability_to_id(state.d_name, want_cata, me)
	local d_is_combat = d_sid ~= nil and d_sid ~= "forge_spirit" and d_sid ~= "alacrity" and d_sid ~= "ghost_walk"
		and H.can_dyn_spell(me, d_sid, target, tr, false, dist)
		and not H.dyn_mana_skip_filler(me, d_sid, ctx, lv)

	if (chosen_id == nil or chosen_id == "forge_spirit" or chosen_id == "alacrity")
		and not d_is_combat
		and (f_sid == "chaos_meteor" or f_sid == "sun_strike" or f_sid == "cataclysm" or f_sid == "emp")
		and ctrl_rem < 0.85
		and not tr.immune
		and H.can_dyn_spell(me, f_sid, target, tr, false, dist)
		and not H.dyn_mana_skip_filler(me, f_sid, ctx, lv)
		and H.evade_ratio(me, target, tr, f_sid, now) > 1.0
		and H.can_dyn_spell(me, "tornado", target, tr, false, dist)
		and H.should_cast_tornado(me, target, dist, tr, now)
	then
		chosen_id = "tornado"
	end

	if chosen_id and K.SPELLS[chosen_id] and not H.is_invoked(me, K.SPELLS[chosen_id].ability) then
		if f_sid and H.is_slot2_high_value(f_sid)
			and H.can_dyn_spell(me, f_sid, target, tr, false, dist)
			and not H.dyn_mana_skip_filler(me, f_sid, ctx, lv)
		then
			local is_f_delayed_raw = (f_sid == "sun_strike" or f_sid == "cataclysm" or f_sid == "emp")
			local orb_sum_p = (lv.Q or 0) + (lv.W or 0) + (lv.E or 0)
			local allow_f_override = (chosen_id == nil or chosen_id == "forge_spirit" or chosen_id == "alacrity")
				or (chosen_id == "tornado" and (not is_f_delayed_raw or ctrl_rem >= 1.40))
				or (chosen_id == "emp" and (lv.E or 0) >= (lv.W or 0) and orb_sum_p < 16)
			if allow_f_override and H.slot2_spell_justified_now(me, target, tr, f_sid, dist, now, ctx, cyclone_rem, ctrl_rem, target_hp, overkill_low, ss_free_ok, cata_free_ok, lv) then
				return f_sid, nil
			end
			local is_delayed = (f_sid == "chaos_meteor" or f_sid == "sun_strike" or f_sid == "cataclysm" or f_sid == "emp")
			local d_busy = d_is_combat or (d_sid and H.is_slot2_high_value(d_sid) and H.can_dyn_spell(me, d_sid, target, tr, false, dist) and not H.dyn_mana_skip_filler(me, d_sid, ctx, lv))
			if is_delayed and chosen_id == "tornado" and not d_busy and inv_cd <= 0.05 and now >= (state.slot2_swap_cd or 0) and H.evade_ratio(me, target, tr, f_sid, now) > 1.0 then
				local pay_id = (f_sid == "cataclysm" and "sun_strike" or f_sid)
				state.lift_plan = {
					target = target,
					setup = "tornado",
					payload = pay_id,
					expires = now + 2.20,
				}
				return chosen_id, pay_id
			end
		end
	end
	return chosen_id, nil
end

function H.build_dynamic_action(me, target, is_cursor, now)
	local info = {}
	local chosen_id = H.build_dynamic_action_core(me, target, is_cursor, now, info)
	if is_cursor or not target then
		return chosen_id, false
	end
	local tr = state.enemies[target]
	if not tr or info.atk_finish_2 or tr.invuln or tr.out_of_game or (info.air_rem or 0) > 0.05 then
		state.lift_plan = nil
		return chosen_id, false
	end
	local final_id, swap_payload = H.apply_slot2_protection(me, target, tr, chosen_id, info, now)
	return final_id, swap_payload or false
end

function H.build_dynamic_action_core(me, target, is_cursor, now, dyn_info)
	local lv = state.orb_lv or H.orb_levels(me)
	local tr = target and state.enemies[target] or nil
	local invuln = tr and tr.invuln or false
	local oog = tr and tr.out_of_game or false
	local ctrl_rem = tr and math.max(0, (tr.disable_end or 0) - now) or 0
	local hard_rem = tr and math.max(0, (tr.hard_disable_end or 0) - now) or 0
	local cyclone_rem = tr and math.max(0, (tr.cyclone_end or 0) - now) or 0
	local air_rem = math.max(cyclone_rem, tr and math.max(0, (tr.landing_end or 0) - now) or 0)
	local tf_hit_i, tf_lift_i = H.tornado_flight_eta(me, target, tr, now)
	if tf_hit_i then
		cyclone_rem = math.max(cyclone_rem, math.max(0, tf_hit_i - now) + tf_lift_i)
		air_rem = math.max(air_rem, cyclone_rem)
	end
	if state.atos_flight and state.atos_flight.target == target and state.atos_flight.until_at > now then
		ctrl_rem = math.max(ctrl_rem, (state.atos_flight.until_at - now) + 1.5)
	end
	local mp = Entity.GetAbsOrigin(me)
	local tp = target and H.target_pos(target, tr) or state.locked_cursor
	local dist = tp and H.dist2d(mp, tp) or 9999
	local target_hp = (target and not (tr and tr.dormant)) and Entity.GetHealth(target) or 9999
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	local atk_finish_2 = target and not is_cursor and ui.attack_in_combo:Get() and air_rem <= 0.05 and not invuln and not oog and H.can_finish_with_attacks_now(me, target, tr, 2, now)
	local overkill_low = (target and not is_cursor and target_hp < math.min(200, (NPC.GetTrueDamage(me) or 65) * 1.8) and dist <= atk_r - 60 and H.can_finish_with_attacks_now(me, target, tr, 2, now)) or atk_finish_2
	local ref_pos = tp
	local _, near_count = H.count_alive_enemy_heroes(me, ref_pos, now)
	local want_cata = false
	if is_cursor then
		want_cata = H.should_use_cursor_cataclysm(me, ref_pos, now)
	elseif target then
		want_cata = H.should_use_cataclysm(me, target, tr, target_hp, dist, now)
	end
	local inv_ab = NPC.GetAbility(me, "invoker_invoke")
	local inv_cd = inv_ab and Ability.GetCooldown(inv_ab) or 99
	local orb_sum = (lv.Q or 0) + (lv.W or 0) + (lv.E or 0)
	local raw_inv_len = (inv_ab and Ability.GetCooldownLength and Ability.GetCooldownLength(inv_ab)) or 0
	local est_inv_cd = (raw_inv_len > 0.1) and raw_inv_len or math.max(0.7, 7.0 - 0.3 * orb_sum)
	local slow_invoke = (orb_sum < 15) or (inv_cd > 0.35) or (est_inv_cd > 2.20)
	if atk_finish_2 then
		if dyn_info then
			dyn_info.atk_finish_2 = true
		end
		return nil, false
	end
	local ctx = (not is_cursor and target and tr) and H.assess_dynamic_context(me, target, tr, lv, dist, near_count, cyclone_rem, air_rem, ctrl_rem, now) or nil
	local is_stationary = (tr ~= nil) and (not tr.dormant) and (not tr.invuln) and (not tr.out_of_game)
		and (tr.idle_since ~= nil) and ((now - tr.idle_since) >= 0.35)
	local qe_cs_ss = ((lv.W or 0) == 0) and (tr ~= nil) and (not tr.dormant) and (not tr.invuln) and (not tr.out_of_game)
		and tr.cold_snapped and H.cold_snap_pressure_active(me, target, tr, now) and now >= (tr.zigzag_until or 0)
	local target_held_or_still = (tr ~= nil) and (
		tr.ice_walled
		or qe_cs_ss
		or (tr.cold_snapped and tr.ms < 275)
		or (tr.ms and tr.ms <= 255)
		or is_stationary
		or tr.channel_spell
		or tr.channel_tp
	)
	local sw_phase = (not is_cursor) and H.scepter_wall_state(me, target, tr, now) or nil
	local curse_t, curse_exact = nil, false
	if not is_cursor and target and tr then
		curse_t, curse_exact = H.winters_curse_release_time(me, target, tr, now)
	end
	local curse_rem = curse_t and math.max(0, curse_t - now) or 0
	if curse_t and not curse_exact then
		curse_rem = math.max(curse_rem, 3.0)
	end
	if curse_rem > 0 then
		ctrl_rem = math.max(ctrl_rem, curse_rem)
	end
	local curse_hold = curse_rem > 1.65
	local cata_free_ok = false
	if is_cursor then
		cata_free_ok = want_cata
	elseif target ~= nil then
		cata_free_ok = (not sw_phase) and (not curse_hold) and want_cata and not (ctx and ctx.is_squishy)
			and (not H.should_skip_delayed_after_tornado_fail(target, tr, now, nil))
			and (not ui.smart_dyn_ss:Get() or ctrl_rem >= 1.40 or (target_held_or_still and is_stationary and not tr.ready_escape))
	end
	local cata_blocks_ss = cata_free_ok and H.can_dyn_spell(me, "cataclysm", target, tr, is_cursor, dist)
	local ab_dyn = state.active_blast
	local ab_dyn_stale = ab_dyn ~= nil and tr ~= nil and (not tr.dormant) and (tr.cyclone_end or 0) <= now and now > (ab_dyn.hit_at or 0) + 0.35 and (tr.blast_kb_end or 0) <= now + 0.05
	local in_blast_kb = (tr ~= nil) and (((tr.blast_kb_end or 0) > now) or (ab_dyn ~= nil and (not ab_dyn_stale) and (not ab_dyn.target or ab_dyn.target == target) and (ab_dyn.end_at or 0) > now))
	local ss_free_ok = false
	if is_cursor then
		ss_free_ok = not cata_blocks_ss
	elseif target ~= nil then
		ss_free_ok = (not sw_phase) and (not curse_hold) and (not cata_blocks_ss) and (not overkill_low)
			and (not H.should_skip_ss_after_tornado_miss(target, tr, now))
			and (not ui.smart_dyn_ss:Get() or ctrl_rem >= 1.40 or in_blast_kb or (target_held_or_still and not tr.ready_escape))
	end

	if dyn_info then
		dyn_info.lv = lv
		dyn_info.ctx = ctx
		dyn_info.dist = dist
		dyn_info.inv_cd = inv_cd
		dyn_info.air_rem = air_rem
		dyn_info.ctrl_rem = ctrl_rem
		dyn_info.cyclone_rem = cyclone_rem
		dyn_info.target_hp = target_hp
		dyn_info.overkill_low = overkill_low
		dyn_info.want_cata = want_cata
		dyn_info.ss_free_ok = ss_free_ok
		dyn_info.cata_free_ok = cata_free_ok
	end

	if not is_cursor and target then
		local crafted_torn_after_cs = ui.cast_crafted:Get()
			and H.is_invoked(me, K.SPELLS.tornado.ability)
			and state.recent_cold_snap ~= nil and state.recent_cold_snap.target == target and now < (state.recent_cold_snap.until_at or 0)
		local defer_dyn_tornado = ((not state.combo_did_cast) or crafted_torn_after_cs)
			and H.can_dyn_spell(me, "tornado", target, tr, false, dist)
			and H.should_cast_tornado(me, target, dist, tr, now, crafted_torn_after_cs)
		local smart_id = H.pick_smart_item_internal(me, target, dist, tr, now, nil, defer_dyn_tornado)
		if smart_id then return smart_id, false end
	end

	local me_hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
	local has_ready_hammer = false
	if not is_cursor and target and ui.items_enable:Get() and me_hp_pct >= 0.25 and H.count_free_threats_near(me, target, 720) <= 2 then
		for _, hid in ipairs({ "starforge", "meteor_hammer" }) do
			if H.is_hud_item_enabled(hid, "off") then
				local ok_h, ent_h, def_h = H.can_cast_action(me, hid, false)
				if ok_h and ent_h then
					local _, edge_h = H.hammer_edge_reach(me, ent_h, def_h, hid)
					if dist <= edge_h + 260 then
						has_ready_hammer = true
						break
					end
				end
			end
		end
	end
	if not is_cursor and target and not state.combo_did_cast and air_rem <= 0.05 and not invuln and not oog and has_ready_hammer
		and not (tr and (tr.ready_escape or tr.ready_bkb_immune or tr.ready_dispel))
		and H.can_dyn_spell(me, "tornado", target, tr, false, dist)
		and H.should_cast_tornado(me, target, dist, tr, now)
	then
		return "tornado", false
	end

	if (ui.cast_crafted:Get() or inv_cd > 0.35) and air_rem <= 0.05 and not invuln and not oog then
		local is_cs_now = (tr and tr.cold_snapped) or (state.recent_cold_snap ~= nil and state.recent_cold_snap.target == target and now < (state.recent_cold_snap.until_at or 0))
		local melee_ready_torn = (not is_cursor) and target and ctx and ctx.is_melee_threat and dist <= 400
			and H.is_invoked(me, K.SPELLS.tornado.ability)
			and H.can_dyn_spell(me, "tornado", target, tr, false, dist)
			and H.should_cast_tornado(me, target, dist, tr, now, ui.cast_crafted:Get())
		if melee_ready_torn then
			return "tornado", false
		end
		local suppress_torn_escape = ctx and (ctx.ready_mobility or ctx.ready_bkb_immune) and dist <= 850
			and not is_cs_now
			and H.can_dyn_spell(me, "cold_snap", target, tr, false, dist)
			and not (ctx.has_catch_hex or (ctx.has_catch_silence and not ctx.ready_item_dispel and not ctx.ready_bkb_immune))
		local want_long_torn = (not is_cursor) and target and ((not state.combo_did_cast) or dist > 480 or (ctx and ctx.is_melee_threat and dist <= 400))
			and not suppress_torn_escape
			and H.is_invoked(me, K.SPELLS.tornado.ability)
			and H.can_dyn_spell(me, "tornado", target, tr, false, dist)
			and H.should_cast_tornado(me, target, dist, tr, now, ui.cast_crafted:Get())
		if want_long_torn then
			return "tornado", false
		end
		local crafted_order = { "cold_snap", "chaos_meteor", "deafening_blast", "tornado", "emp", "ice_wall", "forge_spirit", "alacrity" }
		if inv_cd > 0.35 then
			crafted_order[#crafted_order + 1] = "cataclysm"
			crafted_order[#crafted_order + 1] = "sun_strike"
		end
		local blast_finish_now = target and not is_cursor and ctx and (ctx.target_eff_hp <= math.max(340, (ctx.dmg_blast or 220) * 1.15)) and H.can_dyn_spell(me, "deafening_blast", target, tr, false, dist)
		local melee_dive_avoid_wall = ctx and ctx.is_melee_threat and not is_cursor and dist <= 400
			and (H.can_dyn_spell(me, "tornado", target, tr, false, dist) or H.can_dyn_spell(me, "deafening_blast", target, tr, false, dist))
		for _, sid in ipairs(crafted_order) do
			if H.dyn_spell_can_use(me, sid) and H.is_invoked(me, K.SPELLS[sid].ability) then
				if H.can_dyn_spell(me, sid, target, tr, is_cursor, dist) then
					if H.dyn_mana_skip_filler(me, sid, ctx, lv) then
					elseif (sid == "forge_spirit" or sid == "alacrity") and target and not is_cursor and inv_cd <= 0.35 and (dist > 540 or blast_finish_now) then
					elseif curse_rem > 0.25 and (sid == "cold_snap" or sid == "ice_wall" or sid == "deafening_blast") then
					elseif curse_rem > 1.30 and sid == "chaos_meteor" then
					elseif curse_rem > 2.85 and sid == "emp" then
					elseif sid == "cold_snap" and is_cs_now then
					elseif sid == "ice_wall" and ((tr and tr.ice_walled) or melee_dive_avoid_wall or (not is_cursor and not H.has_quas_scepter(me) and (dist > (ctx and ctx.wall_max_d or 440) or (target and dist > 400 and inv_cd <= 0.35 and not is_cs_now and H.can_dyn_spell(me, "cold_snap", target, tr, false, dist))))) then
					elseif sid == "chaos_meteor" and target and not is_cursor and (overkill_low or not H.meteor_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, now, ctx)) then
					elseif sid == "deafening_blast" and target and not is_cursor and not H.blast_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, target_hp, now, ctx) then
					elseif sid == "emp" and target and not is_cursor and not H.emp_is_justified(me, target, dist, tr, lv, ctrl_rem, now) then
					elseif sid == "tornado" and target and not is_cursor and ((suppress_torn_escape and not (ctx and ctx.is_melee_threat and dist <= 400)) or not H.should_cast_tornado(me, target, dist, tr, now, ui.cast_crafted:Get())) then
					elseif sid == "cataclysm" and not cata_free_ok then
					elseif sid == "sun_strike" and not ss_free_ok then
					else
						return sid, false
					end
				end
			end
		end
	end

	if air_rem > 0.05 and not is_cursor then
		local ready_hammer, ready_hammer_d, ready_hammer_walk = nil, 2.50, 0
		if ui.items_enable:Get() then
			local walk_reach = math.min(280, math.max(40, (air_rem - 1.2) * (NPC.GetMoveSpeed(me) or 300) * 0.75))
			for _, hid in ipairs({ "starforge", "meteor_hammer" }) do
				if H.is_hud_item_enabled(hid, "off") then
					local ok_h, ent_h, def_h = H.can_cast_action(me, hid, false)
					if ok_h and ent_h then
						local r_h, edge_h = H.hammer_edge_reach(me, ent_h, def_h, hid)
						if dist <= edge_h + walk_reach and H.hammer_ready_for_target(me, hid, target, tr, dist, r_h, now, air_rem, hard_rem, ctrl_rem) then
							ready_hammer = hid
							ready_hammer_d = H.hammer_total_delay(me, hid)
							ready_hammer_walk = math.max(0, dist - edge_h) / math.max(200, NPC.GetMoveSpeed(me) or 300)
							break
						end
					end
				end
			end
		end
		local emp_skip = (lv.W < 5) and H.dyn_mana_skip_filler(me, "emp", ctx, lv)
		if ready_hammer then
			if not emp_skip and H.can_dyn_spell(me, "emp", target, tr, false, dist)
				and H.is_invoked(me, K.SPELLS.emp.ability)
				and lv.W >= 2
				and H.emp_has_value(me, target, tr, lv, now)
				and (air_rem - ready_hammer_walk) >= ready_hammer_d + 0.25
			then
				return "emp", false
			end
			return ready_hammer, false
		end
		local ss_air_overkill = ctx and ctx.is_squishy and ctx.target_eff_hp <= 400 and dist <= atk_r + 120
		local cata_air_want = want_cata and not (ctx and ctx.is_squishy) and H.can_dyn_spell(me, "cataclysm", target, tr, false, dist)
		if cata_air_want and tr and tr.ready_bkb_immune and near_count < 2 and ctx
			and not ctx.has_catch_hex
			and not (not ctx.ready_item_bkb and ctx.has_catch_silence)
		then
			cata_air_want = false
		end
		local has_q_scep_air = H.has_quas_scepter(me)
		if air_rem <= 0.42 and tr and (tr.ready_bkb_immune or tr.ready_mobility or tr.ready_dispel) then
			local catch_urgent = H.pick_air_landing_item(me, target, dist, tr, now)
			if catch_urgent == "hex" or catch_urgent == "abyssal" or catch_urgent == "bloodthorn" or catch_urgent == "orchid" then
				return catch_urgent, false
			end
		end
		local meteor_is_invoked = H.is_invoked(me, K.SPELLS.chaos_meteor.ability)
		local ss_is_invoked = H.is_invoked(me, K.SPELLS.sun_strike.ability)
		local meteor_air_avail = (not overkill_low) and H.dyn_spell_can_use(me, "chaos_meteor") and H.can_cast_action(me, "chaos_meteor", true)
			and (meteor_is_invoked or (inv_ab ~= nil and Ability.GetCooldown(inv_ab) <= math.max(0.15, air_rem - 0.85)))
		local emp_is_invoked = H.is_invoked(me, K.SPELLS.emp.ability)
		local ss_in_f = (state.f_name == K.SPELLS.sun_strike.ability)
		local meteor_ready_slot = meteor_is_invoked and meteor_air_avail
		local ss_ready_slot = ss_is_invoked and (cata_air_want or (not overkill_low and not ss_air_overkill))
			and (H.can_dyn_spell(me, "cataclysm", target, tr, false, dist) or H.can_dyn_spell(me, "sun_strike", target, tr, false, dist))
		local meteor_rolling = state.active_meteor ~= nil and now < (state.active_meteor.end_at or 0)
		local blast_air_avail = H.dyn_spell_can_use(me, "deafening_blast") and H.can_cast_action(me, "deafening_blast", true) and not H.is_invoked(me, K.SPELLS.deafening_blast.ability)
		local save_inv_for_blast = meteor_rolling and blast_air_avail and (not emp_is_invoked) and (air_rem < est_inv_cd + 0.85)
		local slow_emp_block = (not emp_is_invoked) and (lv.E >= 1) and (
			(est_inv_cd > 2.20 and (meteor_ready_slot or meteor_air_avail or ss_ready_slot or (meteor_rolling and blast_air_avail)))
			or (meteor_air_avail and air_rem < est_inv_cd + 1.40)
			or save_inv_for_blast
		)
		local save_inv_for_meteor = meteor_air_avail and (not meteor_is_invoked)
			and (not emp_is_invoked)
			and (lv.E >= lv.W or (lv.E >= 3 and air_rem <= 2.35))
			and (air_rem < est_inv_cd + 1.25)
		local f_holds_burst = false
		if ((slow_invoke and air_rem <= 2.90) or (est_inv_cd > 2.20 and air_rem < est_inv_cd + 1.15)) and inv_cd <= 0.05 and state.f_name then
			if state.f_name == K.SPELLS.chaos_meteor.ability then
				if not overkill_low and H.dyn_spell_can_use(me, "chaos_meteor") and H.can_cast_action(me, "chaos_meteor", true) then
					f_holds_burst = true
				end
			elseif state.f_name == K.SPELLS.sun_strike.ability then
				if (cata_air_want or (not overkill_low and not ss_air_overkill))
					and ((H.dyn_spell_can_use(me, "cataclysm") and H.can_cast_action(me, "cataclysm", true))
						or (H.dyn_spell_can_use(me, "sun_strike") and H.can_cast_action(me, "sun_strike", true)))
				then
					f_holds_burst = true
				end
			end
		end
		local can_fit_emp_first = (not emp_skip) and (not save_inv_for_meteor) and (not slow_emp_block)
			and lv.W >= 2 and air_rem >= 2.00 and air_rem <= 3.75
			and H.can_dyn_spell(me, "emp", target, tr, false, dist)
			and H.emp_has_value(me, target, tr, lv, now)
			and (emp_is_invoked or (inv_cd <= 0.05 and ((not ss_in_f) or air_rem >= 1.72 + est_inv_cd)))
		if ui.cast_crafted:Get() then
			local ss_air_ok = (air_rem >= 1.38 or (air_rem >= 1.05 and tr and (tr.ice_walled or tr.cold_snapped)))
			for _, csid in ipairs({ "emp", "cataclysm", "sun_strike", "chaos_meteor", "ice_wall", "deafening_blast", "cold_snap" }) do
				if H.is_invoked(me, K.SPELLS[csid].ability)
					and H.can_dyn_spell(me, csid, target, tr, false, dist)
					and not H.dyn_mana_skip_filler(me, csid, ctx, lv)
				then
					if csid == "emp" and not emp_skip and lv.W >= 2 and air_rem >= 0.45 and air_rem <= 3.75 and (not meteor_air_avail or air_rem > 1.45) and H.emp_has_value(me, target, tr, lv, now) then
						return csid, false
					elseif csid == "cataclysm" and not can_fit_emp_first and cata_air_want and air_rem <= 3.10 and ss_air_ok then
						return csid, false
					elseif csid == "sun_strike" and not can_fit_emp_first and not cata_air_want and not overkill_low and not ss_air_overkill and air_rem <= 3.10 and ss_air_ok then
						return csid, false
					elseif csid == "chaos_meteor" and not overkill_low and air_rem <= 2.15 and air_rem >= 0.10 then
						return csid, false
					elseif csid == "ice_wall" and not meteor_air_avail and (has_q_scep_air or dist <= 650) and air_rem <= (has_q_scep_air and 3.10 or 1.55) and not (tr and tr.ice_walled) then
						return csid, false
					elseif csid == "deafening_blast" and not meteor_air_avail and air_rem <= 1.15 then
						return csid, false
					elseif csid == "cold_snap" and (not meteor_air_avail or (air_rem <= 0.42 and tr and (tr.ready_escape or tr.ready_bkb_immune or tr.ready_dispel))) and air_rem <= 0.55 and not (tr and tr.cold_snapped) then
						return csid, false
					end
				end
			end
		end
		if not emp_skip and not save_inv_for_meteor and not slow_emp_block
			and (emp_is_invoked or not meteor_air_avail or air_rem >= 1.75)
			and (not f_holds_burst or emp_is_invoked)
			and H.can_dyn_spell(me, "emp", target, tr, false, dist) and lv.W >= 2 and air_rem >= 0.45 and air_rem <= 3.75 and H.emp_has_value(me, target, tr, lv, now)
		then
			return "emp", false
		end
		if has_q_scep_air and air_rem >= 0.75 and air_rem <= 3.10 and not (tr and tr.ice_walled)
			and H.is_invoked(me, K.SPELLS.ice_wall.ability)
			and H.can_dyn_spell(me, "ice_wall", target, tr, false, dist)
			and not H.dyn_mana_skip_filler(me, "ice_wall", ctx, lv)
		then
			local ss_imm = (cata_air_want and air_rem <= 2.00 and air_rem >= 1.38)
				or (not cata_air_want and not overkill_low and not ss_air_overkill and air_rem <= 2.00 and air_rem >= 1.38 and H.can_dyn_spell(me, "sun_strike", target, tr, false, dist))
			local met_imm = (not overkill_low) and air_rem <= 1.60 and air_rem >= 0.10 and H.can_dyn_spell(me, "chaos_meteor", target, tr, false, dist)
			if not ss_imm and not met_imm then
				return "ice_wall", false
			end
		end
		local cyc_seq = { "cataclysm", "sun_strike", "chaos_meteor", "deafening_blast", "ice_wall", "cold_snap", "forge_spirit", "alacrity" }
		local ss_cyc_ok = (air_rem >= 1.38 or (air_rem >= 1.05 and tr and (tr.ice_walled or tr.cold_snapped)))
		for _, sid in ipairs(cyc_seq) do
			if (not f_holds_burst or H.is_invoked(me, K.SPELLS[sid].ability))
				and H.can_dyn_spell(me, sid, target, tr, false, dist)
				and not H.dyn_mana_skip_filler(me, sid, ctx, lv)
			then
				if sid == "cataclysm" and cata_air_want and air_rem <= 3.10 and ss_cyc_ok then
					return sid, false
				elseif sid == "sun_strike" and not cata_air_want and not overkill_low and not ss_air_overkill and air_rem <= 3.10 and ss_cyc_ok then
					return sid, false
				elseif sid == "chaos_meteor" and not overkill_low and air_rem <= 2.15 and air_rem >= 0.10 then
					return sid, false
				elseif sid == "ice_wall" and (has_q_scep_air or (not meteor_air_avail and dist <= 650)) and air_rem <= (has_q_scep_air and 3.10 or 1.55) and not (tr and tr.ice_walled) then
					return sid, false
				elseif sid == "deafening_blast" and not (meteor_air_avail and air_rem <= 2.15) and air_rem <= 1.15 then
					return sid, false
				elseif sid == "cold_snap" and not meteor_air_avail and air_rem <= 0.55 and not (tr and tr.cold_snapped) then
					return sid, false
				elseif (sid == "forge_spirit" or sid == "alacrity") and air_rem > 2.10 and dist <= 620 and not slow_invoke then
					return sid, false
				end
			end
		end
		local aoe_pending = (ready_hammer ~= nil)
			or (not emp_skip and lv.W >= 2 and air_rem > 0.45 and H.can_dyn_spell(me, "emp", target, tr, false, dist) and H.emp_has_value(me, target, tr, lv, now))
			or (cata_air_want and air_rem >= 1.38)
			or (not cata_air_want and not overkill_low and not ss_air_overkill and air_rem >= 1.38 and H.can_dyn_spell(me, "sun_strike", target, tr, false, dist))
			or (not overkill_low and air_rem >= 0.10 and H.can_dyn_spell(me, "chaos_meteor", target, tr, false, dist))
			or (air_rem > 0.60 and H.can_dyn_spell(me, "deafening_blast", target, tr, false, dist))
		if air_rem <= 0.55 or not aoe_pending then
			local catch_id = H.pick_air_landing_item(me, target, dist, tr, now)
			if catch_id then return catch_id, false end
		end
		return nil, false
	end

	if invuln or oog then
		return nil, false
	end

	if ctrl_rem > 0.35 and not invuln and not oog and not is_cursor then
		local elusive_root = ctx and (hard_rem < 0.85) and (
			((not ctx.target_muted) and tr and (tr.ready_item_dispel or tr.ready_item_bkb))
			or ((not ctx.target_silenced) and tr and (tr.ready_ab_dispel or tr.ready_ab_bkb))
			or ((not (tr and tr.rooted)) and (
				((not ctx.target_silenced) and tr and tr.ready_ab_mobility)
				or ((not ctx.target_muted) and tr and tr.ready_item_mobility)
			))
		)
		local ctrl_seq = { "cataclysm", "sun_strike", "chaos_meteor", "cold_snap", "ice_wall", "deafening_blast", "emp", "forge_spirit", "alacrity" }
		for _, sid in ipairs(ctrl_seq) do
			if H.can_dyn_spell(me, sid, target, tr, false, dist) and not H.dyn_mana_skip_filler(me, sid, ctx, lv) then
				if curse_hold and (sid == "cataclysm" or sid == "sun_strike") then
				elseif curse_rem > 0.25 and (sid == "cold_snap" or sid == "ice_wall" or sid == "deafening_blast") then
				elseif curse_rem > 1.30 and sid == "chaos_meteor" then
				elseif curse_rem > 2.85 and sid == "emp" then
				elseif sid == "cataclysm" and want_cata and not (ctx and ctx.is_squishy) and not elusive_root and ctrl_rem >= 1.45 then
					return sid, false
				elseif sid == "sun_strike" and not cata_blocks_ss and not overkill_low and not elusive_root and (ctrl_rem >= 1.45 or (ctrl_rem >= 1.10 and not (ctx and ctx.is_elusive))) then
					return sid, false
				elseif sid == "ice_wall" and (H.has_quas_scepter(me) or dist <= (ctx and ctx.wall_max_d or 440)) and not (tr and tr.ice_walled) then
					return sid, false
				elseif sid == "chaos_meteor" and not overkill_low and ctrl_rem >= 0.50 then
					return sid, false
				elseif sid == "cold_snap" and not (tr and tr.cold_snapped) then
					return sid, false
				elseif sid == "deafening_blast" and not H.blast_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, target_hp, now, ctx) then
				elseif sid == "emp" and H.emp_is_justified(me, target, dist, tr, lv, ctrl_rem, now) then
					return sid, false
				elseif sid ~= "sun_strike" and sid ~= "cataclysm" and sid ~= "ice_wall" and sid ~= "chaos_meteor" and sid ~= "emp" then
					return sid, false
				end
			end
		end
		local defer_mh = (want_cata and not (ctx and ctx.is_squishy) and H.dyn_heavy_spell_ready(me, "cataclysm"))
			or (not want_cata and not overkill_low and H.dyn_heavy_spell_ready(me, "sun_strike"))
		if ui.items_enable:Get() then
			for _, hid in ipairs({ "starforge", "meteor_hammer" }) do
				if H.is_hud_item_enabled(hid, "off") then
					local ok_h, ent_h, def_h = H.can_cast_action(me, hid, false)
					if ok_h and ent_h then
						local r_h, edge_h = H.hammer_edge_reach(me, ent_h, def_h, hid)
						if dist <= edge_h + 40 and H.hammer_ready_for_target(me, hid, target, tr, dist, r_h, now, air_rem, hard_rem, ctrl_rem) then
							local mh_d = H.hammer_total_delay(me, hid)
							if not defer_mh or hard_rem >= mh_d + 0.65 then
								return hid, false
							end
						end
					end
				end
			end
		end
	end

	if tr and tr.immune and not invuln and not oog and not is_cursor then
		local brem = math.max(0, (tr.bkb_end or 0) - now)
		if brem > 0 then
			local bkb_hold_meteor = (est_inv_cd > 2.20) and (lv.E >= 1) and (not H.is_invoked(me, K.SPELLS.emp.ability))
				and (state.f_name == K.SPELLS.chaos_meteor.ability) and not overkill_low and H.can_cast_action(me, "chaos_meteor", true)
			if brem <= 3.05 and not bkb_hold_meteor and H.can_dyn_spell(me, "emp", target, tr, false, dist) and H.emp_has_value(me, target, tr, lv, now) then
				return "emp", false
			elseif brem <= 1.85 and not overkill_low and H.can_dyn_spell(me, "chaos_meteor", target, tr, false, dist) then
				return "chaos_meteor", false
			elseif brem <= 1.40 and H.can_dyn_spell(me, "deafening_blast", target, tr, false, dist) then
				return "deafening_blast", false
			elseif brem <= (H.has_quas_scepter(me) and 1.85 or 1.20) and (H.has_quas_scepter(me) or dist <= (ctx and ctx.wall_max_d or 440)) and H.can_dyn_spell(me, "ice_wall", target, tr, false, dist) then
				return "ice_wall", false
			elseif brem <= 1.40 and H.can_dyn_spell(me, "tornado", target, tr, false, dist) and H.should_cast_tornado(me, target, dist, tr, now) then
				return "tornado", false
			end
		end
	end

	local after_blink = (now - (state.last_blink_at or 0)) <= 1.25
	local free_seq
	if after_blink and target and not is_cursor and dist <= 340 and not (tr and tr.ice_walled) and H.can_dyn_spell(me, "ice_wall", target, tr, false, dist) then
		if ctx and ctx.is_elusive and not (tr and tr.cold_snapped) then
			free_seq = { "cold_snap", "ice_wall", "cataclysm", "sun_strike", "chaos_meteor", "deafening_blast", "emp", "tornado", "forge_spirit", "alacrity" }
		else
			free_seq = { "ice_wall", "cold_snap", "cataclysm", "sun_strike", "chaos_meteor", "deafening_blast", "emp", "tornado", "forge_spirit", "alacrity" }
		end
	elseif ctx and ctx.is_melee_threat and dist <= 360 and hard_rem < 0.35 then
		free_seq = { "tornado", "deafening_blast", "cold_snap", "chaos_meteor", "emp", "ice_wall", "alacrity", "forge_spirit", "cataclysm", "sun_strike" }
	elseif ctx and ctx.ready_bkb_immune and dist <= 920 and hard_rem < 0.35 then
		free_seq = { "cold_snap", "ice_wall", "emp", "deafening_blast", "tornado", "chaos_meteor", "sun_strike", "forge_spirit", "alacrity" }
	elseif ctx and ctx.ready_mobility and dist <= 920 then
		free_seq = { "cold_snap", "ice_wall", "deafening_blast", "sun_strike", "chaos_meteor", "emp", "tornado", "alacrity", "forge_spirit" }
	elseif ctx and ctx.ready_dispel and dist <= 920 then
		free_seq = { "cold_snap", "ice_wall", "chaos_meteor", "deafening_blast", "sun_strike", "emp", "tornado", "alacrity", "forge_spirit" }
	elseif ctx and (ctx.is_tanky or ctx.mana_heavy) then
		if dist > 460 or not state.combo_did_cast then
			if lv.E >= lv.W and lv.E >= 3 and slow_invoke then
				free_seq = { "tornado", "cold_snap", "chaos_meteor", "deafening_blast", "ice_wall", "emp", "cataclysm", "sun_strike", "forge_spirit", "alacrity" }
			else
				free_seq = { "tornado", "emp", "cold_snap", "chaos_meteor", "deafening_blast", "cataclysm", "sun_strike", "forge_spirit", "alacrity", "ice_wall" }
			end
		else
			free_seq = { "cold_snap", "chaos_meteor", "ice_wall", "deafening_blast", "emp", "forge_spirit", "alacrity", "tornado", "cataclysm", "sun_strike" }
		end
	elseif target and not is_cursor and dist <= 300 then
		if not state.combo_did_cast and not (tr and (tr.ice_walled or tr.cold_snapped)) then
			free_seq = { "tornado", "cold_snap", "chaos_meteor", "ice_wall", "deafening_blast", "cataclysm", "sun_strike", "emp", "forge_spirit", "alacrity" }
		else
			free_seq = { "cold_snap", "chaos_meteor", "ice_wall", "deafening_blast", "cataclysm", "sun_strike", "emp", "forge_spirit", "alacrity" }
		end
	elseif (lv.W or 0) == 0 and target and not is_cursor and dist > 380 then
		free_seq = { "cold_snap", "forge_spirit", "sun_strike", "ice_wall" }
	elseif lv.E >= lv.W and lv.E >= 3 then
		if target and not is_cursor and dist > 360 then
			if slow_invoke then
				free_seq = { "tornado", "cold_snap", "chaos_meteor", "deafening_blast", "ice_wall", "emp", "forge_spirit", "alacrity", "cataclysm", "sun_strike" }
			else
				free_seq = { "tornado", "cold_snap", "chaos_meteor", "deafening_blast", "emp", "ice_wall", "cataclysm", "sun_strike", "forge_spirit", "alacrity" }
			end
		elseif slow_invoke and lv.W > 0 then
			free_seq = { "cold_snap", "chaos_meteor", "ice_wall", "deafening_blast", "tornado", "emp", "forge_spirit", "alacrity", "cataclysm", "sun_strike" }
		else
			free_seq = { "cold_snap", "chaos_meteor", "ice_wall", "deafening_blast", "cataclysm", "sun_strike", "tornado", "emp", "forge_spirit", "alacrity" }
		end
	else
		free_seq = { "tornado", "emp", "cold_snap", "chaos_meteor", "ice_wall", "deafening_blast", "alacrity", "forge_spirit", "cataclysm", "sun_strike" }
	end

	for _, sid in ipairs(free_seq) do
		if H.can_dyn_spell(me, sid, target, tr, is_cursor, dist) and not H.dyn_mana_skip_filler(me, sid, ctx, lv) then
			if sid == "tornado" then
				if is_cursor or H.should_cast_tornado(me, target, dist, tr, now) then
					return sid, false
				end
			elseif sid == "cold_snap" and (tr and tr.cold_snapped or invuln) then
			elseif sid == "ice_wall" and (invuln or (tr and tr.ice_walled) or (not is_cursor and not H.has_quas_scepter(me) and dist > (ctx and ctx.wall_max_d or 440))) then
			elseif sid == "chaos_meteor" and target and not is_cursor then
				if not overkill_low and H.meteor_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, now, ctx) then
					return sid, false
				end
			elseif sid == "deafening_blast" and target and not is_cursor then
				if H.blast_is_justified(me, target, dist, tr, cyclone_rem, ctrl_rem, target_hp, now, ctx) then
					return sid, false
				end
			elseif sid == "emp" and target and not is_cursor then
				local emp_inv_g = H.is_invoked(me, K.SPELLS.emp.ability)
				local f_holds_g = (est_inv_cd > 2.20) and (lv.E >= 1) and (not emp_inv_g) and (
					(state.f_name == K.SPELLS.chaos_meteor.ability and not overkill_low and H.can_cast_action(me, "chaos_meteor", true))
					or (state.f_name == K.SPELLS.sun_strike.ability and (cata_free_ok or ss_free_ok) and H.can_cast_action(me, "sun_strike", true))
				)
				if not f_holds_g and H.emp_is_justified(me, target, dist, tr, lv, ctrl_rem, now) then return sid, false end
			elseif sid == "cataclysm" then
				if cata_free_ok then
					return sid, false
				end
			elseif sid == "sun_strike" then
				if ss_free_ok then
					return sid, false
				end
			else
				return sid, false
			end
		end
	end

	if ui.cast_crafted_disabled:Get() and not invuln and not oog and air_rem <= 0.05 then
		local cd_fallback = { "tornado", "cold_snap", "ice_wall", "cataclysm", "sun_strike", "chaos_meteor", "deafening_blast", "emp", "forge_spirit", "alacrity" }
		for _, sid in ipairs(cd_fallback) do
			local def_f = K.SPELLS[sid]
			if def_f and not H.dyn_spell_allowed(sid) and H.is_invoked(me, def_f.ability) and H.can_dyn_spell(me, sid, target, tr, is_cursor, dist) then
				if sid == "tornado" and target and not is_cursor and not H.should_cast_tornado(me, target, dist, tr, now, true) then
				elseif sid == "cold_snap" and tr and tr.cold_snapped then
				elseif sid == "ice_wall" and ((tr and tr.ice_walled) or (not is_cursor and not H.has_quas_scepter(me) and dist > (ctx and ctx.wall_max_d or 440))) then
				elseif (sid == "cataclysm" or sid == "sun_strike") and curse_hold then
				elseif sid == "cataclysm" and ((not is_cursor and not target) or not want_cata) then
				elseif sid == "sun_strike" and ((not is_cursor and not target) or cata_blocks_ss) then
				elseif curse_rem > 0.25 and (sid == "cold_snap" or sid == "ice_wall" or sid == "deafening_blast") then
				elseif curse_rem > 1.30 and sid == "chaos_meteor" then
				elseif curse_rem > 2.85 and sid == "emp" then
				elseif target and not is_cursor and (sid == "chaos_meteor" or sid == "emp" or sid == "sun_strike" or sid == "cataclysm") and H.should_skip_delayed_after_tornado_fail(target, tr, now, nil) then
				else
					return sid, false
				end
			end
		end
	end

	if ui.items_enable:Get() and not ui.mhammer_control_only:Get() and target and not invuln and not oog and not is_cursor then
		for _, hid in ipairs({ "starforge", "meteor_hammer" }) do
			if H.is_hud_item_enabled(hid, "off") then
				local ok_h, ent_h, def_h = H.can_cast_action(me, hid, false)
				if ok_h and ent_h then
					local _, edge_h = H.hammer_edge_reach(me, ent_h, def_h, hid)
					if dist <= edge_h + 40 then
						return hid, false
					end
				end
			end
		end
	end

	if ui.items_enable:Get() and H.is_hud_item_enabled("refresher", "off") and not invuln and not oog and air_rem <= 0.55 and (NPC.GetMana(me) or 0) >= 400 and (target_hp >= 450 or near_count >= 2) then
		local ok = H.can_cast_action(me, "refresher", false)
		if ok then
			local cd_count = 0
			local major_cd = false
			local seen_ab = {}
			for _, entry in ipairs(K.DYN_SPELLS) do
				local sid = entry.id
				local def = K.SPELLS[sid]
				if def and H.dyn_spell_allowed(sid) and not seen_ab[def.ability] then
					seen_ab[def.ability] = true
					local ab = NPC.GetAbility(me, def.ability)
					if ab and Ability.GetCooldown(ab) > 2.5 then
						cd_count = cd_count + 1
						if sid == "sun_strike" or sid == "cataclysm" or sid == "chaos_meteor" or sid == "deafening_blast" then
							major_cd = true
						end
					end
				end
			end
			local ss_ab_r = NPC.GetAbility(me, "invoker_sun_strike")
			local cata_double_ok = ui.cata_refresher:Get() and H.has_scepter(me) and ss_ab_r and Ability.GetCooldown(ss_ab_r) > 30
				and (near_count >= 2 or (not is_cursor and H.has_map_teamfight_for_cata(me, target, ref_pos, now)) or (is_cursor and H.should_use_cursor_cataclysm(me, ref_pos, now)))
			if (major_cd and cd_count >= ui.refresher_min_cd:Get()) or cata_double_ok then
				return "refresher", false
			end
		end
	end
	return nil, false
end

function H.move_step(me, target, now)
	if H.is_ext_move_yielding(now) or H.queue_len() >= 2 then return end
	local mp = Entity.GetAbsOrigin(me)
	if not target then
		if now - state.last_move_at < 0.24 then return end
		if ui.no_target_mode:Get() == 0 then
			local cp = Input.GetWorldCursorPos()
			if cp and (not state.last_move_pos or H.dist2d(cp, state.last_move_pos) > 35 or now - state.last_move_at >= 0.45) then
				NPC.MoveTo(me, cp, false, false, false, false, "ivp_mv", false)
				state.last_move_at = now
				state.last_move_pos = H.copy_vec(cp)
			end
		end
		return
	end
	local ms = ui.move_style:Get()
	local tr = state.enemies[target]
	if tr and tr.dormant and not ui.fog_chase:Get() then return end
	local tp = H.target_pos(target, tr)
	if tp then
		local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
		local kite_on = ui.hitrun:Get() and ui.kiting:Get()
		local eff_keep = math.min(atk_r - 25, atk_r * (ui.keep_distance:Get() / 100))
		local d = H.dist2d(mp, tp)
		if ms ~= 2 and kite_on and d < eff_keep - 20 then
			if now - state.last_move_at < 0.12 then return end
			local ax, ay = H.norm2d(mp.x - tp.x, mp.y - tp.y)
			if math.abs(ax) < 0.01 and math.abs(ay) < 0.01 then ax, ay = 1, 0 end
			local nx, ny = ax, ay
			if ms == 1 then
				local cp = Input.GetWorldCursorPos()
				if cp then
					local cx, cy, cl = H.norm2d(cp.x - mp.x, cp.y - mp.y)
					if cl > 45 and (cx * ax + cy * ay) > 0.25 then
						nx, ny = cx, cy
					end
				end
			end
			local step_d = math.max(180, math.min(340, (eff_keep - d) + 70))
			local away = H.clamp_traversable(mp, Vector(mp.x + nx * step_d, mp.y + ny * step_d, mp.z))
			if H.dist2d(mp, away) < 60 then
				local c45, s45 = 0.70710678, 0.70710678
				local a1 = H.clamp_traversable(mp, Vector(mp.x + (nx * c45 - ny * s45) * step_d, mp.y + (nx * s45 + ny * c45) * step_d, mp.z))
				local a2 = H.clamp_traversable(mp, Vector(mp.x + (nx * c45 + ny * s45) * step_d, mp.y + (-nx * s45 + ny * c45) * step_d, mp.z))
				away = H.dist2d(a1, tp) >= H.dist2d(a2, tp) and a1 or a2
			end
			NPC.MoveTo(me, away, false, false, false, false, "ivp_mv", false)
			state.last_move_at = now
			state.last_move_pos = away
			return
		end
	end
	if ms == 1 then
		if now - state.last_move_at < 0.16 then return end
		local cp = Input.GetWorldCursorPos()
		if cp and (not state.last_move_pos or H.dist2d(cp, state.last_move_pos) > 35 or now - state.last_move_at >= 0.45) then
			NPC.MoveTo(me, cp, false, false, false, false, "ivp_mv", false)
			state.last_move_at = now
			state.last_move_pos = H.copy_vec(cp)
		end
		return
	end
	if not tp or ms == 2 then return end
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	local keep_on = ui.hitrun:Get() and ui.keep_distance:Get() > 0
	local eff_keep = math.min(atk_r - 25, atk_r * (ui.keep_distance:Get() / 100))
	local stop_r = keep_on and eff_keep or math.min(atk_r - 35, 560)
	local d = H.dist2d(mp, tp)
	local chase_r = math.max(stop_r + 15, atk_r - 20)
	if d > chase_r and now - state.last_move_at >= 0.16 then
		local dst = tp
		if stop_r > 60 then
			local nx, ny = H.norm2d(mp.x - tp.x, mp.y - tp.y)
			if math.abs(nx) >= 0.01 or math.abs(ny) >= 0.01 then
				dst = H.clamp_traversable(tp, Vector(tp.x + nx * stop_r, tp.y + ny * stop_r, tp.z))
			end
		end
		NPC.MoveTo(me, dst, false, false, false, false, "ivp_mv", false)
		state.last_move_at = now
		state.last_move_pos = H.copy_vec(dst)
	end
end

function H.hold_no_stray_attack(me, now)
	if H.is_hero_channelling(me) or state.wall_turn or state.invoke_q or state.pending_cast then return end
	if H.queue_len() >= 2 then return end
	if not NPC.IsAttacking(me) then return end
	if now - (state.last_hold_at or 0) < 0.14 then return end
	local player = Players.GetLocal()
	if player then
		Player.HoldPosition(player, me, false, false, false, "ivp_hold")
		state.last_hold_at = now
	end
end

function H.is_finishable_by_attacks(me, target, max_hits)
	if not me or not target or not Entity.IsNPC(target) or not Entity.IsAlive(target) or Entity.IsDormant(target) then
		return false
	end
	if NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
		or NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_OUT_OF_GAME)
		or NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_ATTACK_IMMUNE)
	then
		return false
	end
	local tr = state.enemies[target]
	if tr and (tr.invuln or tr.out_of_game or tr.nightmared or tr.unkillable) then
		return false
	end
	local hits = max_hits or 2
	if hits >= 2 and tr and (tr.ready_escape or tr.ready_bkb_immune or tr.ready_dispel) then
		return false
	end
	local bar = NPC.GetBarriers and NPC.GetBarriers(target) or nil
	local b_all = (bar and bar.all and bar.all.current) or 0
	local b_phys = (bar and bar.physical and bar.physical.current) or 0
	local eff_hp = (Entity.GetHealth(target) or 9999) + math.max(0, b_all) + math.max(0, b_phys)
	local mult = H.clamp((NPC.GetArmorDamageMultiplier and NPC.GetArmorDamageMultiplier(target)) or 0.72, 0.15, 1.5)
	local dmg = H.unit_attack_damage(me) * mult
	if hits <= 1 then
		return eff_hp > 0 and eff_hp <= math.max(45, dmg * 0.95)
	end
	return eff_hp > 0 and eff_hp <= math.max(90, dmg * (hits - 0.08))
end

function H.is_lethal_auto_attack(me, target)
	return H.is_finishable_by_attacks(me, target, 1)
end

function H.can_finish_with_attacks_now(me, target, tr, max_hits, now)
	if not H.is_finishable_by_attacks(me, target, max_hits) then
		return false
	end
	local tr_e = tr or state.enemies[target]
	if tr_e and tr_e.dormant then
		return false
	end
	local mp = Entity.GetAbsOrigin(me)
	local tp = Entity.GetAbsOrigin(target)
	if not mp or not tp then return false end
	local dist = H.dist2d(mp, tp)
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	if dist > atk_r + 15 then
		return false
	end
	local t_now = now or GameRules.GetGameTime()
	local my_ms = NPC.GetMoveSpeed(me) or 300
	local tgt_ms = (tr_e and tr_e.ms) or NPC.GetMoveSpeed(target) or 300
	local rx, ry, rlen = H.norm2d(tp.x - mp.x, tp.y - mp.y)
	local controlled = tr_e ~= nil and (
		(tr_e.disable_end or 0) > t_now + 0.45
		or tr_e.stunned
		or tr_e.rooted
		or tr_e.is_hex
		or tr_e.ice_walled
		or (tr_e.cold_snapped and tgt_ms < 260)
	)
	local v_away = 0
	if not controlled and rlen >= 1 then
		local vx, vy, vlen = 0, 0, 0
		if tr_e then
			vx, vy = tr_e.vx or 0, tr_e.vy or 0
			vlen = math.sqrt(vx * vx + vy * vy)
		end
		if vlen < 25 and Entity.IsNPC(target) and NPC.IsRunning(target) then
			local fx, fy = H.hero_forward_2d(target)
			if fx and fy then
				vx, vy = fx * tgt_ms, fy * tgt_ms
			end
		end
		v_away = math.max(0, vx * rx + vy * ry)
	end
	local turn_t = H.clamp((NPC.GetTimeToFacePosition and NPC.GetTimeToFacePosition(me, tp)) or 0, 0, 0.35)
	local atk_cd = NPC.GetSecondsPerAttack(me, false) or 0.75
	local rem_cd = math.max(0, atk_cd - (t_now - (state.last_atk_launch_at or 0)))
	if H.is_finishable_by_attacks(me, target, 1) then
		local pred_d1 = dist + v_away * (rem_cd + turn_t + 0.35)
		if pred_d1 <= atk_r - 20 then
			return true
		end
	end
	if (max_hits or 2) >= 2 then
		if v_away >= 70 and (tgt_ms > my_ms - 25 or dist > atk_r - 170) then
			return false
		end
		if v_away >= 65 and dist > 340 and H.is_invoked(me, K.SPELLS.deafening_blast.ability) and H.can_dyn_spell(me, "deafening_blast", target, tr_e, false, dist) then
			return false
		end
		local pred_d2 = dist + v_away * (rem_cd + turn_t + 0.72) + math.max(0, tgt_ms - my_ms) * math.max(0.25, atk_cd)
		if pred_d2 <= atk_r - 55 then
			return true
		end
	end
	return false
end

function H.try_attack_or_move(me, target, now)
	if H.is_ext_move_yielding(now) then return end
	if not target then
		if not state.locked_cursor then
			H.move_step(me, nil, now)
		end
		return
	end
	local tr = state.enemies[target]
	if tr and tr.dormant then
		H.move_step(me, target, now)
		return
	end
	if (tr and (tr.invuln or tr.out_of_game)) or NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE) then
		local ms = ui.move_style:Get()
		if ms == 1 then
			H.move_step(me, target, now)
			return
		end
		local tp = H.target_pos(target, tr)
		if tp then
			local mp = Entity.GetAbsOrigin(me)
			local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
			local keep_r = atk_r * (ui.keep_distance:Get() / 100)
			local kite_on = ui.hitrun:Get() and ui.kiting:Get()
			local keep_on = ui.hitrun:Get() and ui.keep_distance:Get() > 0
			local eff_keep = math.min(atk_r - 25, keep_r)
			local d = H.dist2d(mp, tp)
			if kite_on and d < eff_keep - 20 then
				H.move_step(me, target, now)
				return
			elseif ui.hitrun:Get() and ms == 0 then
				local close_r = keep_on and math.min(atk_r - 25, math.max(eff_keep, atk_r - 45)) or math.min(atk_r - 35, 560)
				if d > close_r then
					if now - state.last_move_at >= 0.16 and H.queue_len() < 2 then
						local dst = tp
						if close_r > 60 then
							local nx, ny = H.norm2d(mp.x - tp.x, mp.y - tp.y)
							if math.abs(nx) >= 0.01 or math.abs(ny) >= 0.01 then
								dst = H.clamp_traversable(tp, Vector(tp.x + nx * close_r, tp.y + ny * close_r, tp.z))
							end
						end
						NPC.MoveTo(me, dst, false, false, false, false, "ivp_mv", false)
						state.last_move_at = now
						state.last_move_pos = H.copy_vec(dst)
					end
					return
				end
			end
		end
		H.hold_no_stray_attack(me, now)
		return
	end
	if ui.attack_in_combo:Get() and not (tr and tr.nightmared) and not NPC.HasState(target, Enum.ModifierState.MODIFIER_STATE_ATTACK_IMMUNE) and not NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_DISARMED) then
		local mp = Entity.GetAbsOrigin(me)
		local tp = Entity.GetAbsOrigin(target)
		local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
		local kite_on = ui.hitrun:Get() and ui.kiting:Get()
		local eff_keep = math.min(atk_r - 25, atk_r * (ui.keep_distance:Get() / 100))
		local finish_now = H.is_finishable_by_attacks(me, target, 2)
		local lethal_1 = H.is_lethal_auto_attack(me, target)
		local chase_atk_r = (ui.move_style:Get() == 0 and (finish_now or not kite_on)) and (atk_r + 180) or (atk_r + 50)
		local d = H.dist2d(mp, tp)
		if d <= chase_atk_r then
			if H.queue_len() >= 2 then return end
			local player = Players.GetLocal()
			local atk_cd = NPC.GetSecondsPerAttack(me, false) or 0.75
			local since_launch = now - (state.last_atk_launch_at or 0)
			local target_changed = state.last_atk_target ~= target
			if ui.hitrun:Get() then
				local ready = since_launch >= math.max(0.20, atk_cd - (finish_now and 0.12 or 0.07))
				local my_hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
				local atk_pending = (state.last_attack_at or 0) > (state.last_atk_launch_at or 0)
				local since_cmd = now - (state.last_attack_at or 0)
				local swing_wait = H.clamp(atk_cd * 0.42 + 0.30, 0.36, 1.15)
				local attacking_now = NPC.IsAttacking(me) == true
				if kite_on and not finish_now and d < eff_keep - 120 and my_hp_pct < 0.35 and not (atk_pending and attacking_now and since_cmd < swing_wait) then
					H.move_step(me, target, now)
					return
				end
				if atk_pending and not target_changed then
					if (attacking_now and since_cmd < swing_wait) or since_cmd < 0.30 then
						return
					end
				end
				if ready and player and (not attacking_now or target_changed or since_cmd >= swing_wait) and since_cmd >= (finish_now and 0.14 or 0.22) then
					Player.AttackTarget(player, me, target, false, false, false, "ivp_atk", false)
					state.last_attack_at = now
					state.last_atk_target = target
					return
				elseif not ready and not atk_pending and since_launch >= 0.03 then
					if not (lethal_1 and d <= atk_r + 40) then
						H.move_step(me, target, now)
					end
					return
				end
			else
				if kite_on and not finish_now and d < eff_keep - 65 then
					H.move_step(me, target, now)
					return
				end
				if (not NPC.IsAttacking(me) or target_changed) and (now - state.last_attack_at >= (finish_now and 0.12 or 0.24)) and player then
					Player.AttackTarget(player, me, target, false, false, false, "ivp_atk", false)
					state.last_attack_at = now
					state.last_atk_target = target
					return
				end
			end
			return
		end
	end
	H.move_step(me, target, now)
end

function H.is_my_forge(me, u)
	if not me or not u or u == me or not Entity.IsNPC(u) or not Entity.IsAlive(u) or Entity.IsDormant(u) then
		return false
	end
	if NPC.GetUnitName(u) ~= "npc_dota_invoker_forged_spirit" then
		return false
	end
	local owner = Entity.GetOwner(u) or Entity.RecursiveGetOwner(u)
	local player = Players.GetLocal()
	return owner == me or (player ~= nil and owner == player)
end

function H.forge_attack_range(me, f)
	local r = (NPC.GetAttackRange(f) or 0) + (NPC.GetAttackRangeBonus(f) or 0)
	if r < 250 then
		local ql = H.clamp((state.orb_lv and state.orb_lv.Q) or 1, 1, 9)
		r = 250 + 55 * ql
	end
	return r
end

function H.is_forge_manual_busy(f, now)
	local rec = state.forge_manual[f]
	if not rec then return false end
	if now >= (rec.max_at or 0) then
		state.forge_manual[f] = nil
		return false
	end
	if now - (rec.at or 0) < 0.45 then
		return true
	end
	if rec.kind == "hold" then
		return true
	end
	if rec.pos then
		local pf = Entity.GetAbsOrigin(f)
		if pf and H.dist2d(pf, rec.pos) <= 80 then
			state.forge_manual[f] = nil
			return false
		end
	end
	if not NPC.IsRunning(f) then
		state.forge_manual[f] = nil
		return false
	end
	return true
end

function H.spread_forged_spirits(me, player, forges, tgt, now, target_map)
	local moved = {}
	if not me or not player or not forges then
		return moved
	end
	local active = {}
	for _, f in ipairs(forges) do
		if f and Entity.IsAlive(f) and not Entity.IsDormant(f) then
			active[#active + 1] = f
		end
	end
	local n = #active
	if n < 2 then return moved end

	local min_sep = 185
	local any_pair_close = false
	local cx, cy = 0, 0
	local pos_map = {}
	for i = 1, n do
		local p = Entity.GetAbsOrigin(active[i])
		pos_map[i] = p
		if p then
			cx = cx + p.x
			cy = cy + p.y
		end
	end
	cx = cx / n
	cy = cy / n
	for i = 1, n - 1 do
		local pi = pos_map[i]
		if pi then
			for j = i + 1, n do
				local pj = pos_map[j]
				if pj and H.dist2d(pi, pj) < min_sep then
					any_pair_close = true
					break
				end
			end
		end
		if any_pair_close then break end
	end
	if not any_pair_close then return moved end

	local my_team = Entity.GetTeamNum(me)
	local threat_h = nil
	if tgt and Entity.IsNPC(tgt) and Entity.IsAlive(tgt) and Entity.IsHero(tgt) and not NPC.IsIllusion(tgt) then
		threat_h = tgt
	else
		local best_hd = 950
		for _, h in ipairs(Heroes.GetAll()) do
			if h ~= me and Entity.GetTeamNum(h) ~= my_team and H.is_target_eligible(h, me) and not NPC.IsIllusion(h) then
				local hp = Entity.GetAbsOrigin(h)
				if hp then
					local dh = H.dist2d(Vector(cx, cy, hp.z), hp)
					if dh <= best_hd then
						best_hd = dh
						threat_h = h
					end
				end
			end
		end
	end
	if not threat_h then return moved end

	table.sort(active, function(a, b)
		local pa = Entity.GetAbsOrigin(a)
		local pb = Entity.GetAbsOrigin(b)
		if pa and pb and math.abs(pa.x - pb.x) > 1 then
			return pa.x < pb.x
		end
		return (pa and pa.y or 0) < (pb and pb.y or 0)
	end)

	local planned_pos = {}
	planned_pos[1] = Entity.GetAbsOrigin(active[1])

	for idx = 2, n do
		local f = active[idx]
		local pf = Entity.GetAbsOrigin(f)
		if pf then
			local clumped = false
			for j = 1, idx - 1 do
				local p_prev = planned_pos[j]
				if p_prev and H.dist2d(pf, p_prev) < min_sep then
					clumped = true
					break
				end
			end
			if clumped and now - (state.forge_spread_at[f] or 0) >= 0.85 and H.queue_len() < 4 then
				local f_tgt = (tgt and Entity.IsNPC(tgt) and Entity.IsAlive(tgt)) and tgt or (target_map and target_map[f]) or nil
				if f_tgt and not Entity.IsAlive(f_tgt) then f_tgt = nil end
				local ref_p = (f_tgt and Entity.GetAbsOrigin(f_tgt)) or Entity.GetAbsOrigin(threat_h) or Entity.GetAbsOrigin(me)
				local ux, uy, ud = 1, 0, 0
				if ref_p then
					ux, uy, ud = H.norm2d(pf.x - ref_p.x, pf.y - ref_p.y)
				end
				if ud < 1 then ux, uy = 1, 0 end
				local tx, ty = -uy, ux
				local r_f = math.max(280, H.forge_attack_range(me, f) - 35)
				local first_s = (idx % 2 == 0) and 1 or -1
				local best_pt, best_sc = nil, -math.huge
				for _, sgn in ipairs({ first_s, -first_s }) do
					local c_raw = Vector(pf.x + tx * (sgn * 210), pf.y + ty * (sgn * 210), pf.z)
					if f_tgt and ref_p then
						local ox, oy, od = H.norm2d(c_raw.x - ref_p.x, c_raw.y - ref_p.y)
						if od > 1 then
							local dot = ox * ux + oy * uy
							if dot < 0.76 then
								local bx, by = H.norm2d(ux * 0.80 + tx * (sgn * 0.60), uy * 0.80 + ty * (sgn * 0.60))
								ox, oy = bx, by
							end
							local min_d = math.min(r_f, math.max(ud - 10, math.min(r_f * 0.80, 460)))
							local use_d = H.clamp(od, min_d, r_f)
							c_raw = Vector(ref_p.x + ox * use_d, ref_p.y + oy * use_d, pf.z)
						end
					elseif ref_p then
						local ox, oy, od = H.norm2d(c_raw.x - ref_p.x, c_raw.y - ref_p.y)
						if od > 1 and od < ud then
							c_raw = Vector(ref_p.x + ox * ud, ref_p.y + oy * ud, pf.z)
						end
					end
					local c_pt = H.clamp_traversable(pf, c_raw)
					local m_dist = math.huge
					for j = 1, idx - 1 do
						local p_prev = planned_pos[j]
						if p_prev then
							local d_p = H.dist2d(c_pt, p_prev)
							if d_p < m_dist then m_dist = d_p end
						end
					end
					local sc = m_dist + (sgn == first_s and 2 or 0)
					if sc > best_sc then
						best_sc = sc
						best_pt = c_pt
					end
				end
				if best_pt and H.dist2d(pf, best_pt) >= 55 then
					NPC.MoveTo(f, best_pt, false, false, false, false, "ivp_unit", false)
					if f_tgt then
						local tr_f = state.enemies[f_tgt]
						local can_atk = not (tr_f and (tr_f.invuln or tr_f.out_of_game or tr_f.nightmared))
							and not NPC.HasState(f_tgt, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
							and not NPC.HasState(f_tgt, Enum.ModifierState.MODIFIER_STATE_ATTACK_IMMUNE)
						if can_atk then
							if Entity.IsHero(f_tgt) then
								Player.AttackTarget(player, f, f_tgt, true, false, false, "ivp_unit", false)
							else
								local ft_p = Entity.GetAbsOrigin(f_tgt)
								if ft_p then
									Player.PrepareUnitOrders(player, Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_MOVE, nil, ft_p, nil, Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY, f, true, false, false, false, "ivp_unit", false)
								end
							end
						end
					end
					moved[f] = true
					planned_pos[idx] = best_pt
					state.forge_spread_at[f] = now
				else
					planned_pos[idx] = pf
				end
			else
				planned_pos[idx] = pf
			end
		end
	end
	return moved
end

function H.control_units(me, target, now)
	if not ui.unit_control:Get() or not target or not H.is_target_eligible(target, me) then return end
	if now - state.last_unit_order_at < 0.30 or H.queue_len() >= 2 then return end
	H.refresh_my_summons(me, now)
	local player = Players.GetLocal()
	if not player then return end
	local tr = state.enemies[target]
	local allow_forges = ui.unit_types:Get("Forged Spirits")
	local allow_illus = ui.unit_types:Get("Illusions")
	local ordered = false
	local moved_forges = {}
	if allow_forges and #state.my_summons.forges >= 2 and ui.unit_utility:Get() and ui.forge_spread:Get() then
		moved_forges = H.spread_forged_spirits(me, player, state.my_summons.forges, target, now)
		if next(moved_forges) ~= nil then
			ordered = true
		end
	end
	local function order_list(list, moved_map)
		for _, u in ipairs(list) do
			if not (moved_map and moved_map[u]) then
				if ui.unit_attack:Get() and not (tr and (tr.invuln or tr.out_of_game or tr.nightmared)) then
					Player.AttackTarget(player, u, target, false, false, false, "ivp_unit", false)
					ordered = true
				end
			end
		end
	end
	if allow_forges then order_list(state.my_summons.forges, moved_forges) end
	if allow_illus then order_list(state.my_summons.illus, nil) end
	if ordered then state.last_unit_order_at = now end
end

function H.tick_forged_utility(me, in_combo, now)
	if not ui.unit_control:Get() or not ui.unit_utility:Get() then return end
	if now - state.last_util_at < 0.25 or H.queue_len() >= 2 then return end
	H.refresh_my_summons(me, now)
	local forges = state.my_summons.forges
	if #forges == 0 then
		if next(state.forge_targets) ~= nil then state.forge_targets = {} end
		if next(state.forge_spread_at) ~= nil then state.forge_spread_at = {} end
		if next(state.forge_manual) ~= nil then state.forge_manual = {} end
		return
	end
	local player = Players.GetLocal()
	if not player then return end
	state.last_util_at = now
	local my_team = Entity.GetTeamNum(me)

	for u, _ in pairs(state.forge_spread_at) do
		if not H.is_my_forge(me, u) then
			state.forge_spread_at[u] = nil
		end
	end
	for u, _ in pairs(state.forge_manual) do
		if not H.is_my_forge(me, u) then
			state.forge_manual[u] = nil
		end
	end
	local free_forges = {}
	for _, f in ipairs(forges) do
		if not H.is_forge_manual_busy(f, now) then
			free_forges[#free_forges + 1] = f
		end
	end
	for u, rec in pairs(state.forge_targets) do
		local ok_t = H.is_my_forge(me, u)
			and rec and rec.target and Entity.IsNPC(rec.target) and Entity.IsAlive(rec.target)
			and not Entity.IsDormant(rec.target) and Entity.GetTeamNum(rec.target) ~= my_team
		if ok_t then
			local pu = Entity.GetAbsOrigin(u)
			local pt = Entity.GetAbsOrigin(rec.target)
			if not pu or not pt or H.dist2d(pu, pt) > 1350 then
				ok_t = false
			else
				rec.last_pos = H.copy_vec(pt)
			end
		end
		if not ok_t then
			if H.is_my_forge(me, u) and not H.is_forge_manual_busy(u, now) and rec and rec.last_pos and (now - (state.forge_spread_at[u] or 0)) <= 2.5 and H.queue_len() < 4 then
				local pu = Entity.GetAbsOrigin(u)
				local best_u, best_d = nil, 650
				for _, cr in ipairs(NPCs.InRadius(rec.last_pos, 650, my_team, Enum.TeamType.TEAM_ENEMY) or {}) do
					if cr and Entity.IsNPC(cr) and Entity.IsAlive(cr) and not Entity.IsDormant(cr)
						and not NPC.IsWaitingToSpawn(cr)
						and not NPC.HasState(cr, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
						and not NPC.HasState(cr, Enum.ModifierState.MODIFIER_STATE_ATTACK_IMMUNE)
					then
						local cp = Entity.GetAbsOrigin(cr)
						local dc = cp and H.dist2d(pu or rec.last_pos, cp) or 99999
						if dc < best_d then
							best_d = dc
							best_u = cr
						end
					end
				end
				if best_u then
					Player.AttackTarget(player, u, best_u, false, false, false, "ivp_unit", false)
					state.forge_targets[u] = { target = best_u, at = now, last_pos = H.copy_vec(Entity.GetAbsOrigin(best_u)) }
				else
					Player.PrepareUnitOrders(player, Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_MOVE, nil, rec.last_pos, nil, Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY, u, false, false, false, false, "ivp_unit", false)
					state.forge_targets[u] = nil
				end
			else
				state.forge_targets[u] = nil
			end
		end
	end

	if ui.forge_wake_nightmare:Get() then
		for _, ally in ipairs(Heroes.GetAll()) do
			if Entity.IsAlive(ally) and Entity.GetTeamNum(ally) == my_team and NPC.HasModifier(ally, "modifier_bane_nightmare") then
				local ap = Entity.GetAbsOrigin(ally)
				for _, f in ipairs(free_forges) do
					if H.dist2d(Entity.GetAbsOrigin(f), ap) <= 850 then
						Player.AttackTarget(player, f, ally, false, false, false, "ivp_unit", false)
						return
					end
				end
			end
		end
	end

	if in_combo then return end

	if ui.forge_spread:Get() and #free_forges >= 2 then
		local threat_hero = nil
		for _, f in ipairs(free_forges) do
			local pf = Entity.GetAbsOrigin(f)
			if pf then
				for _, h in ipairs(Heroes.GetAll()) do
					if h ~= me and Entity.GetTeamNum(h) ~= my_team and H.is_target_eligible(h, me) and not NPC.IsIllusion(h) then
						local hp = Entity.GetAbsOrigin(h)
						if hp and H.dist2d(pf, hp) <= 950 then
							threat_hero = h
							break
						end
					end
				end
			end
			if threat_hero then break end
		end
		if threat_hero then
			local target_map = {}
			for _, f in ipairs(free_forges) do
				local rec = state.forge_targets[f]
				if rec and rec.target and Entity.IsAlive(rec.target) then
					target_map[f] = rec.target
				elseif NPC.IsAttacking(f) then
					local pf = Entity.GetAbsOrigin(f)
					local max_r = H.forge_attack_range(me, f) + 120
					local best_u, best_d = nil, max_r
					if pf then
						for _, cr in ipairs(NPCs.InRadius(pf, max_r, my_team, Enum.TeamType.TEAM_ENEMY) or {}) do
							if cr and Entity.IsNPC(cr) and Entity.IsAlive(cr) and not Entity.IsDormant(cr)
								and not NPC.HasState(cr, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
								and not NPC.HasState(cr, Enum.ModifierState.MODIFIER_STATE_ATTACK_IMMUNE)
							then
								local cp = Entity.GetAbsOrigin(cr)
								local dc = cp and H.dist2d(pf, cp) or 99999
								if dc < best_d then
									best_d = dc
									best_u = cr
								end
							end
						end
					end
					if best_u then
						target_map[f] = best_u
					end
				end
			end
			local moved = H.spread_forged_spirits(me, player, free_forges, nil, now, target_map)
			for _, f in ipairs(free_forges) do
				local rec = state.forge_targets[f]
				local ft = rec and rec.target or nil
				if not moved[f] and ft and Entity.IsAlive(ft) and not NPC.IsAttacking(f) and not NPC.IsRunning(f) and H.queue_len() < 4 then
					local tr_f = state.enemies[ft]
					local can_atk = not (tr_f and (tr_f.invuln or tr_f.out_of_game or tr_f.nightmared))
						and not NPC.HasState(ft, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
						and not NPC.HasState(ft, Enum.ModifierState.MODIFIER_STATE_ATTACK_IMMUNE)
					if can_atk then
						if Entity.IsHero(ft) then
							Player.AttackTarget(player, f, ft, false, false, false, "ivp_unit", false)
						else
							local ftp = Entity.GetAbsOrigin(ft)
							if ftp then
								Player.PrepareUnitOrders(player, Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_MOVE, nil, ftp, nil, Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY, f, false, false, false, false, "ivp_unit", false)
							end
						end
					end
				end
			end
		end
	end
end

function H.combo_preinvoke_next(me, actions, start_idx)
	local inv_ab = NPC.GetAbility(me, "invoker_invoke")
	if not inv_ab or Ability.GetCooldown(inv_ab) > 0.05 then return false end
	local w_id = actions[start_idx]
	local lv = state.orb_lv or H.orb_levels(me)
	if K.SPELLS[w_id] then
		local def_w = K.SPELLS[w_id]
		if not H.is_invoked(me, def_w.ability) and H.recipe_learned(def_w.recipe, lv) then
			return H.queue_invoke(me, w_id, false)
		end
	end
	local d_name = H.slot_names(me)
	for j = start_idx + 1, #actions do
		local nid = actions[j]
		if K.SPELLS[nid] then
			local def_n = K.SPELLS[nid]
			if not H.is_invoked(me, def_n.ability) and H.recipe_learned(def_n.recipe, lv) then
				if not K.SPELLS[w_id] or d_name == K.SPELLS[w_id].ability then
					return H.queue_invoke(me, nid, false)
				end
			end
			break
		end
	end
	return false
end

function H.reset_combo_run()
	state.wave = nil
	state.combo_last_target = nil
	state.pending_cast = nil
	state.pending_linken = nil
	state.locked_cursor = nil
	state.tornado_flight = nil
	state.tornado_missed = nil
	state.lift_plan = nil
	state.slot2_swap_cd = 0
	state.active_emp = nil
	state.active_meteor = nil
	state.active_blast = nil
	state.active_hammer = nil
	state.active_scepter_wall = nil
	state.ss_turn_wait = nil
	state.wall_turn = nil
	state.scep_wall_q_wait = nil
	state.wall_skip_until = 0
	state.no_tornado_until = 0
	state.quick_wall = nil
	state.last_move_pos = nil
	state.last_combo_cast_at = 0
	state.atos_flight = nil
	state.recent_cold_snap = nil
	state.combo_did_cast = false
	state.combo_ghost_fired = false
	state.last_hold_at = 0
end

function H.try_blink_engage(me, target, tr, action_id, cast_range, dist_to_aim, need_range_check, is_cursor, now)
	if is_cursor or not target or not tr or tr.dormant or action_id == "blink" then return false end
	local b_ok, b_ent = H.is_blink_ready(me)
	if not b_ok or not b_ent then return false end
	local bm = ui.blink_mode:Get()
	local off = H.clamp(ui.blink_safe_dist:Get(), 0, 350)
	local me_hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me))
	if H.count_free_threats_near(me, target, 850) >= 3 and me_hp_pct < 0.60 then
		return false
	end
	local tp = H.target_pos(target, tr)
	local mp = Entity.GetAbsOrigin(me)
	local dist = tp and H.dist2d(mp, tp) or dist_to_aim
	if NPC.HasModifier(target, "modifier_faceless_void_chronosphere_freeze") and dist <= 860 then
		return false
	end
	local fresh_init = (not state.combo_did_cast)
	local kite_on = ui.hitrun:Get() and ui.kiting:Get()

	local function out_of_opener_range(ids, req_safe_target)
		if req_safe_target and (tr.invuln or tr.out_of_game or tr.immune or tr.lotus) then
			return false
		end
		for _, oid in ipairs(ids) do
			if H.is_hud_item_enabled(oid, "off") then
				local ok_o, ent_o, def_o = H.can_cast_action(me, oid, false)
				if ok_o and ent_o and def_o then
					local r_o = H.spell_cast_range(me, ent_o, def_o, oid)
					if r_o > 0 and dist > r_o + 20 then
						return true
					end
				end
			end
		end
		return false
	end

	local want_blink = false
	if bm == 1 then
		if fresh_init and dist >= math.max(off + 120, 260) and dist <= 1650 then
			if (need_range_check and cast_range > 0 and cast_range < 50000 and dist_to_aim > cast_range + 30)
				or out_of_opener_range({ "hex", "abyssal", "bloodthorn", "orchid", "eul", "wind_waker", "meteor_hammer", "starforge", "shiva" }, false)
				or (action_id ~= "sun_strike" and action_id ~= "cataclysm")
			then
				want_blink = true
			end
		end
	elseif bm == 2 then
		local need_wall_blink = (action_id == "ice_wall" and not H.has_quas_scepter(me) and not kite_on and dist > math.max(off + 140, 560))
		if ((need_range_check and cast_range > 0 and cast_range < 50000 and dist_to_aim > cast_range + 35) or need_wall_blink) and dist >= math.max(off + 110, 260) and dist <= 1180 + math.max(cast_range, 200) then
			if action_id == "ice_wall" or action_id == "shiva" or action_id == "veil" or action_id == "crellas_crozier" then
				local target_hp_pct = Entity.GetHealth(target) / math.max(1, Entity.GetMaxHealth(target))
				want_blink = (H.count_free_threats_near(me, target, 850) <= 1) or target_hp_pct < 0.45
			else
				want_blink = true
			end
		elseif fresh_init and dist >= math.max(off + 120, 280) and dist <= 1550 then
			local opener_oor = out_of_opener_range({ "hex", "abyssal", "bloodthorn", "orchid" }, true)
			local slot_oor = (state.wave and not state.wave.dynamic and action_id ~= "sun_strike" and action_id ~= "cataclysm" and need_range_check and cast_range > 0 and cast_range < 50000 and dist_to_aim > cast_range + 35)
			local torn_oor = (action_id == "tornado" and need_range_check and cast_range > 0 and dist_to_aim > cast_range + 35)
			if opener_oor or slot_oor or torn_oor then
				want_blink = true
			end
		end
	end

	if want_blink then
		local b_pos = H.aim_for_action(me, "blink", target, nil, now)
		if b_pos and H.cast_order(me, "blink", nil, b_pos, nil) then
			state.last_order_at = now
			state.last_blink_at = now
			state.pending_cast = {
				id = "blink",
				started_at = now,
				ent = b_ent,
				cd = Ability.GetCooldown(b_ent),
				until_at = now + 0.30,
				smart_injected = true,
			}
			state.status_key = "ivp_st_cast"
			state.status_detail = H.action_display_name("blink")
			return true
		end
	end
	return false
end

function H.tick_combo(me, target, is_cursor, now)
	if H.is_hero_channelling(me) then
		if state.pending_cast and (state.pending_cast.id == "meteor_hammer" or state.pending_cast.id == "starforge") then
			state.pending_cast.saw_channel = true
			if not state.pending_cast.channel_start then
				state.pending_cast.channel_start = now
			end
		end
		state.status_key = "ivp_st_channel"
		state.status_detail = ""
		return true
	end
	if not is_cursor then
		if target then
			if state.combo_last_target ~= nil and state.combo_last_target ~= target then
				local prev_t = state.combo_last_target
				local prev_dead = (not Entity.IsNPC(prev_t)) or (not Entity.IsAlive(prev_t))
				state.wave = nil
				state.pending_linken = nil
				state.wall_turn = nil
				state.scep_wall_q_wait = nil
				state.ss_turn_wait = nil
				state.tornado_missed = nil
				state.no_tornado_until = 0
				state.wall_skip_until = 0
				state.combo_did_cast = false
				state.combo_ghost_fired = false
				state.last_attack_at = 0
				state.last_move_at = 0
				state.last_move_pos = nil
				if state.pending_cast and state.pending_cast.target == prev_t and state.pending_cast.id ~= "meteor_hammer" and state.pending_cast.id ~= "starforge" then
					local pc_ent = state.pending_cast.ent
					if not (pc_ent and Ability.IsInAbilityPhase(pc_ent)) then
						state.pending_cast = nil
					end
				end
				if prev_dead and state.invoke_q and not state.invoke_q.is_auto_ss and not state.invoke_q.invoked_sent then
					state.invoke_q = nil
				end
			end
			state.combo_last_target = target
		elseif state.combo_last_target ~= nil then
			local prev_t = state.combo_last_target
			if (not Entity.IsNPC(prev_t)) or (not Entity.IsAlive(prev_t)) then
				state.wave = nil
				state.pending_linken = nil
				state.wall_turn = nil
				state.scep_wall_q_wait = nil
				state.ss_turn_wait = nil
				state.tornado_missed = nil
				state.no_tornado_until = 0
				state.wall_skip_until = 0
				state.combo_did_cast = false
				state.combo_ghost_fired = false
				state.combo_last_target = nil
				if state.pending_cast and state.pending_cast.target == prev_t and state.pending_cast.id ~= "meteor_hammer" and state.pending_cast.id ~= "starforge" then
					local pc_ent = state.pending_cast.ent
					if not (pc_ent and Ability.IsInAbilityPhase(pc_ent)) then
						state.pending_cast = nil
					end
				end
			end
		end
	end
	if state.invoke_q then
		state.status_key = "ivp_st_invoke"
		state.status_detail = H.action_display_name(state.invoke_q.spell_id)
		if not is_cursor and target and not state.wall_turn and H.queue_len() < 2 and now >= (state.manual_pause_until or 0) and not H.is_hero_channelling(me) then
			H.try_attack_or_move(me, target, now)
		end
		return true
	end
	if NPC.IsStunned(me) or NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_HEXED) or NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_NIGHTMARED) then
		return true
	end
	if H.is_ext_cast_yielding(now) or now < (state.manual_cast_yield_until or 0) then return true end
	local mp = Entity.GetAbsOrigin(me)

	if state.pending_cast then
		local pc = state.pending_cast
		if pc.started_at and now < pc.started_at - 0.1 then
			state.pending_cast = nil
			return true
		end
		local ent = pc.ent
		local done = false
		local is_chan_item = (pc.id == "meteor_hammer" or pc.id == "starforge")
		local item_cd_started = is_chan_item and ent ~= nil and Ability.GetCooldown(ent) > pc.cd + 0.01
		local fired = (is_chan_item and (pc.saw_channel or item_cd_started))
			or (not is_chan_item and ent ~= nil and Ability.GetCooldown(ent) > pc.cd + 0.01)
		if is_chan_item then
			if pc.saw_channel then
				if now >= pc.until_at then
					done = true
				end
			elseif ent and (Ability.IsChannelling(ent) or Ability.IsInAbilityPhase(ent)) then
				return true
			elseif now >= pc.until_at then
				done = true
			end
		elseif fired then
			done = true
		elseif ent and Ability.IsInAbilityPhase(ent) then
			return true
		elseif now >= pc.until_at then
			done = true
		end
		if not done then return true end
		if fired then
			local pc_target = pc.target or target
			if is_chan_item then
				if pc.saw_channel and (now - (pc.channel_start or now)) >= 1.75 then
					state.active_hammer = {
						target = pc_target,
						pos = pc.pos and H.copy_vec(pc.pos) or mp,
						impact_at = now + 0.50,
						stun_end = now + 1.25,
					}
				end
			elseif pc.id == "tornado" and pc_target then
				local tp = pc.pos or H.target_pos(pc_target, state.enemies[pc_target]) or mp
				H.record_tornado_flight(me, pc_target, tp, now, false)
			elseif pc.id == "emp" and pc.pos then
				local emp_drag = H.emp_drag_speed(me)
				state.active_emp = {
					pos = H.copy_vec(pc.pos),
					cast_at = now,
					explode_at = now + 2.95,
					shard = emp_drag > 0,
					drag_speed = emp_drag,
				}
			elseif pc.id == "chaos_meteor" then
				local mx, my = 0, 0
				if pc.pos then
					mx, my = H.norm2d(pc.pos.x - mp.x, pc.pos.y - mp.y)
				end
				state.active_meteor = {
					pos = pc.pos and H.copy_vec(pc.pos) or mp,
					dir_x = mx,
					dir_y = my,
					cast_at = now,
					land_at = now + 1.30,
					end_at = now + 3.8,
				}
			elseif pc.id == "deafening_blast" and pc_target then
				local tp_b = H.target_pos(pc_target, state.enemies[pc_target]) or pc.pos or mp
				local bx, by, bd = H.norm2d(tp_b.x - mp.x, tp_b.y - mp.y)
				if bd <= 0.1 and pc.pos then
					bx, by, bd = H.norm2d(pc.pos.x - mp.x, pc.pos.y - mp.y)
				end
				if bd > 0.1 then
					local t_hit = H.blast_travel_time(bd)
					local kb_dur = H.blast_knockback_dur(me)
					state.active_blast = {
						target = pc_target,
						dir_x = bx,
						dir_y = by,
						hit_at = now + t_hit,
						end_at = now + t_hit + kb_dur,
						kb_dur = kb_dur,
					}
				end
			elseif pc.id == "sun_strike" or pc.id == "cataclysm" then
				state.active_ss = {
					target = pc_target,
					pos = pc.pos and H.copy_vec(pc.pos) or mp,
					cast_at = now,
					land_at = now + 1.70,
					end_at = now + 1.85,
					expire_at = now + 1.85,
				}
			elseif pc.id == "ice_wall" and H.has_quas_scepter(me) then
				state.active_scepter_wall = {
					target = pc_target,
					pos = pc.wall_start and H.copy_vec(pc.wall_start) or (pc.pos and H.copy_vec(pc.pos) or mp),
					dir_x = pc.wall_dx or 0,
					dir_y = pc.wall_dy or 0,
					cast_at = now,
					erupt_at = now + 1.30,
					end_at = now + 4.40,
				}
			elseif pc.id == "refresher" and state.wave and state.wave.slot > 0 then
				local sl = state.slots[state.wave.slot]
				local acts = sl and sl.actions or {}
				if state.wave.idx >= #acts then
					state.wave.idx = 1
				else
					state.wave.idx = state.wave.idx + 1
				end
				state.wave.retry_idx = nil
				state.pending_cast = nil
				state.last_cast_at = now
				return true
			end
		end
		local was_smart = pc.smart_injected == true
		local finished_id = pc.id
		state.pending_cast = nil
		if not fired and finished_id == "tornado" then
			if state.tornado_flight and state.tornado_flight.target == pc.target then
				state.tornado_flight = nil
			end
			state.auto_tornado_corridor = nil
		end
		if fired then
			state.last_cast_at = now
			state.last_combo_cast_at = now
			state.combo_did_cast = true
			state.last_attack_at = 0
			state.last_move_at = 0
			state.last_move_pos = nil
			if finished_id == "cold_snap" then
				state.last_unit_order_at = 0
			end
		end
		if not was_smart and state.wave and not state.wave.dynamic then
			if fired then
				state.wave.prev_action = finished_id
				state.wave.idx = state.wave.idx + 1
				state.wave.retry_idx = nil
			elseif (pc.retries or 0) >= 1 and not NPC.IsStunned(me) and not NPC.IsSilenced(me) then
				state.wave.idx = state.wave.idx + 1
				state.wave.retry_idx = nil
			else
				state.wave.retry_idx = state.wave.idx
			end
		end
		if fired and (finished_id == "meteor_hammer" or finished_id == "starforge") then
			return true
		end
	end

	if state.pending_linken then
		local pl = state.pending_linken
		local tr = target and state.enemies[target] or nil
		if (tr and not tr.linken) or (pl.ent and Ability.GetCooldown(pl.ent) > pl.cd + 0.01) or now >= pl.until_at then
			state.pending_linken = nil
		else
			return true
		end
	end

	if not is_cursor and not target then
		state.status_key = "ivp_st_no_target"
		state.status_detail = ""
		H.move_step(me, nil, now)
		return false
	end

	if not is_cursor then
		local self_used = H.try_self_items(me, now) or H.try_neutral_saves(me, true, now)
		if self_used and H.queue_len() >= 3 then
			return true
		end
		H.control_units(me, target, now)
	end

	local slot_id = state.active_slot
	if not state.wave or state.wave.slot ~= slot_id then
		local sl = slot_id > 0 and state.slots[slot_id] or nil
		state.wave = {
			slot = slot_id,
			idx = 1,
			started_at = now,
			prev_action = nil,
			dynamic = (slot_id == 0) or (not sl) or (#(sl.actions or {}) == 0),
			timed = (not sl) or (sl.timed ~= false),
		}
	end

	local action_id = nil
	local smart_injected = false
	if not state.wave.dynamic then
		local sl = state.slots[state.wave.slot]
		if sl and not is_cursor then
			local smart_id = H.pick_smart_slot_item(me, target, sl, state.wave.idx, now)
			if smart_id then
				action_id = smart_id
				smart_injected = true
			end
		end
		if not action_id then
			local acts = sl and sl.actions or {}
			local lv = state.orb_lv or H.orb_levels(me)
			local function can_skip_long_inv(cand, inv_ab)
				if not ui.continue_dynamic:Get() then return false end
				if not inv_ab or Ability.GetCooldown(inv_ab) <= 1.80 then return false end
				local tr_s = (not is_cursor and target) and state.enemies[target] or nil
				local air_wait = (tr_s ~= nil and (tr_s.invuln or tr_s.out_of_game or (tr_s.cyclone_end or 0) > now or (tr_s.landing_end or 0) > now))
					or (state.tornado_flight ~= nil and state.tornado_flight.target == target and state.tornado_flight.expire_at > now)
					or (target ~= nil and H.is_tornado_incoming(target, tr_s, now))
				if air_wait then return false end
				if cand == "deafening_blast" then
					if (state.active_meteor and now < (state.active_meteor.land_at or 0) + 0.35)
						or (state.active_ss and now < (state.active_ss.land_at or 0) + 0.15)
					then
						return false
					end
				elseif cand == "chaos_meteor" and Ability.GetCooldown(inv_ab) <= 2.50 then
					if (state.active_ss and now < (state.active_ss.land_at or 0) + 0.25)
						or (state.active_emp and now < (state.active_emp.explode_at or 0) - 0.50)
					then
						return false
					end
				end
				for j = state.wave.idx + 1, #acts do
					local nxt, ndef = H.resolve_slot_spell(me, acts[j])
					if nxt and ndef then
						if K.SPELLS[nxt] then
							local nab = NPC.GetAbility(me, ndef.ability)
							if H.is_invoked(me, ndef.ability) and nab and Ability.GetCooldown(nab) <= 0.05 and NPC.GetMana(me) >= Ability.GetManaCost(nab) then
								return true
							end
						else
							local nok = H.can_cast_action(me, nxt, true, true)
							if nok then return true end
						end
					end
				end
				local dyn_cand = H.build_dynamic_action_core(me, target, is_cursor, now, nil)
				if dyn_cand then
					local ddef = K.SPELLS[dyn_cand]
					if not ddef or H.is_invoked(me, ddef.ability) then
						return true
					end
				end
				return false
			end
			while state.wave.idx <= #acts do
				local raw_cand = acts[state.wave.idx]
				local cand, def = H.resolve_slot_spell(me, raw_cand)
				if not cand or not def then
					state.wave.idx = state.wave.idx + 1
				elseif is_cursor and (def.target == "self" or (def.target == "enemy" and cand ~= "cold_snap")) then
					state.wave.idx = state.wave.idx + 1
				elseif is_cursor and cand == "cold_snap" and not H.pick_cursor_cold_snap_target(me, state.locked_cursor, now, true) then
					state.wave.idx = state.wave.idx + 1
				elseif cand == "cataclysm" and not H.has_scepter(me) then
					state.wave.idx = state.wave.idx + 1
				elseif K.SPELLS[cand] then
					local ab = NPC.GetAbility(me, def.ability)
					local inv = H.is_invoked(me, def.ability)
					local inv_ab = NPC.GetAbility(me, "invoker_invoke")
					local ok_inv = inv or (inv_ab and Ability.GetCooldown(inv_ab) <= 0.05)
					if not H.recipe_learned(def.recipe, lv) or not ab or Ability.GetCooldown(ab) > 0.05 or NPC.GetMana(me) < Ability.GetManaCost(ab) then
						state.wave.idx = state.wave.idx + 1
					elseif def.target == "enemy" and target and state.enemies[target] and state.enemies[target].dormant then
						state.wave.idx = state.wave.idx + 1
					elseif state.wave.timed and not is_cursor and target and (cand == "sun_strike" or cand == "cataclysm" or cand == "chaos_meteor" or cand == "emp") and H.should_skip_delayed_after_tornado_fail(target, state.enemies[target], now, state.wave) then
						state.wave.idx = state.wave.idx + 1
					elseif state.wave.timed and not is_cursor and target and cand == "deafening_blast" and not (state.active_meteor and now < state.active_meteor.end_at) and H.should_skip_delayed_after_tornado_fail(target, state.enemies[target], now, state.wave) then
						local tp_b = H.target_pos(target, state.enemies[target])
						if tp_b and H.dist2d(mp, tp_b) > 460 then
							state.wave.idx = state.wave.idx + 1
						elseif not ok_inv then
							if can_skip_long_inv(cand, inv_ab) then
								state.wave.idx = state.wave.idx + 1
							else
								state.status_key = "ivp_st_invoke"
								state.status_detail = H.action_display_name(cand)
								H.try_attack_or_move(me, target, now)
								return true
							end
						else
							action_id = cand
							break
						end
					elseif cand == "tornado" and not is_cursor and target and ui.smart_tornado:Get() and state.enemies[target] then
						local tp_t = H.target_pos(target, state.enemies[target])
						local d_t = tp_t and H.dist2d(mp, tp_t) or 9999
						if not H.should_cast_slot_tornado(me, target, d_t, state.enemies[target], now, state.wave.prev_action, state.wave.started_at) then
							state.wave.tornado_skipped_at = now
							state.wave.idx = state.wave.idx + 1
						elseif not ok_inv then
							if can_skip_long_inv(cand, inv_ab) then
								state.wave.idx = state.wave.idx + 1
							else
								state.status_key = "ivp_st_invoke"
								state.status_detail = H.action_display_name(cand)
								H.try_attack_or_move(me, target, now)
								return true
							end
						else
							action_id = cand
							break
						end
					elseif not ok_inv then
						if can_skip_long_inv(cand, inv_ab) then
							state.wave.idx = state.wave.idx + 1
						else
							state.status_key = "ivp_st_invoke"
							state.status_detail = H.action_display_name(cand)
							H.try_attack_or_move(me, target, now)
							return true
						end
					else
						action_id = cand
						break
					end
				else
					local ok, ent, resolved_def = H.can_cast_action(me, cand, true, true)
					if not ok or not ent then
						state.wave.idx = state.wave.idx + 1
					else
						local tr = target and state.enemies[target] or nil
						local rdef = resolved_def or def
						if tr and rdef.target == "enemy" and (tr.dormant or H.shield_blocks_action(me, cand, ent, rdef, target, tr, now)) then
							state.wave.idx = state.wave.idx + 1
						else
							action_id = cand
							break
						end
					end
				end
			end
		end
		if not action_id then
			if ui.continue_dynamic:Get() then
				state.wave.dynamic = true
			else
				state.status_key = "ivp_st_done"
				state.status_detail = ""
				if H.try_combo_end_ghost(me, "done", now) or state.combo_ghost_fired then
					return true
				end
				H.try_attack_or_move(me, target, now)
				return true
			end
		end
	end

	if state.wave.dynamic then
		local dyn_swap
		action_id, dyn_swap = H.build_dynamic_action(me, target, is_cursor, now)
		if dyn_swap and H.queue_invoke(me, dyn_swap, true) then
			state.slot2_swap_cd = now + 2.50
			state.status_key = "ivp_st_invoke"
			state.status_detail = H.action_display_name(dyn_swap)
			H.try_attack_or_move(me, target, now)
			return true
		end
		if not action_id then
			local tr_d = target and state.enemies[target] or nil
			local tp_d = (not is_cursor and target and tr_d) and H.target_pos(target, tr_d) or nil
			local sw_dist = tp_d and H.dist2d(mp, tp_d) or 9999
			local sw_wait = (not is_cursor) and (H.scepter_wall_state(me, target, tr_d, now) ~= nil)
				and (H.can_dyn_spell(me, "sun_strike", target, tr_d, false, sw_dist) or H.can_dyn_spell(me, "cataclysm", target, tr_d, false, sw_dist))
			local waiting_air = (tr_d and (tr_d.invuln or tr_d.out_of_game or (tr_d.cyclone_end or 0) > now or (tr_d.landing_end or 0) > now))
				or (state.tornado_flight and state.tornado_flight.target == target and state.tornado_flight.expire_at > now)
				or H.is_tornado_incoming(target, tr_d, now)
				or sw_wait
			if waiting_air then
				state.status_key = "ivp_st_wait_lift"
				state.status_detail = ""
				H.try_attack_or_move(me, target, now)
				return true
			end
			state.status_key = "ivp_st_done"
			state.status_detail = ""
			if H.try_combo_end_ghost(me, "done", now) or state.combo_ghost_fired then
				return true
			end
			H.try_attack_or_move(me, target, now)
			return true
		end
	end

	if action_id ~= "ice_wall" then
		state.wall_turn = nil
		state.scep_wall_q_wait = nil
	end
	if action_id ~= "sun_strike" then
		state.ss_turn_wait = nil
	end
	local eff_target = target
	if is_cursor and action_id == "cold_snap" then
		eff_target = H.pick_cursor_cold_snap_target(me, state.locked_cursor, now, not state.wave.dynamic)
		if not eff_target then
			if not smart_injected and not state.wave.dynamic then
				state.wave.idx = state.wave.idx + 1
			end
			return true
		end
	end
	local tr = eff_target and state.enemies[eff_target] or nil
	local aim_pos, aim_vec = H.aim_for_action(me, action_id, eff_target, state.locked_cursor, now)
	local dist_to_aim = aim_pos and H.dist2d(mp, aim_pos) or 0

	local wait_target = eff_target
	if is_cursor and action_id == "cataclysm" and state.wave.timed then
		wait_target = H.pick_cursor_cata_sync_target(me, state.locked_cursor, now)
	end
	local tr_w = wait_target and state.enemies[wait_target] or nil
	local allow_wait_gate = state.wave.timed or smart_injected
		or (tr_w and (tr_w.invuln or tr_w.out_of_game or (tr_w.cyclone_end or 0) > now or (tr_w.landing_end or 0) > now))
		or (state.tornado_flight and state.tornado_flight.target == wait_target and state.tornado_flight.expire_at > now)
		or H.is_tornado_incoming(wait_target, tr_w, now)
		or ((action_id == "deafening_blast") and state.active_hammer and (state.active_hammer.stun_end or 0) > now)
	if wait_target and allow_wait_gate then
		local wait_sec = H.cyclone_wait_seconds(me, wait_target, action_id, dist_to_aim, now)
		if action_id == "deafening_blast" and state.wave.timed then
			wait_sec = math.max(wait_sec, H.meteor_blast_wait(me, wait_target, dist_to_aim, tr_w, now))
		end
		if wait_sec > 0.025 then
			if not state.wave.dynamic then
				local sl = state.slots[state.wave.slot]
				if sl and sl.actions then
					H.combo_preinvoke_next(me, sl.actions, state.wave.idx)
				end
			elseif K.SPELLS[action_id] then
				local def = K.SPELLS[action_id]
				if not H.is_invoked(me, def.ability) then
					H.queue_invoke(me, action_id, false)
				end
			end
			if ((state.tornado_flight and state.tornado_flight.target == wait_target) or H.is_tornado_incoming(wait_target, tr_w, now)) and not (tr_w and tr_w.cyclone_end > now) then
				state.status_key = "ivp_st_wait_torn"
			else
				state.status_key = "ivp_st_wait_lift"
			end
			state.status_detail = string.format("%.1f%s", wait_sec, L("ivp_sec_unit"))
			if is_cursor then return true end
			if action_id == "ice_wall" and not H.has_quas_scepter(me) and aim_pos then
				H.align_ice_wall(me, target, aim_pos, tr, now, true, 680, not state.wave.dynamic)
			elseif ui.move_style:Get() == 1 then
				H.move_step(me, target, now)
			elseif tr and (tr.invuln or tr.out_of_game or (tr.cyclone_end or 0) > now) then
				local ms_w = ui.move_style:Get()
				local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
				local kite_on = ui.hitrun:Get() and ui.kiting:Get()
				local keep_on = ui.hitrun:Get() and ui.keep_distance:Get() > 0
				local eff_keep = math.min(atk_r - 25, atk_r * (ui.keep_distance:Get() / 100))
				local tp_w = H.target_pos(target, tr) or aim_pos
				local d_tp = tp_w and H.dist2d(mp, tp_w) or dist_to_aim
				if kite_on and wait_sec > 0.45 and tp_w and d_tp < eff_keep - 20 then
					H.move_step(me, target, now)
				elseif ms_w == 2 then
					H.hold_no_stray_attack(me, now)
				else
					local want_wall_close = false
					if not H.has_quas_scepter(me) and tp_w and d_tp > 460 and d_tp <= 680 and not (tr and tr.ice_walled) then
						local iw_ab = NPC.GetAbility(me, K.SPELLS.ice_wall.ability)
						if iw_ab and H.recipe_learned(K.SPELLS.ice_wall.recipe, state.orb_lv or H.orb_levels(me)) and Ability.GetCooldown(iw_ab) <= 1.8 then
							if not state.wave.dynamic then
								local sl_w = state.slots[state.wave.slot]
								local acts_w = sl_w and sl_w.actions or {}
								for j = state.wave.idx, math.min(#acts_w, state.wave.idx + 2) do
									if acts_w[j] == "ice_wall" then
										want_wall_close = true
										break
									end
								end
							elseif action_id == "ice_wall" and H.dyn_spell_can_use(me, "ice_wall") then
								want_wall_close = true
							end
						end
					end
					local n_ent, n_def = H.get_action_entity(me, action_id, (not state.wave.dynamic) and (not smart_injected))
					local n_r = 99999
					if n_ent and n_def then
						if action_id == "meteor_hammer" or action_id == "starforge" then
							local _, edge_n = H.hammer_edge_reach(me, n_ent, n_def, action_id)
							n_r = edge_n
						else
							n_r = H.spell_cast_range(me, n_ent, n_def, action_id)
						end
					end
					local close_r
					if not ui.hitrun:Get() then
						close_r = math.huge
						if want_wall_close then
							close_r = math.min(close_r, 480)
						end
						if n_r > 0 and n_r < 50000 then
							close_r = math.min(close_r, n_r - 45)
						end
					else
						if want_wall_close then
							close_r = keep_on and math.max(420, math.min(520, eff_keep)) or 450
						elseif keep_on then
							close_r = math.min(atk_r - 25, math.max(eff_keep, atk_r - 45))
						else
							close_r = math.min(atk_r - 35, 560)
						end
						if n_r > 0 and n_r < 50000 then
							close_r = math.min(close_r, n_r - 45)
						end
					end
					if tp_w and close_r < 50000 and d_tp > close_r then
						if now - state.last_move_at >= 0.16 and H.queue_len() < 2 then
							local dst_w = tp_w
							if close_r > 60 then
								local nx_w, ny_w = H.norm2d(mp.x - tp_w.x, mp.y - tp_w.y)
								if math.abs(nx_w) >= 0.01 or math.abs(ny_w) >= 0.01 then
									dst_w = H.clamp_traversable(tp_w, Vector(tp_w.x + nx_w * close_r, tp_w.y + ny_w * close_r, tp_w.z))
								end
							end
							NPC.MoveTo(me, dst_w, false, false, false, false, "ivp_range", false)
							state.last_move_at = now
							state.last_move_pos = H.copy_vec(dst_w)
						end
					else
						H.hold_no_stray_attack(me, now)
					end
				end
			else
				H.try_attack_or_move(me, target, now)
			end
			return true
		end
	end

	local use_pair = (not state.wave.dynamic) and (not smart_injected)
	local ent, def, resolved_id = H.get_action_entity(me, action_id, use_pair)
	if not ent or not def then return false end
	if resolved_id and resolved_id ~= action_id then
		action_id = resolved_id
	end
	local cast_range = H.spell_cast_range(me, ent, def, action_id)
	if action_id == "ice_wall" and H.has_quas_scepter(me) and cast_range > 100 then
		cast_range = cast_range - 15
	end

	if eff_target and def.target == "enemy" and tr and (tr.dormant or H.shield_blocks_action(me, action_id, ent, def, eff_target, tr, now)) then
		if not smart_injected and not state.wave.dynamic then state.wave.idx = state.wave.idx + 1 end
		H.try_attack_or_move(me, target, now)
		return true
	end

	if not is_cursor and target and def.target == "enemy" and tr and tr.linken then
		local br_id = H.pick_linken_breaker(me, target)
		if br_id then
			if br_id == "cold_snap" then
				local cs_def = K.SPELLS.cold_snap
				if not H.is_invoked(me, cs_def.ability) then
					if H.queue_invoke(me, "cold_snap", false) then
						state.status_key = "ivp_st_linken"
						state.status_detail = H.action_display_name("cold_snap")
						return true
					end
					br_id = nil
				end
			end
			if br_id then
				local br_ent = H.get_action_entity(me, br_id)
				local cd_b = br_ent and Ability.GetCooldown(br_ent) or 0
				local br_pos = H.target_pos(target, tr)
				if H.cast_order(me, br_id, target, br_pos, nil) then
					state.pending_linken = { ent = br_ent, cd = cd_b, until_at = now + 0.35 }
					state.status_key = "ivp_st_linken"
					state.status_detail = H.action_display_name(br_id)
					return true
				end
			end
		elseif not H.is_linken_breaker_enabled(action_id) and H.is_protected_from_linken(action_id) then
			if not smart_injected and not state.wave.dynamic then
				state.wave.idx = state.wave.idx + 1
			end
			H.try_attack_or_move(me, target, now)
			return true
		end
	end

	local is_scep_wall = (action_id == "ice_wall") and H.has_quas_scepter(me)
	local is_slot_combo = not state.wave.dynamic
	local iw_air_or_slot = is_slot_combo
		or (not H.dyn_spell_can_use(me, "tornado") and not H.dyn_spell_can_use(me, "cold_snap") and not H.dyn_spell_can_use(me, "emp") and not H.dyn_spell_can_use(me, "chaos_meteor") and not H.dyn_spell_can_use(me, "deafening_blast"))
		or (tr ~= nil and ((tr.cyclone_end or 0) > now or (tr.landing_end or 0) > now or (state.tornado_flight and state.tornado_flight.target == target and state.tornado_flight.expire_at > now) or H.is_tornado_incoming(target, tr, now)))
	local iw_max_walk = (is_scep_wall and 600) or (is_slot_combo and 1400) or (iw_air_or_slot and 700 or 620)
	local need_range_check = (def.target == "enemy" or def.target == "point" or def.target == "wall" or action_id == "shiva" or action_id == "veil" or action_id == "crellas_crozier" or action_id == "jidi_pollen_bag")
	if action_id == "sun_strike" or action_id == "cataclysm" or action_id == "forge_spirit" or action_id == "ghost_walk" then
		need_range_check = false
	elseif action_id == "ice_wall" and not is_scep_wall and dist_to_aim <= iw_max_walk then
		need_range_check = false
	end
	if H.try_blink_engage(me, target, tr, action_id, cast_range, dist_to_aim, need_range_check, is_cursor, now) then
		return true
	end
	if action_id == "ice_wall" and not is_scep_wall and aim_pos and dist_to_aim > iw_max_walk then
		if not smart_injected and not state.wave.dynamic then
			state.wave.idx = state.wave.idx + 1
		else
			state.wall_skip_until = now + 0.50
		end
		if not is_cursor and target then
			H.try_attack_or_move(me, target, now)
		end
		return true
	end
	if need_range_check and aim_pos and cast_range > 0 and cast_range < 50000 and dist_to_aim > cast_range then
		if not is_cursor and target and ui.attack_in_combo:Get() and H.can_finish_with_attacks_now(me, target, tr, 2, now) then
			H.try_attack_or_move(me, target, now)
			return true
		end
		if ui.move_style:Get() == 2 then
			if not smart_injected and not state.wave.dynamic then
				state.wave.idx = state.wave.idx + 1
			else
				H.try_attack_or_move(me, target, now)
			end
			return true
		end
		if K.SPELLS[action_id] and not NPC.IsSilenced(me) and not H.is_invoked(me, def.ability) then
			H.queue_invoke(me, action_id, false)
		end
		if not (tr and tr.dormant and not ui.fog_chase:Get()) and not H.is_ext_move_yielding(now) then
			if now - state.last_move_at >= 0.24 and H.queue_len() < 3 then
				local atk_r_m = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
				local keep_m = (ui.hitrun:Get() and ui.keep_distance:Get() > 0) and math.min(atk_r_m - 25, atk_r_m * (ui.keep_distance:Get() / 100)) or math.min(atk_r_m - 35, 560)
				local stop_d = math.max(60, math.min(cast_range - 35, math.max(keep_m, cast_range - 55)))
				local move_dst = aim_pos
				if dist_to_aim > stop_d + 20 then
					local nx_r, ny_r = H.norm2d(mp.x - aim_pos.x, mp.y - aim_pos.y)
					if math.abs(nx_r) >= 0.01 or math.abs(ny_r) >= 0.01 then
						move_dst = H.clamp_traversable(aim_pos, Vector(aim_pos.x + nx_r * stop_d, aim_pos.y + ny_r * stop_d, aim_pos.z))
					end
				end
				if not state.last_move_pos or H.dist2d(move_dst, state.last_move_pos) > 40 or now - state.last_move_at >= 0.55 then
					NPC.MoveTo(me, move_dst, false, false, false, false, "ivp_range", false)
					state.last_move_at = now
					state.last_move_pos = H.copy_vec(move_dst)
				end
			end
		end
		state.status_key = "ivp_st_cast"
		state.status_detail = H.action_display_name(action_id)
		return true
	end

	if K.SPELLS[action_id] and NPC.IsSilenced(me) then
		H.try_attack_or_move(me, target, now)
		return true
	end

	if K.SPELLS[action_id] and not H.is_invoked(me, def.ability) then
		if not H.queue_invoke(me, action_id, false) then
			H.try_attack_or_move(me, target, now)
			return true
		end
		state.status_key = "ivp_st_invoke"
		state.status_detail = H.action_display_name(action_id)
		return true
	end

	if action_id == "ice_wall" and not is_scep_wall and aim_pos then
		if not is_cursor and target and ui.attack_in_combo:Get() and H.can_finish_with_attacks_now(me, target, tr, 2, now) then
			H.try_attack_or_move(me, target, now)
			return true
		end
		local wr = H.align_ice_wall(me, target, aim_pos, tr, now, false, iw_max_walk, is_slot_combo)
		if wr == "wait" then
			return true
		elseif wr == "skip" then
			if not smart_injected and not state.wave.dynamic then
				state.wave.idx = state.wave.idx + 1
			else
				state.wall_skip_until = now + 0.35
			end
			return true
		end
	end

	if action_id == "sun_strike" and target and tr and not tr.dormant and Entity.IsNPC(target)
		and not tr.invuln and (tr.cyclone_end or 0) <= now and (tr.disable_end or 0) <= now
		and (not state.active_blast or now >= state.active_blast.end_at)
		and NPC.IsTurning(target)
	then
		if not state.ss_turn_wait then
			state.ss_turn_wait = now
		end
		if now - state.ss_turn_wait < 0.16 then
			H.try_attack_or_move(me, target, now)
			return true
		end
	end
	state.ss_turn_wait = nil

	local sp_cast = H.combo_speed_profile(state.wave and state.wave.slot or state.active_slot)
	if sp_cast.cast_gap > 0 and action_id ~= "refresher" and action_id ~= "blink" and action_id ~= "cold_snap"
		and not (tr and ((tr.cyclone_end or 0) > now or (tr.landing_end or 0) > now))
		and (now - (state.last_combo_cast_at or 0)) < sp_cast.cast_gap
	then
		H.try_attack_or_move(me, target, now)
		return true
	end

	if is_scep_wall and H.queue_len() > 0 then
		if not state.scep_wall_q_wait then
			state.scep_wall_q_wait = now
		end
		if now - state.scep_wall_q_wait < 0.10 then
			return true
		end
	end
	state.scep_wall_q_wait = nil

	local cd_before = Ability.GetCooldown(ent)
	local order_tgt = eff_target
	if action_id == "alacrity" and ui.auto_alacrity:Get() and ui.alacrity_ally:Get() and ui.alacrity_in_combo:Get() then
		local ally_alac = H.pick_alacrity_ally(me, target, now, true)
		if ally_alac then
			order_tgt = ally_alac
		end
	end
	if action_id == "tornado" and not is_cursor and target and H.tornado_unsafe_for_ally_lock(me, target, aim_pos, now) then
		if not smart_injected and not state.wave.dynamic then
			state.wave.idx = state.wave.idx + 1
		else
			state.no_tornado_until = math.max(state.no_tornado_until or 0, now + 0.45)
		end
		H.try_attack_or_move(me, target, now)
		return true
	end
	local cast_ok, cast_sent_pos = H.cast_order(me, action_id, order_tgt, aim_pos, aim_vec, use_pair)
	if cast_ok then
		H.watch_cast_guard(action_id, ent, def, eff_target, aim_pos, false, now)
		local turn_t = 0
		if (def.target == "point" or def.target == "enemy") and aim_pos and action_id ~= "sun_strike" and action_id ~= "cataclysm" then
			local cfx, cfy = H.hero_forward_2d(me)
			local tx, ty, tl = H.norm2d(aim_pos.x - mp.x, aim_pos.y - mp.y)
			if cfx and tx and tl > 1 then
				local ang = math.acos(H.clamp(cfx * tx + cfy * ty, -1, 1))
				turn_t = H.clamp(ang / 10.5, 0, 0.30)
			end
		end
		state.last_order_at = now
		state.last_cast_at = now
		state.last_combo_cast_at = now
		if action_id == "blink" then
			state.last_blink_at = now
		end
		if action_id == "tornado" and eff_target then
			local tp_t = cast_sent_pos or aim_pos or H.target_pos(eff_target, state.enemies[eff_target]) or mp
			H.record_tornado_flight(me, eff_target, tp_t, now, false)
		end
		if action_id == "hex" or action_id == "chaos_meteor" or action_id == "sun_strike" or action_id == "cataclysm" then
			state.no_tornado_until = math.max(state.no_tornado_until or 0, now + 1.85)
		elseif action_id == "atos" or action_id == "gleipnir" or action_id == "abyssal" or action_id == "deafening_blast" or action_id == "ice_wall" or action_id == "emp" then
			state.no_tornado_until = math.max(state.no_tornado_until or 0, now + 0.90)
		elseif action_id == "cold_snap" then
			state.no_tornado_until = math.max(state.no_tornado_until or 0, now + 1.15)
			state.recent_cold_snap = { target = eff_target, until_at = now + 0.50 }
		end
		if (action_id == "atos" or action_id == "gleipnir") and target then
			state.atos_flight = {
				target = target,
				until_at = now + (dist_to_aim / 1900) + 0.22,
			}
		end
		if action_id == "deafening_blast" and target then
			local tp_b = H.target_pos(target, tr) or aim_pos or mp
			local bx, by, bd = H.norm2d(tp_b.x - mp.x, tp_b.y - mp.y)
			if bd <= 0.1 and aim_pos then
				bx, by, bd = H.norm2d(aim_pos.x - mp.x, aim_pos.y - mp.y)
			end
			if bd > 0.1 then
				local t_hit = H.blast_travel_time(bd)
				local kb_dur = H.blast_knockback_dur(me)
				state.active_blast = {
					target = target,
					dir_x = bx,
					dir_y = by,
					hit_at = now + t_hit,
					end_at = now + t_hit + kb_dur,
					kb_dur = kb_dur,
				}
			end
		end
		local w_dx, w_dy = 0, 0
		if action_id == "ice_wall" and aim_vec and aim_vec.start_pos and aim_vec.end_pos then
			w_dx, w_dy = H.norm2d(aim_vec.end_pos.x - aim_vec.start_pos.x, aim_vec.end_pos.y - aim_vec.start_pos.y)
		end
		local pc_floor = (action_id == "meteor_hammer" or action_id == "starforge") and K.CAST_TIMEOUT
			or (action_id == "cold_snap" and 0.14)
			or (is_scep_wall and math.max(0.42, sp_cast.cast_timeout) or sp_cast.cast_timeout)
		local pc_until = (action_id == "cold_snap")
			and (now + math.max(0.14, (Ability.GetCastPoint(ent) or 0.05) + turn_t + NetChannel.GetAvgLatency() * 2 + 0.08))
			or (now + math.max(pc_floor, (Ability.GetCastPoint(ent) or 0.05) + turn_t + NetChannel.GetAvgLatency() * 2 + (sp_cast.mode == 0 and 0.10 or 0.16)))
		state.pending_cast = {
			id = action_id,
			started_at = now,
			ent = ent,
			cd = cd_before,
			target = eff_target,
			pos = (cast_sent_pos or aim_pos) and H.copy_vec(cast_sent_pos or aim_pos) or nil,
			wall_start = (aim_vec and aim_vec.start_pos) and H.copy_vec(aim_vec.start_pos) or nil,
			wall_dx = w_dx,
			wall_dy = w_dy,
			smart_injected = smart_injected,
			retries = (state.wave and not state.wave.dynamic and not smart_injected and state.wave.retry_idx == state.wave.idx) and 1 or 0,
			until_at = pc_until,
		}
		state.status_key = "ivp_st_cast"
		state.status_detail = H.action_display_name(action_id)
		H.log("cast " .. tostring(action_id))
	elseif not is_cursor and target then
		H.try_attack_or_move(me, target, now)
	end
	return true
end

function H.tick_auto_orbs(me, in_combo, now)
	if not ui.auto_orbs:Get() or state.farm_run then return end
	if state.invoke_q or state.pending_cast or state.wall_turn or state.quick_wall or H.is_ss_priority_active(now) then return end
	if H.is_hero_channelling(me) then return end
	if H.is_ext_cast_yielding(now) or not H.humanizer_ready() then return end
	if now < state.manual_pause_until or now < (state.orb_manual_pause_until or 0) or H.queue_len() >= 2 then return end
	local om = ui.orb_mode:Get()
	if om == 0 and in_combo then return end
	if in_combo and (now - (state.last_combo_cast_at or 0)) < 0.80 then return end
	if om == 2 and not in_combo then return end

	local lv = state.orb_lv or H.orb_levels(me)
	local allowed_q = ui.orb_allowed:Get("Quas") and lv.Q > 0
	local allowed_w = ui.orb_allowed:Get("Wex") and lv.W > 0
	local allowed_e = ui.orb_allowed:Get("Exort") and lv.E > 0
	local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me)) * 100

	local burst_e = state.orb_burst and state.orb_burst.orb == "E" and now <= state.orb_burst.until_at
	local desired = nil
	if (burst_e or NPC.IsAttacking(me) or (now - state.last_atk_launch_at < 0.25)) and ui.exort_attack:Get() and allowed_e then
		desired = "E"
	elseif hp_pct < ui.quas_hp:Get() and allowed_q then
		desired = "Q"
	elseif NPC.IsRunning(me) and allowed_w then
		if not state.moving_since then state.moving_since = now end
		if now - state.moving_since >= ui.wex_walk:Get() then
			desired = "W"
		end
	else
		state.moving_since = nil
		if now >= state.last_cast_at + ui.default_orb_delay:Get() then
			local def_idx = ui.default_orb:Get()
			if def_idx == 0 and allowed_e then desired = "E"
			elseif def_idx == 1 and allowed_q then desired = "Q"
			elseif def_idx == 2 and allowed_w then desired = "W" end
		end
	end
	if not desired then return end
	if state.last_orb_kind == desired then
		if now - state.last_orb_press_at < 0.025 then return end
	else
		local is_e_burst = (desired == "E") and (burst_e or NPC.IsAttacking(me))
		if not is_e_burst and (now - state.last_orb_kind_at < 0.14) then
			return
		end
	end
	local cur = H.active_orbs(me)
	local same = 0
	for _, o in ipairs(cur) do
		if o == desired then same = same + 1 end
	end
	if same >= 3 then
		if state.orb_burst and state.orb_burst.orb == desired then
			state.orb_burst = nil
		end
		return
	end
	local orb_ab = NPC.GetAbility(me, K.ORBS[desired])
	if orb_ab and Ability.GetLevel(orb_ab) > 0 then
		Ability.CastNoTarget(orb_ab, false, false, false, "ivp_autoorb")
		if state.last_orb_kind ~= desired then
			state.last_orb_kind = desired
			state.last_orb_kind_at = now
		end
		state.last_orb_press_at = now
	end
end

function H.try_ghost_purge(me, now)
	if not ui.ghost_purge_save or not ui.ghost_purge_save:Get() then return false end
	if NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_MUTED) or H.queue_len() >= 3 then return false end
	local needs_purge = NPC.IsSilenced(me) or NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_ROOTED) or NPC.HasAnyModifier(me, K.DUST_MODS)
	if not needs_purge then return false end
	local mana = NPC.GetMana(me)
	for _, nm in ipairs({ "item_disperser", "item_manta", "item_lotus_orb" }) do
		local it = NPC.GetItem(me, nm, true)
		if it and Item.IsItemEnabled(it) and Ability.GetCooldown(it) <= 0.05 and Ability.IsCastable(it, mana) then
			if nm == "item_manta" then
				Ability.CastNoTarget(it, false, false, false, "ivp_gw")
			else
				Ability.CastTarget(it, me, false, false, false, "ivp_gw")
			end
			state.last_order_at = now
			return true
		end
	end
	return false
end

function H.cast_ghost_walk_escape(me, use_wex, now)
	H.try_ghost_purge(me, now)
	if NPC.IsSilenced(me) then return false end
	local ok = H.can_cast_action(me, "ghost_walk", true)
	if not ok then return false end
	local lv = state.orb_lv or H.orb_levels(me)
	return H.queue_invoke(me, "ghost_walk", false, function()
		H.cast_order(me, "ghost_walk", me, Entity.GetAbsOrigin(me), nil)
		state.ghost_cast_at = GameRules.GetGameTime()
		if use_wex and (lv.W or 0) > 0 then
			local w_ab = NPC.GetAbility(me, K.ORBS.W)
			if w_ab then
				for _ = 1, 3 do Ability.CastNoTarget(w_ab, false, false, false, "ivp_gw") end
			end
		end
	end)
end

function H.try_combo_end_ghost(me, reason, now)
	local mode = ui.combo_end_ghost:Get()
	if mode == 0 or state.combo_ghost_fired or not state.combo_did_cast then return false end
	if state.farm_run or state.invoke_q or H.is_ss_priority_active(now) then return false end
	if H.is_hero_channelling(me) or NPC.IsStunned(me) or NPC.HasState(me, Enum.ModifierState.MODIFIER_STATE_INVISIBLE) then return false end
	local allow = false
	if mode == 1 then
		allow = (reason == "done")
	elseif mode == 2 then
		if reason == "done" or reason == "release" then
			local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me)) * 100
			if hp_pct <= ui.combo_end_ghost_hp:Get() then
				local mp = Entity.GetAbsOrigin(me)
				for h in pairs(state.enemies) do
					if H.is_target_eligible(h, me) and H.dist2d(mp, Entity.GetAbsOrigin(h)) <= 1100 then
						allow = true
						break
					end
				end
			end
		end
	elseif mode == 3 then
		allow = (reason == "done" or reason == "release")
	end
	if not allow then return false end
	if H.cast_ghost_walk_escape(me, ui.combo_end_ghost_wex:Get(), now) then
		state.combo_ghost_fired = true
		return true
	end
	return false
end

function H.record_tornado_flight(me, target, aim_pos, now, from_auto)
	state.own_tornado_cast_at = now
	local mp = me and Entity.GetAbsOrigin(me) or nil
	if not mp then return end
	local tp = aim_pos or (target and H.target_pos(target, state.enemies[target])) or nil
	if not tp then return end
	local dx, dy, d = H.norm2d(tp.x - mp.x, tp.y - mp.y)
	local max_d = H.spell_cast_range(me, nil, K.SPELLS.tornado, "tornado") + 100
	local turn_t = H.clamp(NPC.GetTimeToFacePosition(me, tp) or 0, 0, 0.22)
	local start_t = now + 0.05 + turn_t
	if target then
		local flight_t = math.max(0, d - 180) / 1000
		state.tornado_flight = {
			target = target,
			hit_at = now + flight_t,
			hit_pos = H.copy_vec(tp),
			expire_at = now + flight_t + (from_auto and 0.35 or 0.28),
			from_auto = from_auto == true,
			cast_pos = d > 1 and H.copy_vec(mp) or nil,
			dir_x = d > 1 and dx or nil,
			dir_y = d > 1 and dy or nil,
			cast_at = d > 1 and start_t or nil,
			max_d = max_d,
		}
	end
	if d > 1 then
		state.auto_tornado_corridor = {
			target = target,
			cast_pos = H.copy_vec(mp),
			dir_x = dx,
			dir_y = dy,
			max_d = max_d,
			cast_at = start_t,
			until_at = start_t + (max_d / 1000) + 0.35,
		}
	end
end

function H.is_tornado_incoming(h, tr, now)
	if not h then return false end
	if state.tornado_flight and (state.tornado_flight.expire_at or 0) > now and state.tornado_flight.target == h then
		return true
	end
	local tc = state.auto_tornado_corridor
	if tc and now < (tc.until_at or 0) and tc.cast_pos then
		local hp = H.target_pos(h, tr)
		if hp then
			local rx = hp.x - tc.cast_pos.x
			local ry = hp.y - tc.cast_pos.y
			local proj = rx * tc.dir_x + ry * tc.dir_y
			local traveled = math.max(0, (now - (tc.cast_at or now)) * 1000)
			if proj >= traveled - 220 and proj <= (tc.max_d or 2000) + 220 then
				local perp = math.abs(rx * tc.dir_y - ry * tc.dir_x)
				if perp <= 245 then
					return true
				end
			end
		end
	end
	return false
end

function H.tornado_expected_land_time(me, h, tr, now)
	if not h or not tr then return nil, false end
	if (tr.cyclone_end or 0) > now then
		return tr.cyclone_end, true
	end
	local tc = state.auto_tornado_corridor
	if tc and now < (tc.until_at or 0) and tc.cast_pos and (tr.bkb_end or 0) <= now + 0.10 and not tr.invuln and not tr.out_of_game then
		local hp = H.target_pos(h, tr)
		if hp then
			local rx = hp.x - tc.cast_pos.x
			local ry = hp.y - tc.cast_pos.y
			local proj = rx * tc.dir_x + ry * tc.dir_y
			local perp = math.abs(rx * tc.dir_y - ry * tc.dir_x)
			local windup_rem = math.max(0, (tc.cast_at or now) - now)
			local traveled = math.max(0, (now - (tc.cast_at or now)) * 1000)
			if proj >= traveled - 160 and proj <= (tc.max_d or 2000) + 120 and perp <= 210 then
				local rem_d = math.max(0, proj - traveled - 140)
				if rem_d <= 1400 then
					local t_hit = now + windup_rem + rem_d / 1000
					local lift_d = H.tornado_lift_duration(me, h)
					return t_hit + lift_d, false
				end
			end
		end
	end
	return nil, false
end

function H.tornado_flight_eta(me, target, tr, now)
	if not target then return nil, 0, nil end
	if state.tornado_flight and state.tornado_flight.target == target and (state.tornado_flight.expire_at or 0) > now and not (tr and tr.immune) then
		return state.tornado_flight.hit_at, H.tornado_lift_duration(me, target), state.tornado_flight.hit_pos
	end
	local tc = state.auto_tornado_corridor
	if tc and now < (tc.until_at or 0) and tc.cast_pos and tr and (tr.cyclone_end or 0) <= now and (tr.bkb_end or 0) <= now + 0.10 and not tr.invuln and not tr.out_of_game then
		local hp = H.target_pos(target, tr)
		if hp then
			local rx = hp.x - tc.cast_pos.x
			local ry = hp.y - tc.cast_pos.y
			local proj = rx * tc.dir_x + ry * tc.dir_y
			local perp = math.abs(rx * tc.dir_y - ry * tc.dir_x)
			local windup_rem = math.max(0, (tc.cast_at or now) - now)
			local traveled = math.max(0, (now - (tc.cast_at or now)) * 1000)
			if proj >= traveled - 180 and proj <= (tc.max_d or 2000) + 140 and perp <= 230 then
				local rem_d = math.max(0, proj - traveled - 150)
				return now + windup_rem + rem_d / 1000, H.tornado_lift_duration(me, target), hp
			end
		end
	end
	return nil, 0, nil
end

function H.eval_cata_targets(me, now, c_lead, cata_mode, tornado_only)
	local entries = {}
	local use_flt = ui.cata_use_skill_filter:Get() == true
	for h, tr in pairs(state.enemies) do
		if H.is_target_eligible(h, me) and not NPC.IsIllusion(h) and not tr.dormant and not tr.unkillable and not H.ss_target_blocked(h) then
			local eff = H.ss_eff_hp(h, 1.75)
			local cata_dmg = H.ss_raw_damage(me, h) * 1.15
			local curse_t, curse_exact = H.winters_curse_release_time(me, h, tr, now)
			if curse_t then
				if (not use_flt or H.ss_ally_skill_allowed("winter_wyvern_winters_curse", nil, me))
					and curse_exact
					and (H.ss_mode_allows(cata_mode, eff, cata_dmg) or cata_mode == 2 or ui.ss_hard_always:Get())
				then
					entries[#entries + 1] = { kind = "curse", t = curse_t }
				end
			else
				local torn_t, torn_conf = nil, false
				if ui.cata_tornado:Get() then
					torn_t, torn_conf = H.tornado_expected_land_time(me, h, tr, now)
				end
				if torn_t then
					if H.ss_mode_allows(cata_mode, eff, cata_dmg) then
						entries[#entries + 1] = { kind = "tornado", t = torn_t, conf = torn_conf == true }
					end
				elseif not H.is_tornado_incoming(h, tr, now) then
					local fm_block = (tr.forced_move_end or 0) > now
					local l_end_c = use_flt and (tr.ss_lasso_end or 0) or (tr.lasso_end or 0)
					if fm_block and l_end_c > now then
						local _, l_ok_c, l_still_c = H.lasso_ss_aim(me, h, tr, now)
						if l_ok_c and l_still_c then
							fm_block = false
						end
					end
					if not fm_block then
						local h_end = use_flt and (tr.ss_hard_lock_end or 0) or (tr.hard_lock_end or 0)
						local d_end = math.max(use_flt and (tr.ss_disable_end or 0) or (tr.disable_end or 0), h_end)
						local short_end = use_flt and math.max(tr.ss_aa_stun_end or 0, tr.ss_nyx_stun_end or 0) or math.max(tr.aa_stun_end or 0, tr.nyx_stun_end or 0)
						if (d_end - now) >= 1.55 then
							local hard_ok = (h_end - now) >= 1.55
							if H.ss_mode_allows(cata_mode, eff, cata_dmg) or ((cata_mode == 2 or ui.ss_hard_always:Get()) and hard_ok) then
								entries[#entries + 1] = { kind = "disabled", d_end = d_end }
							end
						elseif short_end > now and H.ss_mode_allows(cata_mode, eff, cata_dmg) and H.short_stun_ss_safe(h, tr, short_end, c_lead, now) then
							entries[#entries + 1] = { kind = "short_stun", h = h, tr = tr, short_end = short_end }
						end
					end
				end
			end
		end
	end

	local function count_at(t_boom, allow_pred)
		local cnt, t_cnt = 0, 0
		for _, e in ipairs(entries) do
			if e.kind == "tornado" then
				if (e.conf or allow_pred) and e.t <= t_boom - 0.04 and e.t >= t_boom - 0.34 then
					cnt = cnt + 1
					t_cnt = t_cnt + 1
				end
			elseif e.kind == "curse" then
				if e.t <= t_boom - 0.08 and e.t >= t_boom - 0.90 then
					cnt = cnt + 1
				end
			elseif e.kind == "disabled" then
				if e.d_end >= t_boom - 0.20 then
					cnt = cnt + 1
				end
			elseif e.kind == "short_stun" then
				if H.short_stun_ss_safe(e.h, e.tr, e.short_end, t_boom - now, now) then
					cnt = cnt + 1
				end
			end
		end
		return cnt, t_cnt
	end

	local t_now_boom = now + c_lead
	local now_cnt, now_t = count_at(t_now_boom, false)
	local best_fc, best_ft = 0, 0
	for _, e in ipairs(entries) do
		local tc = nil
		if e.kind == "tornado" then
			tc = e.t + 0.05
		elseif e.kind == "curse" then
			tc = e.t + 0.09
		end
		if tc and tc > t_now_boom and tc <= t_now_boom + 2.80 then
			local fc, ft = count_at(tc, true)
			if fc > best_fc or (fc == best_fc and ft > best_ft) then
				best_fc = fc
				best_ft = ft
			end
		end
	end

	if tornado_only then
		if now_t == 0 then now_cnt = 0 end
		if best_ft == 0 then best_fc = 0 end
	end
	return now_cnt, best_fc
end

function H.enemy_under_active_ss(h, tr, now)
	local ss = state.active_ss
	if not ss or now >= ((ss.land_at or ss.end_at or 0) + 0.05) then return false end
	if ss.target and ss.target == h then return true end
	if ss.pos then
		local hp = H.target_pos(h, tr)
		if hp and H.dist2d(hp, ss.pos) <= 240 then
			return true
		end
	end
	return false
end

function H.watch_cast_guard(id, ent, def, target, pos, manual, now)
	if not ui.cast_guard:Get() or not ent or not def then return end
	if id == "ice_wall" or id == "cataclysm" or id == "alacrity" or id == "forge_spirit" or id == "ghost_walk"
		or id == "blink" or id == "refresher" or id == "bkb" or id == "meteor_hammer" or id == "starforge"
	then
		return
	end
	local is_tgt = (def.target == "enemy") and (target ~= nil)
	local is_aoe = (not manual) and ui.cast_guard_aoe:Get() and (K.AOE_CANCEL_RAD[id] ~= nil) and (target ~= nil) and (pos ~= nil)
	if not is_tgt and not is_aoe then return end
	local cp = Ability.GetCastPoint(ent) or 0.05
	local init_d = 0
	if target and pos and Entity.IsNPC(target) and not Entity.IsDormant(target) then
		local tp = Entity.GetAbsOrigin(target)
		if tp then init_d = H.dist2d(tp, pos) end
	end
	state.cast_guard = {
		id = id,
		ent = ent,
		def = def,
		target = target,
		pos = pos and H.copy_vec(pos) or nil,
		init_d = init_d,
		cd = Ability.GetCooldown(ent) or 0,
		manual = manual == true,
		started_at = now,
		expire_at = now + cp + 0.45,
	}
end

function H.tick_cast_guard(me, now)
	local cg = state.cast_guard
	if not cg then return end
	if not ui.cast_guard:Get() or now > cg.expire_at or not cg.ent then
		state.cast_guard = nil
		return
	end
	if (Ability.GetCooldown(cg.ent) or 0) > (cg.cd or 0) + 0.01 then
		state.cast_guard = nil
		return
	end
	local in_phase = Ability.IsInAbilityPhase(cg.ent) == true
	local pre_turn = (not cg.manual) and state.pending_cast ~= nil and state.pending_cast.ent == cg.ent and (now - cg.started_at) <= 0.35
	if not in_phase and not pre_turn then
		if now > cg.started_at + 0.25 then
			state.cast_guard = nil
		end
		return
	end
	if cg.manual and not ui.cast_guard_manual:Get() then return end
	if now < (state.cast_guard_cd[cg.ent] or 0) then return end

	local cp = Ability.GetCastPoint(cg.ent) or 0.05
	local rem = cp
	if in_phase and Ability.GetCastStartTime then
		local st_t = Ability.GetCastStartTime(cg.ent)
		if type(st_t) == "number" and st_t > 0 then
			rem = math.max(0, st_t + cp - now)
		end
	end

	local broken = false
	if cg.def.target == "enemy" then
		if not cg.target or not Entity.IsNPC(cg.target) or not Entity.IsAlive(cg.target) or Entity.IsDormant(cg.target) then
			broken = true
		else
			local tr = state.enemies[cg.target]
			if tr then
				if tr.invuln or tr.out_of_game then
					broken = true
				elseif ui.shield_smart:Get() and (tr.reflect_end or 0) > now + math.max(0, rem - 0.04) then
					broken = true
				elseif (not ui.shield_smart:Get()) and tr.lotus then
					broken = true
				elseif not cg.def.pierce and tr.immune then
					if (tr.bkb_end or 0) <= now or (tr.bkb_end - now) > math.max(0, rem - 0.04) then
						broken = true
					end
				end
			end
		end
	elseif ui.cast_guard_aoe:Get() and cg.pos and cg.target and K.AOE_CANCEL_RAD[cg.id] then
		local rad = K.AOE_CANCEL_RAD[cg.id]
		local tgt_dead = (not Entity.IsNPC(cg.target)) or (not Entity.IsAlive(cg.target))
		local tgt_far = false
		if not tgt_dead and not Entity.IsDormant(cg.target) then
			local tp = Entity.GetAbsOrigin(cg.target)
			if tp and H.dist2d(tp, cg.pos) > math.max(rad, (cg.init_d or 0) + 260) then
				tgt_far = true
			end
		end
		if tgt_dead or tgt_far then
			local any_in = false
			for eh, etr in pairs(state.enemies) do
				if H.is_target_eligible(eh, me) and not NPC.IsIllusion(eh) and not etr.dormant and not etr.invuln then
					local ep = H.target_pos(eh, etr)
					if ep and H.dist2d(ep, cg.pos) <= rad + 80 then
						any_in = true
						break
					end
				end
			end
			if not any_in then
				broken = true
			end
		end
	end
	if not broken and cg.id == "tornado" and not cg.manual and cg.target and H.tornado_unsafe_for_ally_lock(me, cg.target, cg.pos, now) then
		broken = true
	end

	if broken then
		local player = Players.GetLocal()
		if player then
			Player.HoldPosition(player, me, false, false, true, "ivp_cg")
		end
		state.cast_guard_cd[cg.ent] = now + 0.40
		if state.pending_cast and state.pending_cast.ent == cg.ent then
			state.pending_cast = nil
		end
		state.cast_guard = nil
	end
end

function H.is_sb_charging_at(me, enemy, tr, protect_allies)
	local charging = NPC.HasModifier(enemy, "modifier_spirit_breaker_charge_of_darkness") == true
	if not charging and Ability.SecondsSinceLastUse then
		local ch_ab = NPC.GetAbility(enemy, "spirit_breaker_charge_of_darkness")
		local su = ch_ab and Ability.SecondsSinceLastUse(ch_ab) or -1
		local _, _, vlen = H.norm2d(tr.vx or 0, tr.vy or 0)
		local spd = math.max(vlen, tr.ms or 0)
		if su and su >= 0 and su <= 8.0 and spd >= 650 then
			charging = true
		end
	end
	if not charging then return false end
	local mp = Entity.GetAbsOrigin(me)
	local friends = { me }
	if protect_allies and mp then
		local my_team = Entity.GetTeamNum(me)
		for _, ally in ipairs(Heroes.GetAll()) do
			if ally ~= me and Entity.GetTeamNum(ally) == my_team and Entity.IsAlive(ally) and not NPC.IsIllusion(ally) then
				local ap = Entity.GetAbsOrigin(ally)
				if ap and H.dist2d(mp, ap) <= 1400 then
					friends[#friends + 1] = ally
				end
			end
		end
	end
	for _, fr in ipairs(friends) do
		for _, mn in ipairs({ "modifier_spirit_breaker_charge_of_darkness_target", "modifier_spirit_breaker_charge_of_darkness_vision" }) do
			local mod = NPC.GetModifier(fr, mn)
			if mod then
				local caster = Modifier.GetCaster(mod)
				if not caster or caster == enemy then
					return true
				end
			end
		end
	end
	local ep = Entity.GetAbsOrigin(enemy)
	local vnx, vny, vlen = H.norm2d(tr.vx or 0, tr.vy or 0)
	if ep and vlen >= 350 then
		for _, fr in ipairs(friends) do
			local fp = Entity.GetAbsOrigin(fr)
			if fp and H.dist2d(ep, fp) <= 1300 then
				local dx, dy = H.norm2d(fp.x - ep.x, fp.y - ep.y)
				if (vnx * dx + vny * dy) >= 0.90 then
					return true
				end
			end
		end
	end
	return false
end

function H.tick_anti_init(me, now)
	if not ui.anti_init:Get() or not H.can_issue_auto_order(now) then return false end
	local mp = Entity.GetAbsOrigin(me)
	if not mp then return false end
	local rad = ui.anti_init_radius:Get()
	local protect_allies = ui.anti_init_allies:Get()
	local my_team = Entity.GetTeamNum(me)
	local allies = {}
	if protect_allies then
		for _, ally in ipairs(Heroes.GetAll()) do
			if ally ~= me and Entity.GetTeamNum(ally) == my_team and Entity.IsAlive(ally) and not NPC.IsIllusion(ally) then
				local ap = Entity.GetAbsOrigin(ally)
				if ap and H.dist2d(mp, ap) <= 1300 then
					allies[#allies + 1] = ap
				end
			end
		end
	end
	local threat = nil
	local threat_tr = nil
	local best_d = math.huge
	for enemy, tr in pairs(state.enemies) do
		if H.is_target_eligible(enemy, me) and not NPC.IsIllusion(enemy) and not tr.dormant and not tr.invuln and not tr.out_of_game and (tr.hard_disable_end or 0) <= now + 0.15 and now >= (state.anti_init_cd[enemy] or 0) then
			local ep = Entity.GetAbsOrigin(enemy)
			if ep then
				local d_me = H.dist2d(mp, ep)
				local is_jump = tr.jump_event_at ~= nil and (now - tr.jump_event_at) <= 0.75
				local near_jump = false
				if is_jump then
					if d_me <= rad then
						near_jump = true
					elseif protect_allies then
						for _, ap in ipairs(allies) do
							if H.dist2d(ap, ep) <= rad then
								near_jump = true
								break
							end
						end
					end
				end
				local is_charge = ui.anti_init_charge:Get() and H.is_sb_charging_at(me, enemy, tr, protect_allies)
				if (near_jump or is_charge) and d_me < best_d then
					best_d = d_me
					threat = enemy
					threat_tr = tr
				end
			end
		end
	end
	if not threat or not threat_tr then return false end

	local label_map = {
		["Hex"] = "hex",
		["Cold Snap"] = "cold_snap",
		["Tornado"] = "tornado",
		["Deafening Blast"] = "deafening_blast",
		["Eul's Scepter"] = "eul",
		["Ghost Walk"] = "ghost_walk",
	}
	local allow_inv = ui.anti_init_invoke:Get()
	for pass = 1, 2 do
		for _, lbl in ipairs(ui.anti_init_spells:ListEnabled()) do
			local sid = label_map[lbl]
			if sid == "ghost_walk" then
				if pass == 2 and best_d <= rad + 80 and H.cast_ghost_walk_escape(me, true, now) then
					H.mark_auto_order_tick()
					state.anti_init_cd[threat] = now + 1.2
					threat_tr.jump_event_at = nil
					return true
				end
			elseif sid then
				local is_sp = K.SPELLS[sid] ~= nil
				local sp_ready_inv = (not is_sp) or H.is_invoked(me, K.SPELLS[sid].ability)
				if (pass == 1 and sp_ready_inv) or (pass == 2 and not sp_ready_inv) then
					local ok, ent, def = H.can_cast_action(me, sid, (pass == 2 and is_sp and allow_inv) or false)
					if ok and ent and def then
						local r = H.spell_cast_range(me, ent, def, sid)
						local torn_ok = sid ~= "tornado" or (
							(threat_tr.teamfight_lock_end or 0) <= now + 0.15
							and (threat_tr.curse_end or 0) <= now + 0.15
							and not H.tornado_unsafe_for_ally_lock(me, threat, Entity.GetAbsOrigin(threat), now)
							and not H.enemy_under_active_ss(threat, threat_tr, now)
						)
						if torn_ok and best_d <= r and not H.shield_blocks_action(me, sid, ent, def, threat, threat_tr, now) and not (def.target == "enemy" and threat_tr.linken) then
							local function fire_ai()
								if H.is_target_eligible(threat, me) then
									local t_now = GameRules.GetGameTime()
									local aim = Entity.GetAbsOrigin(threat)
									if sid == "tornado" or sid == "deafening_blast" then
										local p_ai = H.predict_intercept(me, threat, sid == "tornado" and 1000 or 1100, 0.05 + NetChannel.GetAvgLatency(), t_now)
										if p_ai then
											aim = p_ai
										end
									end
									if sid == "tornado" and H.tornado_unsafe_for_ally_lock(me, threat, aim, t_now) then
										return
									end
									if H.cast_order(me, sid, threat, aim, nil) then
										H.watch_cast_guard(sid, ent, def, threat, aim, false, t_now)
										H.mark_auto_order_tick()
										state.anti_init_cd[threat] = t_now + 1.2
										threat_tr.jump_event_at = nil
										if sid == "tornado" then
											H.record_tornado_flight(me, threat, aim, t_now, true)
										end
									end
								end
							end
							if is_sp and not H.is_invoked(me, K.SPELLS[sid].ability) then
								if H.queue_invoke(me, sid, false, fire_ai) then
									return true
								end
							else
								fire_ai()
								return true
							end
						end
					end
				end
			end
		end
	end
	return false
end

function H.unit_attack_damage(u)
	if not u then return 0 end
	local lo = NPC.GetTrueDamage(u) or 0
	local hi = (NPC.GetTrueMaximumDamage and NPC.GetTrueMaximumDamage(u)) or lo
	return (lo + hi) * 0.5
end

function H.is_alacrity_hostile_target(me, tgt, my_team)
	if not tgt or not Entity.IsNPC(tgt) or not Entity.IsAlive(tgt) or Entity.IsDormant(tgt) then
		return false
	end
	local nt = Entity.GetTeamNum(tgt)
	if nt == my_team or NPC.HasState(tgt, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE) then
		return false
	end
	local un = NPC.GetUnitName(tgt)
	if (nt == 2 or nt == 3) and ((Entity.IsHero(tgt) and H.is_target_eligible(tgt, me)) or un == "npc_dota_lone_druid_bear") then
		return true
	end
	if (nt == 2 or nt == 3) and (NPC.IsTower(tgt) or NPC.IsStructure(tgt)) then
		return true
	end
	if (NPC.IsRoshan and NPC.IsRoshan(tgt)) or un == "npc_dota_miniboss" then
		return true
	end
	return false
end

function H.alacrity_has_hostile_near(me, u, my_team)
	if not state.atk_target_by_unit then
		state.atk_target_by_unit = {}
	end
	local t_now = GameRules.GetGameTime()
	local rec = state.atk_target_by_unit[u]
	if rec and rec.tgt and (t_now - (rec.at or 0)) <= 1.25 then
		return H.is_alacrity_hostile_target(me, rec.tgt, my_team)
	end
	if u == me then
		return false
	end
	local up = Entity.GetAbsOrigin(u)
	if not up then return false end
	local ufx, ufy = H.hero_forward_2d(u)
	local atk_r = (NPC.GetAttackRange(u) or 500) + (NPC.GetAttackRangeBonus(u) or 0)
	local reach = atk_r + 120
	local function facing_ok(tgt_pos)
		if not tgt_pos then return false end
		if not ufx or not ufy then return true end
		local dx, dy, dl = H.norm2d(tgt_pos.x - up.x, tgt_pos.y - up.y)
		if dl < 5 then return true end
		return (ufx * dx + ufy * dy) >= 0.78
	end
	for h, htr in pairs(state.enemies) do
		if H.is_target_eligible(h, me) and not htr.dormant then
			local hp = Entity.GetAbsOrigin(h)
			if hp and H.dist2d(up, hp) <= reach and facing_ok(hp) then
				return true
			end
		end
	end
	for _, nu in ipairs(NPCs.GetAll() or {}) do
		if H.is_alacrity_hostile_target(me, nu, my_team) then
			local nup = Entity.GetAbsOrigin(nu)
			local lim = ((NPC.IsRoshan and NPC.IsRoshan(nu)) or NPC.GetUnitName(nu) == "npc_dota_miniboss") and math.min(reach, 660) or reach
			if nup and H.dist2d(up, nup) <= lim and facing_ok(nup) then
				return true
			end
		end
	end
	return false
end

function H.sync_alacrity_targets(me, now)
	if state.alac_roster_sig ~= nil and (now - (state.alac_roster_at or 0)) < 0.75 then return end
	state.alac_roster_at = now
	local my_team = Entity.GetTeamNum(me)
	local hero_by_un = {}
	local sorted_uns = {}
	for _, ally in ipairs(Heroes.GetAll() or {}) do
		if ally ~= me and Entity.GetTeamNum(ally) == my_team and not NPC.IsIllusion(ally) then
			local un = NPC.GetUnitName(ally)
			if un and un ~= "" and un:sub(1, 14) == "npc_dota_hero_" and not hero_by_un[un] then
				hero_by_un[un] = ally
				sorted_uns[#sorted_uns + 1] = un
			end
		end
	end
	table.sort(sorted_uns)
	local sig = table.concat(sorted_uns, "|")
	if sig == state.alac_roster_sig then return end
	state.alac_roster_sig = sig

	local old_list = ui.alacrity_targets:List() or {}
	local old_en = {}
	for _, oid in ipairs(old_list) do
		old_en[oid] = ui.alacrity_targets:Get(oid) == true
	end

	local id_to_un, un_to_id = { ["Forged Spirit"] = "forged_spirit" }, { forged_spirit = "Forged Spirit" }
	local label_used = { ["Forged Spirit"] = true }
	for _, un in ipairs(sorted_uns) do
		local lbl = (GameLocalizer and GameLocalizer.FindNPC and GameLocalizer.FindNPC(un)) or ""
		if lbl == "" then
			lbl = un:gsub("^npc_dota_hero_", "")
		end
		if label_used[lbl] then
			lbl = un
		end
		label_used[lbl] = true
		id_to_un[lbl] = un
		un_to_id[un] = lbl
	end
	state.alac_id_to_unit = id_to_un

	local seen_id = {}
	local kept_items = {}
	local forge_idx = nil
	for _, oid in ipairs(old_list) do
		local un = id_to_un[oid]
		if un == "forged_spirit" or (un and hero_by_un[un]) then
			seen_id[oid] = true
			local icon = (un == "forged_spirit") and K.SPELLS.forge_spirit.icon or ("panorama/images/heroes/icons/" .. un .. "_png.vtex_c")
			kept_items[#kept_items + 1] = { oid, icon, old_en[oid] == true }
			if un == "forged_spirit" then
				forge_idx = #kept_items
			end
		end
	end

	local new_uns = {}
	for _, un in ipairs(sorted_uns) do
		local lbl = un_to_id[un]
		if not seen_id[lbl] then
			new_uns[#new_uns + 1] = un
		end
	end
	table.sort(new_uns, function(a, b)
		return H.unit_attack_damage(hero_by_un[a]) > H.unit_attack_damage(hero_by_un[b])
	end)

	local items = {}
	for i, it in ipairs(kept_items) do
		if forge_idx == #kept_items and i == forge_idx then
			for _, un in ipairs(new_uns) do
				local lbl = un_to_id[un]
				local prev_state = old_en[un]
				local on_def = (prev_state ~= nil) and prev_state or true
				items[#items + 1] = { lbl, "panorama/images/heroes/icons/" .. un .. "_png.vtex_c", on_def }
			end
		end
		items[#items + 1] = it
	end
	if forge_idx ~= #kept_items then
		for _, un in ipairs(new_uns) do
			local lbl = un_to_id[un]
			local prev_state = old_en[un]
			local on_def = (prev_state ~= nil) and prev_state or true
			items[#items + 1] = { lbl, "panorama/images/heroes/icons/" .. un .. "_png.vtex_c", on_def }
		end
	end
	if not seen_id["Forged Spirit"] then
		items[#items + 1] = { "Forged Spirit", K.SPELLS.forge_spirit.icon, old_en["Forged Spirit"] == true }
	end
	ui.alacrity_targets:Update(items, true, false)
end

function H.load_ss_filter_prefs()
	if state.ss_flt_loaded then return end
	state.ss_flt_loaded = true
	if type(db) ~= "table" then return end
	local raw_a = db[K.DB_KEY .. "_ss_ally_off"]
	if type(raw_a) == "string" and raw_a ~= "" then
		for tok in raw_a:gmatch("[^,]+") do
			state.ss_ally_off[tok] = true
		end
	end
	local raw_e = db[K.DB_KEY .. "_ss_enemy_off"]
	if type(raw_e) == "string" and raw_e ~= "" then
		for tok in raw_e:gmatch("[^,]+") do
			state.ss_enemy_off[tok] = true
		end
	end
end

function H.save_ss_filter_prefs()
	if type(db) ~= "table" then return end
	local ak = {}
	for ab, off in pairs(state.ss_ally_off) do
		if off == true then ak[#ak + 1] = ab end
	end
	table.sort(ak)
	db[K.DB_KEY .. "_ss_ally_off"] = table.concat(ak, ",")
	local ek = {}
	for ab, off in pairs(state.ss_enemy_off) do
		if off == true then ek[#ek + 1] = ab end
	end
	table.sort(ek)
	db[K.DB_KEY .. "_ss_enemy_off"] = table.concat(ek, ",")
end

function H.on_ss_filter_changed(is_ally)
	if state.ss_flt_updating then return end
	H.load_ss_filter_prefs()
	local id_map = is_ally and state.ss_ally_id_to_ab or state.ss_enemy_id_to_ab
	local wid = is_ally and ui.ss_ally_skills or ui.ss_enemy_skills
	local prefs = is_ally and state.ss_ally_off or state.ss_enemy_off
	for lbl, ab in pairs(id_map) do
		if wid:Get(lbl) then
			prefs[ab] = nil
		else
			prefs[ab] = true
		end
	end
	H.save_ss_filter_prefs()
end

ui.ss_ally_skills:SetCallback(function() H.on_ss_filter_changed(true) end)
ui.ss_enemy_skills:SetCallback(function() H.on_ss_filter_changed(false) end)

function H.format_skill_label(ab_name, hero_un, is_item)
	local function nice_cap(raw)
		return (raw:gsub("_", " "):gsub("(%a)([%w']*)", function(a, b) return a:upper() .. b end))
	end
	local an = ""
	if GameLocalizer then
		if is_item and GameLocalizer.FindItem then
			an = GameLocalizer.FindItem(ab_name) or ""
		elseif not is_item and GameLocalizer.FindAbility then
			an = GameLocalizer.FindAbility(ab_name) or ""
		end
	end
	if an == "" or an:sub(1, 1) == "#" then
		local stripped = ab_name
		if is_item then
			stripped = stripped:gsub("^item_", "")
		elseif hero_un and hero_un:sub(1, 14) == "npc_dota_hero_" then
			local hp = hero_un:sub(15) .. "_"
			if stripped:sub(1, #hp) == hp then
				stripped = stripped:sub(#hp + 1)
			end
		end
		an = nice_cap(stripped)
	end
	if hero_un and not is_item then
		local hn = (GameLocalizer and GameLocalizer.FindNPC and GameLocalizer.FindNPC(hero_un)) or ""
		if hn == "" or hn:sub(1, 1) == "#" then
			hn = nice_cap(hero_un:gsub("^npc_dota_hero_", ""))
		end
		return an .. " (" .. hn .. ")"
	end
	return an
end

function H.resolve_mod_ability_name(m, mn)
	local m_ab = Modifier.GetAbility and Modifier.GetAbility(m) or nil
	if m_ab then
		local an = Ability.GetName(m_ab)
		if an and an ~= "" then
			return K.SS_ALLY_ALIAS[an] or an
		end
	end
	if mn and K.SS_MOD_TO_AB[mn] then
		return K.SS_MOD_TO_AB[mn]
	end
	if mn then
		if mn:find("chronosphere") then return "faceless_void_chronosphere" end
		if mn:find("time_zone") then return "faceless_void_time_zone" end
		if mn:find("black_hole") then return "enigma_black_hole" end
		if mn:find("reverse_polarity") then return "magnataur_reverse_polarity" end
		if mn:find("legion_commander_duel") then return "legion_commander_duel" end
		if mn:find("coldfeet") or mn:find("cold_feet") then return "ancient_apparition_cold_feet" end
		if mn:find("winters_curse") then return "winter_wyvern_winters_curse" end
	end
	return nil
end

function H.ss_ally_skill_allowed(ab_name, caster, me)
	if not ab_name or ab_name == "" then return true end
	if caster and me then
		if caster == me then return true end
		if Entity.IsNPC(caster) and not Entity.IsSameTeam(caster, me) then return true end
	end
	local cab = K.SS_ALLY_ALIAS[ab_name] or ab_name
	local lbl = state.ss_ally_ab_to_id[cab]
	if lbl then
		return ui.ss_ally_skills:Get(lbl) == true
	end
	return state.ss_ally_off[cab] ~= true
end

function H.ss_enemy_skill_allowed(ab_name)
	if not ab_name or ab_name == "" then return true end
	local lbl = state.ss_enemy_ab_to_id[ab_name]
	if lbl then
		return ui.ss_enemy_skills:Get(lbl) == true
	end
	return state.ss_enemy_off[ab_name] ~= true
end

function H.sync_ss_skill_filters(me, now)
	H.load_ss_filter_prefs()
	if state.ss_flt_sig ~= nil and now >= (state.ss_flt_at or 0) and (now - (state.ss_flt_at or 0)) < 0.85 then
		return
	end
	state.ss_flt_at = now
	local my_team = Entity.GetTeamNum(me)
	local ally_seen, enemy_seen = {}, {}
	local ally_found, enemy_found = {}, {}
	for _, h in ipairs(Heroes.GetAll() or {}) do
		if not NPC.IsIllusion(h) and not NPC.IsMeepoClone(h) and not NPC.HasModifier(h, "modifier_arc_warden_tempest_double") then
			local un = NPC.GetUnitName(h)
			if un and un ~= "" and un:sub(1, 14) == "npc_dota_hero_" then
				local same = Entity.GetTeamNum(h) == my_team
				if same and h ~= me then
					for i = 0, 23 do
						local ab = NPC.GetAbilityByIndex(h, i)
						if ab and not Ability.IsHidden(ab) then
							local an = Ability.GetName(ab)
							if an and K.SS_ALLY_SKILL_SET[an] then
								local cab = K.SS_ALLY_ALIAS[an] or an
								if not ally_seen[cab] then
									ally_seen[cab] = true
									local icon_ab = (cab == "brewmaster_storm_cyclone") and "brewmaster_primal_split" or cab
									ally_found[#ally_found + 1] = {
										ab = cab,
										hero_un = un,
										icon = "panorama/images/spellicons/" .. icon_ab .. "_png.vtex_c",
										is_item = false,
									}
								end
							end
						end
					end
					for s = 0, 5 do
						local it = NPC.GetItemByIndex(h, s)
						if it then
							local inm = Ability.GetName(it)
							if inm and K.SS_ALLY_ITEMS[inm] and not ally_seen[inm] then
								ally_seen[inm] = true
								ally_found[#ally_found + 1] = {
									ab = inm,
									hero_un = nil,
									icon = K.SS_ALLY_ITEMS[inm],
									is_item = true,
								}
							end
						end
					end
				elseif not same then
					for i = 0, 23 do
						local ab = NPC.GetAbilityByIndex(h, i)
						if ab and not Ability.IsHidden(ab) then
							local an = Ability.GetName(ab)
							if an and K.CHANNELS[an] and an ~= "tinker_keen_teleport" and not K.SS_ENEMY_ITEMS[an] and not enemy_seen[an] then
								enemy_seen[an] = true
								enemy_found[#enemy_found + 1] = {
									ab = an,
									hero_un = un,
									icon = "panorama/images/spellicons/" .. an .. "_png.vtex_c",
									is_item = false,
								}
							end
						end
					end
					for s = 0, 5 do
						local it = NPC.GetItemByIndex(h, s)
						if it then
							local inm = Ability.GetName(it)
							if inm and K.SS_ENEMY_ITEMS[inm] and not enemy_seen[inm] then
								enemy_seen[inm] = true
								enemy_found[#enemy_found + 1] = {
									ab = inm,
									hero_un = nil,
									icon = K.SS_ENEMY_ITEMS[inm],
									is_item = true,
								}
							end
						end
					end
				end
			end
		end
	end
	local function cmp_flt(a, b)
		if a.is_item ~= b.is_item then return not a.is_item end
		if (a.hero_un or "") ~= (b.hero_un or "") then return (a.hero_un or "") < (b.hero_un or "") end
		return a.ab < b.ab
	end
	table.sort(ally_found, cmp_flt)
	table.sort(enemy_found, cmp_flt)
	local sig_parts = {}
	for _, e in ipairs(ally_found) do sig_parts[#sig_parts + 1] = "A:" .. e.ab end
	for _, e in ipairs(enemy_found) do sig_parts[#sig_parts + 1] = "E:" .. e.ab end
	local sig = table.concat(sig_parts, "|")
	if sig == state.ss_flt_sig then return end
	state.ss_flt_sig = sig

	local function build_items(list, off_map)
		local items, id_to_ab, ab_to_id, used = {}, {}, {}, {}
		for _, e in ipairs(list) do
			local lbl = H.format_skill_label(e.ab, e.hero_un, e.is_item)
			if used[lbl] then
				lbl = lbl .. " [" .. e.ab .. "]"
			end
			used[lbl] = true
			id_to_ab[lbl] = e.ab
			ab_to_id[e.ab] = lbl
			items[#items + 1] = { lbl, e.icon, off_map[e.ab] ~= true }
		end
		return items, id_to_ab, ab_to_id
	end

	local ally_items, a_id2ab, a_ab2id = build_items(ally_found, state.ss_ally_off)
	local enemy_items, e_id2ab, e_ab2id = build_items(enemy_found, state.ss_enemy_off)
	state.ss_ally_id_to_ab = a_id2ab
	state.ss_ally_ab_to_id = a_ab2id
	state.ss_enemy_id_to_ab = e_id2ab
	state.ss_enemy_ab_to_id = e_ab2id

	state.ss_flt_updating = true
	if #ally_items > 0 then
		ui.ss_ally_skills:Update(ally_items, true, false)
		ui.ss_ally_skills:Visible(true)
		ui.ss_flt_empty_ally:Visible(false)
	else
		ui.ss_ally_skills:Update({}, true, false)
		ui.ss_ally_skills:Visible(false)
		ui.ss_flt_empty_ally:Visible(true)
	end
	if #enemy_items > 0 then
		ui.ss_enemy_skills:Update(enemy_items, true, false)
		ui.ss_enemy_skills:Visible(true)
		ui.ss_flt_empty_enemy:Visible(false)
	else
		ui.ss_enemy_skills:Update({}, true, false)
		ui.ss_enemy_skills:Visible(false)
		ui.ss_flt_empty_enemy:Visible(true)
	end
	state.ss_flt_updating = false
end

function H.pick_alacrity_ally(me, combo_target, now, in_combo)
	local enabled = ui.alacrity_targets:ListEnabled() or {}
	if #enabled == 0 then return nil, -1 end
	local mp = Entity.GetAbsOrigin(me)
	if not mp then return nil, -1 end
	local my_team = Entity.GetTeamNum(me)
	local ent, def = H.get_action_entity(me, "alacrity")
	local cast_r = (ent and def) and H.spell_cast_range(me, ent, def, "alacrity") or 650
	local prio_mode = ui.alacrity_priority:Get()
	local combo_pos = (in_combo and combo_target) and H.target_pos(combo_target, state.enemies[combo_target]) or nil

	local function is_ready_unit(u)
		if not u or u == me or not Entity.IsAlive(u) or Entity.IsDormant(u) or Entity.GetTeamNum(u) ~= my_team then
			return false
		end
		if NPC.HasState(u, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE) or NPC.HasState(u, Enum.ModifierState.MODIFIER_STATE_OUT_OF_GAME) then
			return false
		end
		if NPC.HasModifier(u, "modifier_invoker_alacrity") then return false end
		local up = Entity.GetAbsOrigin(u)
		if not up or H.dist2d(mp, up) > cast_r then return false end
		if NPC.IsAttacking(u) and H.alacrity_has_hostile_near(me, u, my_team) then
			return true
		end
		if in_combo and combo_pos then
			local u_reach = (NPC.GetAttackRange(u) or 500) + (NPC.GetAttackRangeBonus(u) or 0) + 220
			if H.dist2d(up, combo_pos) <= u_reach then
				return true
			end
		end
		return false
	end

	local allies = Heroes.GetAll() or {}
	local best_tgt, best_dmg = nil, -1
	for _, id in ipairs(enabled) do
		local cand, cand_dmg = nil, -1
		if id == "Forged Spirit" then
			H.refresh_my_summons(me, now, false)
			for _, f in ipairs(state.my_summons.forges or {}) do
				if is_ready_unit(f) then
					local d = H.unit_attack_damage(f)
					if d > cand_dmg then
						cand_dmg = d
						cand = f
					end
				end
			end
		else
			local un = (state.alac_id_to_unit and state.alac_id_to_unit[id]) or id
			for _, ally in ipairs(allies) do
				if not NPC.IsIllusion(ally) and NPC.GetUnitName(ally) == un and is_ready_unit(ally) then
					local d = H.unit_attack_damage(ally)
					if d > cand_dmg then
						cand_dmg = d
						cand = ally
					end
				end
			end
		end
		if cand then
			if prio_mode == 0 then
				return cand, cand_dmg
			end
			if cand_dmg > best_dmg then
				best_dmg = cand_dmg
				best_tgt = cand
			end
		end
	end
	return best_tgt, best_dmg
end

function H.estimate_invoke_time(me, spell_id, now)
	local def = K.SPELLS[spell_id]
	if not def then return 0 end
	if H.is_invoked(me, def.ability) then return 0 end
	local cur = H.active_orbs(me)
	local exact_ready = (now - (state.last_orb_press_at or 0) >= 0.35) and H.orbs_match_recipe(cur, def.recipe)
	local n_orb = exact_ready and 0 or (def.recipe and #def.recipe or 3)
	local sp = H.combo_speed_profile(state.wave and state.wave.slot or state.active_slot)
	local lat = H.clamp(NetChannel.GetAvgLatency() or 0, 0.01, 0.25)
	local orb_t = (n_orb > 0) and ((n_orb - 1) * sp.orb_gap + sp.inv_gap) or 0
	return orb_t + math.max(lat + 0.05, sp.inv_wait * 0.75)
end

function H.interrupt_can_reach(me, sid, ent, def, enemy, tr, want_tp, want_ch, now, already_invoked)
	local mp = Entity.GetAbsOrigin(me)
	local ep = Entity.GetAbsOrigin(enemy)
	if not mp or not ep or not tr then return false, 0 end
	local r = H.spell_cast_range(me, ent, def, sid)
	local d = H.dist2d(mp, ep)
	if d > r then return false, 0 end
	local lat = H.clamp(NetChannel.GetAvgLatency() or 0, 0.01, 0.25)
	local inv_t = already_invoked and 0 or H.estimate_invoke_time(me, sid, now)
	local turn_t = H.clamp((NPC.GetTimeToFacePosition and NPC.GetTimeToFacePosition(me, ep)) or 0, 0, 0.35)
	local cp = (ent and Ability.GetCastPoint(ent)) or (def and def.delay) or 0.05
	local flight_t = 0
	local margin = 0.08
	if sid == "tornado" then
		flight_t = math.max(0, d - 150) / 1000
		margin = 0.14
	end
	local hit_t = inv_t + turn_t + cp + lat + flight_t + margin
	local tp_active = want_tp and tr.channel_tp
	local ch_active = want_ch and tr.channel_spell
	if tp_active then
		local tp_end = tr.tp_end or 0
		if ch_active and (tr.channel_end or 0) > tp_end then
			tp_end = tr.channel_end
		end
		if tp_end <= now then return false, flight_t end
		return hit_t <= (tp_end - now), flight_t
	elseif ch_active then
		local ch_end = tr.channel_end or 0
		if ch_end > 0 then
			if ch_end <= now then return false, flight_t end
			return hit_t <= (ch_end - now), flight_t
		end
		return hit_t <= 2.2, flight_t
	end
	return false, flight_t
end

function H.tick_automation(me, in_combo, now)
	if in_combo or state.farm_run or state.invoke_q or state.pending_cast then return end
	if H.is_hero_channelling(me) or NPC.IsStunned(me) then return end
	if H.is_ss_priority_active(now) or not H.can_issue_auto_order(now) then return end
	local is_invis = H.is_invis_or_fading(me, now)
	local is_silenced = NPC.IsSilenced(me)
	local mp = Entity.GetAbsOrigin(me)
	local hp_pct = Entity.GetHealth(me) / math.max(1, Entity.GetMaxHealth(me)) * 100
	local lv = state.orb_lv or H.orb_levels(me)

	if ui.auto_ghost_hp:Get() and not is_invis and hp_pct <= ui.ghost_hp_pct:Get() then
		local near = false
		for h in pairs(state.enemies) do
			if H.is_target_eligible(h, me) and H.dist2d(mp, Entity.GetAbsOrigin(h)) <= 900 then
				near = true
				break
			end
		end
		if near then
			if H.cast_ghost_walk_escape(me, ui.ghost_wex_after:Get(), now) then
				return
			end
		end
	end
	if not is_invis and H.try_neutral_saves(me, false, now) then return end
	if is_silenced then return end
	if not is_invis and H.tick_anti_init(me, now) then return end

	if ui.def_tornado:Get() and not is_invis and hp_pct <= ui.def_tornado_hp:Get() then
		local max_r = ui.def_tornado_range:Get()
		local my_team = Entity.GetTeamNum(me)
		local ally_near = false
		for _, h in ipairs(Heroes.GetAll()) do
			if h ~= me and Entity.GetTeamNum(h) == my_team and Entity.IsAlive(h) and H.dist2d(mp, Entity.GetAbsOrigin(h)) <= 850 then
				ally_near = true
				break
			end
		end
		if not ally_near then
			local chaser = nil
			for enemy, tr in pairs(state.enemies) do
				if H.is_target_eligible(enemy, me) and not NPC.IsIllusion(enemy) and not tr.dormant
					and not tr.immune and not tr.invuln and not tr.taunted and not tr.out_of_game
					and (tr.hard_lock_end or 0) <= now + 0.25 and tr.disable_end <= now
					and H.dist2d(mp, Entity.GetAbsOrigin(enemy)) <= max_r
					and not H.tornado_unsafe_for_ally_lock(me, enemy, Entity.GetAbsOrigin(enemy), now)
				then
					chaser = enemy
					break
				end
			end
			if chaser then
				local ok = H.can_cast_action(me, "tornado", true)
				if ok then
					H.queue_invoke(me, "tornado", false, function()
						local t_now = GameRules.GetGameTime()
						if H.is_invis_or_fading(me, t_now) then return end
						if H.is_target_eligible(chaser, me) then
							local cp = Entity.GetAbsOrigin(chaser)
							if H.tornado_unsafe_for_ally_lock(me, chaser, cp, t_now) then
								return
							end
							if H.cast_order(me, "tornado", chaser, cp, nil) then
								H.record_tornado_flight(me, chaser, cp, t_now, true)
								H.mark_auto_order_tick()
							end
						end
					end)
					if state.invoke_q then state.invoke_q.abort_on_invis = true end
					return
				end
			end
		end
	end

	if ui.auto_interrupt:Get() and not is_invis then
		local want_tp = ui.interrupt_tp:Get()
		local want_ch = ui.interrupt_channels:Get()
		for _, spell_label in ipairs(ui.interrupt_spells:ListEnabled()) do
			local sid = spell_label == "Cold Snap" and "cold_snap" or (spell_label == "Tornado" and "tornado" or nil)
			if sid then
				local ok, ent, def = H.can_cast_action(me, sid, ui.interrupt_invoke:Get())
				if ok and ent then
					for enemy, tr in pairs(state.enemies) do
						local need_cancel = (want_tp and tr.channel_tp) or (want_ch and tr.channel_spell)
						if need_cancel and H.is_target_eligible(enemy, me) and not NPC.IsIllusion(enemy) and not tr.dormant and not tr.immune and not tr.invuln and not tr.taunted and not tr.out_of_game and (tr.hard_lock_end or 0) <= now + 0.15 then
							local torn_safe = sid ~= "tornado" or (
								(tr.teamfight_lock_end or 0) <= now + 0.15
								and (tr.curse_end or 0) <= now + 0.15
								and not H.tornado_unsafe_for_ally_lock(me, enemy, Entity.GetAbsOrigin(enemy), now)
								and (tr.channel_tp or not H.enemy_under_active_ss(enemy, tr, now))
							)
							if torn_safe and (sid ~= "cold_snap" or (not tr.linken and not tr.lotus)) then
								local can_hit = H.interrupt_can_reach(me, sid, ent, def, enemy, tr, want_tp, want_ch, now, false)
								if can_hit then
									local was_chan = tr.channel_spell == true
									local queued = H.queue_invoke(me, sid, false, function()
										local t_now = GameRules.GetGameTime()
										local tr_now = state.enemies[enemy]
										if H.is_invis_or_fading(me, t_now) then
											if tr_now then tr_now.interrupt_sent_until = 0 end
											return
										end
										local w_tp = ui.interrupt_tp:Get()
										local w_ch = ui.interrupt_channels:Get()
										local still_need = tr_now and ((w_tp and tr_now.channel_tp) or (w_ch and tr_now.channel_spell))
										if still_need and H.is_target_eligible(enemy, me) and not tr_now.dormant and not tr_now.immune and not tr_now.invuln and not tr_now.taunted and not tr_now.out_of_game then
											local torn_ok_now = sid ~= "tornado" or (
												(tr_now.teamfight_lock_end or 0) <= t_now + 0.15
												and (tr_now.curse_end or 0) <= t_now + 0.15
												and not H.tornado_unsafe_for_ally_lock(me, enemy, Entity.GetAbsOrigin(enemy), t_now)
												and (tr_now.channel_tp or not H.enemy_under_active_ss(enemy, tr_now, t_now))
											)
											local reach_now, fl_t = H.interrupt_can_reach(me, sid, ent, def, enemy, tr_now, w_tp, w_ch, t_now, true)
											if torn_ok_now and reach_now then
												local ep = Entity.GetAbsOrigin(enemy)
												if H.cast_order(me, sid, enemy, ep, nil) then
													H.watch_cast_guard(sid, ent, def, enemy, ep, false, t_now)
													H.mark_auto_order_tick()
													tr_now.interrupt_sent_until = t_now + math.max(0.75, (fl_t or 0) + 0.25)
													if sid == "tornado" then
														H.record_tornado_flight(me, enemy, ep, t_now, true)
														if was_chan then
															tr_now.auto_int_tornado_until = t_now + 4.5
														end
													end
													return
												end
											end
										end
										if tr_now then tr_now.interrupt_sent_until = 0 end
									end)
									if queued then
										if state.invoke_q then
											state.invoke_q.abort_on_invis = true
											tr.interrupt_sent_until = now + 0.75
										end
										return
									end
								end
							end
						end
					end
				end
			end
		end
	end

	if ui.auto_dispel:Get() and not is_invis then
		local ok, ent, def = H.can_cast_action(me, "tornado", ui.dispel_invoke:Get())
		if ok and ent then
			local r = math.min(ui.dispel_range:Get(), H.spell_cast_range(me, ent, def, "tornado"))
			local lat = NetChannel.GetAvgLatency()
			for enemy, tr in pairs(state.enemies) do
				if tr.dispel_buff and H.is_target_eligible(enemy, me) and not NPC.IsIllusion(enemy) and not tr.immune and not tr.invuln and not tr.taunted and not tr.out_of_game and (tr.hard_lock_end or 0) <= now + 0.25 and (tr.teamfight_lock_end or 0) <= now + 0.15 and (tr.curse_end or 0) <= now + 0.15 and (tr.cc_end or 0) <= now + 0.35 and not H.enemy_under_active_ss(enemy, tr, now) and not tr.dormant and H.dist2d(mp, Entity.GetAbsOrigin(enemy)) <= r and not H.tornado_unsafe_for_ally_lock(me, enemy, Entity.GetAbsOrigin(enemy), now) then
					H.queue_invoke(me, "tornado", false, function()
						local t_now = GameRules.GetGameTime()
						if H.is_invis_or_fading(me, t_now) then return end
						if H.is_target_eligible(enemy, me) then
							local aim = H.predict_intercept(me, enemy, 1000, 0.05 + lat, t_now) or Entity.GetAbsOrigin(enemy)
							if H.tornado_unsafe_for_ally_lock(me, enemy, aim, t_now) then
								return
							end
							if H.cast_order(me, "tornado", enemy, aim, nil) then
								H.watch_cast_guard("tornado", ent, def, enemy, aim, false, t_now)
								H.record_tornado_flight(me, enemy, aim, t_now, true)
								H.mark_auto_order_tick()
							end
						end
					end)
					if state.invoke_q then state.invoke_q.abort_on_invis = true end
					return
				end
			end
		end
	end

	local alac_time_ok = true
	local alac_s_raw = ui.alacrity_min_start:Get()
	local alac_e_raw = ui.alacrity_min_end:Get()
	if alac_s_raw > 0 or alac_e_raw > 0 then
		local dota_t = (GameRules and GameRules.GetDOTATime and GameRules.GetDOTATime(false, false))
			or math.max(0, now - ((GameRules and GameRules.GetGameStartTime and GameRules.GetGameStartTime()) or 0))
		local turbo_mul = (GameRules and GameRules.GetGameMode and GameRules.GetGameMode() == Enum.GameMode.DOTA_GAMEMODE_TURBO) and 0.5 or 1.0
		local cur_min = math.max(0, dota_t) / 60
		local alac_s = alac_s_raw * turbo_mul
		local alac_e = alac_e_raw * turbo_mul
		alac_time_ok = cur_min >= alac_s and (alac_e <= 0 or cur_min <= alac_e)
	end

	if alac_time_ok and ui.auto_alacrity:Get() and not is_invis and now >= state.manual_pause_until then
		local mana_pct = NPC.GetMana(me) / math.max(1, NPC.GetMaxMana(me)) * 100
		if mana_pct >= ui.alacrity_mana:Get() then
			local ok, ent_al, def_al = H.can_cast_action(me, "alacrity", ui.alacrity_invoke:Get())
			if ok then
				local best_tgt, best_dmg = nil, -1
				local my_team = Entity.GetTeamNum(me)
				local cast_r = (ent_al and def_al) and H.spell_cast_range(me, ent_al, def_al, "alacrity") or 650
				if ui.alacrity_ally:Get() then
					best_tgt, best_dmg = H.pick_alacrity_ally(me, nil, now, false)
				end
				local self_ok = (not NPC.HasModifier(me, "modifier_invoker_alacrity")) and NPC.IsAttacking(me) and H.alacrity_has_hostile_near(me, me, my_team)
				if best_tgt then
					if ui.alacrity_priority:Get() == 1 and self_ok and H.unit_attack_damage(me) > best_dmg then
						best_tgt = me
					end
				elseif self_ok then
					best_tgt = me
				end
				if best_tgt then
					H.queue_invoke(me, "alacrity", false, function()
						if H.is_invis_or_fading(me, GameRules.GetGameTime()) then return end
						if Entity.IsAlive(best_tgt) then
							local ap = Entity.GetAbsOrigin(best_tgt)
							local mp_now = Entity.GetAbsOrigin(me)
							if ap and mp_now and (best_tgt == me or H.dist2d(mp_now, ap) <= cast_r + 60) then
								if H.cast_order(me, "alacrity", best_tgt, ap, nil) then
									H.mark_auto_order_tick()
								end
							end
						end
					end)
					if state.invoke_q then state.invoke_q.abort_on_invis = true end
					return
				end
			end
		end
	end
end

function H.pick_precast_target(me, by_cursor, now)
	local mp = Entity.GetAbsOrigin(me)
	if by_cursor then
		local cpos = Input.GetWorldCursorPos()
		if not cpos then return nil end
		local best, best_d = nil, 550
		for _, h in ipairs(Heroes.GetAll()) do
			if h ~= me and H.is_target_eligible(h, me) and not NPC.IsIllusion(h) and not Entity.IsDormant(h) then
				local hp = Entity.GetAbsOrigin(h)
				if hp then
					local dc = H.dist2d(cpos, hp)
					if dc <= best_d and H.dist2d(mp, hp) <= 2200 then
						best_d = dc
						best = h
					end
				end
			end
		end
		return best
	end
	local combat_r = math.max(1500, ui.target_radius:Get() + 350)
	local cur = state.precast_auto_target
	if cur and Entity.IsNPC(cur) and H.is_target_eligible(cur, me) and not NPC.IsIllusion(cur) and not Entity.IsDormant(cur) then
		local chp = Entity.GetAbsOrigin(cur)
		if chp and H.dist2d(mp, chp) <= combat_r + 250 and (now - (state.precast_auto_at or 0)) <= 2.5 then
			return cur
		end
	end
	local best, best_d = nil, combat_r
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and H.is_target_eligible(h, me) and not NPC.IsIllusion(h) and not Entity.IsDormant(h) then
			local hp = Entity.GetAbsOrigin(h)
			if hp then
				local d = H.dist2d(mp, hp)
				if d <= best_d then
					best_d = d
					best = h
				end
			end
		end
	end
	if best then
		state.precast_auto_target = best
		state.precast_auto_at = now
	else
		state.precast_auto_target = nil
	end
	return best
end

function H.dynamic_opener_pair(me, target)
	local lv = state.orb_lv or H.orb_levels(me)
	local orb_sum = (lv.Q or 0) + (lv.W or 0) + (lv.E or 0)
	local pref = nil
	if target and Entity.IsNPC(target) and Entity.IsAlive(target) and not Entity.IsDormant(target) and not Entity.IsSameTeam(me, target) then
		local btn = H.scan_enemy_buttons(target)
		local mp = Entity.GetAbsOrigin(me)
		local tp = Entity.GetAbsOrigin(target)
		local dist = tp and H.dist2d(mp, tp) or 9999
		local _, near_cnt = H.count_alive_enemy_heroes(me, tp)
		local has_hex = ui.items_enable:Get() and H.is_hud_item_enabled("hex", "off") and H.can_cast_action(me, "hex", false)
		local has_silence = ui.items_enable:Get() and ((H.is_hud_item_enabled("bloodthorn", "off") and H.can_cast_action(me, "bloodthorn", false)) or (H.is_hud_item_enabled("orchid", "off") and H.can_cast_action(me, "orchid", false)))
		local has_q_scep = H.has_quas_scepter(me)
		local has_e_scep = H.has_scepter(me)
		if btn.ready_bkb_immune then
			if has_hex then
				if lv.E >= lv.W then
					if has_e_scep and lv.E >= 4 then
						pref = { "sun_strike", "chaos_meteor", "cold_snap", "deafening_blast", "ice_wall", "tornado" }
					else
						pref = { "cold_snap", "chaos_meteor", "sun_strike", "deafening_blast", "ice_wall", "tornado" }
					end
				else
					pref = { "cold_snap", "emp", "ice_wall", "tornado", "chaos_meteor" }
				end
			else
				if has_q_scep or dist <= 560 then
					pref = { "cold_snap", "ice_wall", "tornado", "emp", "deafening_blast" }
				else
					pref = { "cold_snap", "tornado", "emp", "ice_wall", "deafening_blast" }
				end
			end
		elseif btn.ready_mobility then
			if has_hex or (has_silence and not btn.ready_item_dispel) then
				if lv.E >= lv.W then
					pref = { "cold_snap", "chaos_meteor", "sun_strike", "ice_wall", "deafening_blast", "tornado" }
				else
					pref = { "cold_snap", "emp", "ice_wall", "tornado", "chaos_meteor" }
				end
			else
				if has_q_scep or dist <= 560 then
					pref = { "cold_snap", "ice_wall", "deafening_blast", "chaos_meteor", "tornado" }
				elseif lv.E >= lv.W then
					pref = { "cold_snap", "chaos_meteor", "deafening_blast", "tornado", "ice_wall" }
				else
					pref = { "cold_snap", "emp", "tornado", "ice_wall", "deafening_blast" }
				end
			end
		elseif btn.ready_dispel then
			if has_q_scep or dist <= 560 then
				pref = { "cold_snap", "ice_wall", "chaos_meteor", "emp", "tornado" }
			elseif lv.E >= lv.W then
				pref = { "cold_snap", "chaos_meteor", "tornado", "emp", "ice_wall" }
			else
				pref = { "cold_snap", "emp", "tornado", "ice_wall" }
			end
		else
			if near_cnt >= 2 then
				if lv.E >= lv.W + 2 then
					pref = { "tornado", "chaos_meteor", "emp", "deafening_blast", "cold_snap" }
				else
					pref = { "tornado", "emp", "chaos_meteor", "deafening_blast", "ice_wall", "cold_snap" }
				end
			elseif dist <= 420 then
				pref = { "cold_snap", "ice_wall", "chaos_meteor", "deafening_blast", "tornado" }
			end
		end
	end
	if not pref then
		if lv.W == 0 then
			pref = { "cold_snap", "forge_spirit", "ice_wall" }
		elseif lv.E == 0 or lv.W >= lv.E + 2 then
			pref = { "tornado", "emp", "cold_snap", "ice_wall", "alacrity" }
		elseif lv.E >= lv.W + 2 then
			if orb_sum < 12 then
				pref = { "cold_snap", "tornado", "forge_spirit", "chaos_meteor", "ice_wall", "alacrity" }
			else
				pref = { "tornado", "chaos_meteor", "cold_snap", "ice_wall", "emp", "deafening_blast" }
			end
		else
			pref = { "tornado", "emp", "cold_snap", "chaos_meteor", "ice_wall", "deafening_blast" }
		end
	end
	local want = {}
	local good_abs = {}
	local skip_emp_pre = target ~= nil and H.target_is_manaless(target) and not H.emp_has_value(me, target, state.enemies[target], lv, GameRules.GetGameTime())
	for _, sid in ipairs(pref) do
		local def = K.SPELLS[sid]
		if def and not (skip_emp_pre and sid == "emp") and H.recipe_learned(def.recipe, lv) and H.dyn_spell_allowed(sid) then
			good_abs[def.ability] = true
			local ab = NPC.GetAbility(me, def.ability)
			if ab and Ability.GetCooldown(ab) <= 0.20 and want[1] ~= sid and want[2] ~= sid then
				want[#want + 1] = sid
				if #want >= 2 then break end
			end
		end
	end
	if #want < 2 then
		for _, sid in ipairs(pref) do
			local def = K.SPELLS[sid]
			if def and not (skip_emp_pre and sid == "emp") and H.recipe_learned(def.recipe, lv) and H.dyn_spell_allowed(sid) then
				good_abs[def.ability] = true
				if want[1] ~= sid and want[2] ~= sid then
					want[#want + 1] = sid
					if #want >= 2 then break end
				end
			end
		end
	end
	return want, good_abs
end

function H.tick_precast(me, in_combo, now, new_sim_tick)
	local pm = ui.precast_mode:Get()
	local inv_ab = NPC.GetAbility(me, "invoker_invoke")
	local inv_cd_p = inv_ab and Ability.GetCooldown(inv_ab) or 0
	local key_down = (not Input.IsInputCaptured()) and ui.precast_key:IsDown()
	if not Input.IsInputCaptured() and ui.precast_key:IsPressed() then
		state.precast_target = H.pick_precast_target(me, true, now)
		state.precast_req_until = now + math.max(2.6, inv_cd_p + 1.8)
		state.precast_manual_lock_until = now + math.max(4.5, inv_cd_p + 3.0)
		state.farm_run = nil
		state.farm_toggle_on = false
		if state.invoke_q and not state.invoke_q.is_auto_ss then
			state.invoke_q = nil
		end
		if not in_combo then
			state.pending_cast = nil
		end
	elseif key_down and not in_combo then
		state.farm_run = nil
		state.farm_toggle_on = false
		state.pending_cast = nil
		if state.invoke_q and not state.invoke_q.is_auto_ss and not state.invoke_q.is_precast and not state.invoke_q.invoked_sent then
			state.invoke_q = nil
		end
	end
	if in_combo then
		state.precast_target = nil
		state.precast_req_until = 0
		return
	end
	if state.farm_run or state.invoke_q or state.pending_cast then return end
	if H.is_hero_channelling(me) or NPC.IsStunned(me) then return end
	local manual_pre = key_down or now < (state.precast_req_until or 0)
	if H.is_ss_priority_active(now) then return end
	if not manual_pre and (H.is_ext_cast_yielding(now) or not H.humanizer_ready()) then return end
	if state.precast_target and (not Entity.IsNPC(state.precast_target) or not H.is_target_eligible(state.precast_target, me)) then
		state.precast_target = nil
	end
	if key_down and not state.precast_target then
		state.precast_target = H.pick_precast_target(me, true, now)
	end
	if (not manual_pre) and (new_sim_tick == false) then return end
	if (pm == 0 or pm == 1) and not manual_pre then return end
	if not manual_pre and now < (state.precast_manual_lock_until or 0) then return end
	if H.queue_len() >= 2 then return end
	if not manual_pre and (now < state.manual_pause_until or now < (state.orb_manual_pause_until or 0) or now < (state.precast_pause_until or 0)) then return end
	if not manual_pre and H.is_invis_or_fading(me, now) then
		return
	end
	local auto_tgt = nil
	if pm == 3 and not manual_pre then
		auto_tgt = H.pick_precast_target(me, false, now)
		if not auto_tgt then return end
	end
	if not inv_ab or inv_cd_p > 0.05 then return end

	local function pre_invoke(sid, want_d)
		H.queue_invoke(me, sid, want_d)
		if state.invoke_q then
			state.invoke_q.is_precast = true
			if not manual_pre then
				state.invoke_q.abort_on_invis = true
			end
		end
	end

	local lv = state.orb_lv or H.orb_levels(me)
	local want = {}
	local sl_pre = state.active_slot > 0 and state.slots[state.active_slot] or nil
	if state.active_slot == 0 or (not sl_pre) or not sl_pre.actions or #sl_pre.actions == 0 then
		local pre_tgt = manual_pre and state.precast_target or (pm == 3 and auto_tgt or nil)
		local dyn_want, good_abs = H.dynamic_opener_pair(me, pre_tgt)
		if #dyn_want == 0 then return end
		local orb_sum = (lv.Q or 0) + (lv.W or 0) + (lv.E or 0)
		if not manual_pre and (pm == 2 or pm == 3) and orb_sum < 16 then
			local d_name, f_name = H.slot_names(me)
			local function slot_ready_opener(aname)
				if not aname or not good_abs[aname] then return false end
				local ab = NPC.GetAbility(me, aname)
				return ab ~= nil and Ability.GetCooldown(ab) <= 4.0
			end
			if slot_ready_opener(d_name) and slot_ready_opener(f_name) then return end
			for _, sid in ipairs(dyn_want) do
				if not H.is_invoked(me, K.SPELLS[sid].ability) then
					pre_invoke(sid, false)
					return
				end
			end
			return
		end
		want = dyn_want
	else
		for _, aid in ipairs(sl_pre.actions) do
			if K.SPELLS[aid] and H.recipe_learned(K.SPELLS[aid].recipe, lv) then
				local id_map = (aid == "cataclysm") and "sun_strike" or aid
				local ab = NPC.GetAbility(me, K.SPELLS[id_map].ability)
				if ab and Ability.GetCooldown(ab) <= 0.15 and want[1] ~= id_map and want[2] ~= id_map then
					want[#want + 1] = id_map
					if #want >= 2 then break end
				end
			end
		end
		if #want < 2 then
			for _, aid in ipairs(sl_pre.actions) do
				if K.SPELLS[aid] and H.recipe_learned(K.SPELLS[aid].recipe, lv) then
					local id_map = (aid == "cataclysm") and "sun_strike" or aid
					if want[1] ~= id_map and want[2] ~= id_map then
						want[#want + 1] = id_map
						if #want >= 2 then break end
					end
				end
			end
		end
	end
	if #want == 0 then return end
	if #want == 1 then
		local inv, sidx = H.is_invoked(me, K.SPELLS[want[1]].ability)
		if not inv or (ui.precast_d:Get() and sidx ~= 3) then
			pre_invoke(want[1], ui.precast_d:Get())
		else
			state.precast_req_until = 0
			state.precast_target = nil
		end
		return
	end
	local s1, s2 = want[1], want[2]
	local d_name, f_name = H.slot_names(me)
	local a1, a2 = K.SPELLS[s1].ability, K.SPELLS[s2].ability
	local orb_sum_pre = (lv.Q or 0) + (lv.W or 0) + (lv.E or 0)
	local inv_wait_s = math.max(2.0, math.min(7.0, 7.3 - 0.3 * orb_sum_pre)) + 1.5
	if ui.precast_d:Get() then
		if d_name == a1 and f_name == a2 then
			state.precast_req_until = 0
			state.precast_target = nil
			return
		end
		if d_name ~= a2 and d_name ~= a1 then
			pre_invoke(s2, false)
			if (state.precast_req_until or 0) > now then
				state.precast_req_until = math.max(state.precast_req_until, now + inv_wait_s)
			end
		elseif d_name == a2 then
			pre_invoke(s1, true)
		elseif f_name ~= a2 then
			pre_invoke(s2, false)
			if (state.precast_req_until or 0) > now then
				state.precast_req_until = math.max(state.precast_req_until, now + inv_wait_s)
			end
		end
	else
		if (d_name == a1 or f_name == a1) and (d_name == a2 or f_name == a2) then
			state.precast_req_until = 0
			state.precast_target = nil
			return
		end
		if d_name ~= a1 and f_name ~= a1 then
			pre_invoke(s1, false)
			if (state.precast_req_until or 0) > now then
				state.precast_req_until = math.max(state.precast_req_until, now + inv_wait_s)
			end
		elseif d_name ~= a2 and f_name ~= a2 then
			pre_invoke(s2, false)
		end
	end
end

function H.build_switch_list()
	local count = ui.slot_count:Get()
	local inc_dyn = ui.switch_include_dyn:Get()
	local skip_empty = ui.switch_skip_empty:Get()
	local list = {}
	if inc_dyn then
		list[#list + 1] = 0
	end
	for i = 1, count do
		local sl = state.slots[i]
		local has_acts = sl ~= nil and sl.actions ~= nil and #sl.actions > 0
		if (not skip_empty) or has_acts then
			list[#list + 1] = i
		end
	end
	if #list == 0 then
		if count < 1 then
			list[1] = 0
		else
			for i = 1, count do
				list[#list + 1] = i
			end
		end
	end
	return list
end

function H.step_combo_slot(dir, now)
	local list = H.build_switch_list()
	local n = #list
	if n == 0 then return false end
	local cur = state.active_slot or 0
	local idx = nil
	for i = 1, n do
		if list[i] == cur then
			idx = i
			break
		end
	end
	local wrap = ui.switch_wrap:Get()
	local next_idx
	if idx then
		next_idx = idx + dir
		if next_idx > n then
			next_idx = wrap and 1 or n
		elseif next_idx < 1 then
			next_idx = wrap and n or 1
		end
	elseif dir > 0 then
		next_idx = wrap and 1 or n
		for i = 1, n do
			if list[i] > cur then
				next_idx = i
				break
			end
		end
	else
		next_idx = wrap and n or 1
		for i = n, 1, -1 do
			if list[i] < cur then
				next_idx = i
				break
			end
		end
	end
	local target_slot = list[next_idx]
	if target_slot == cur then return false end
	state.active_slot = target_slot
	H.reset_combo_run()
	if state.invoke_q and not state.invoke_q.is_auto_ss and not state.invoke_q.invoked_sent and not state.was_in_combo then
		state.invoke_q = nil
	end
	state.precast_pause_until = math.max(state.precast_pause_until or 0, now + 0.35)
	state.switch_save_at = now + 0.40
	if ui.switch_toast:Get() then
		local clk = os.clock()
		state.switch_toast = { slot = target_slot, shown_at = clk, expire_at = clk + 0.90 }
	end
	return true
end

function H.tick_ui_binds(now)
	if (state.switch_save_at or 0) > 0 and now >= state.switch_save_at then
		state.switch_save_at = 0
		H.save_store()
	end
	if Input.IsInputCaptured() then
		state.switch_hold_dir = 0
		return
	end
	if ui.switch_enable:Get() then
		local clk = os.clock()
		local next_p = ui.switch_next:IsPressed()
		local prev_p = ui.switch_prev:IsPressed()
		local next_d = ui.switch_next:IsDown()
		local prev_d = ui.switch_prev:IsDown()
		local hold_delay = ui.switch_hold_delay:Get() / 1000
		local hold_speed = ui.switch_hold_speed:Get() / 1000
		if next_p then
			H.step_combo_slot(1, now)
			state.switch_hold_dir = 1
			state.switch_next_step_at = clk + hold_delay
		elseif prev_p then
			H.step_combo_slot(-1, now)
			state.switch_hold_dir = -1
			state.switch_next_step_at = clk + hold_delay
		elseif state.switch_hold_dir == 1 and next_d then
			if clk >= (state.switch_next_step_at or 0) then
				H.step_combo_slot(1, now)
				state.switch_next_step_at = clk + hold_speed
			end
		elseif state.switch_hold_dir == -1 and prev_d then
			if clk >= (state.switch_next_step_at or 0) then
				H.step_combo_slot(-1, now)
				state.switch_next_step_at = clk + hold_speed
			end
		else
			state.switch_hold_dir = 0
		end
	else
		state.switch_hold_dir = 0
	end
	if ui.builder_key:IsPressed() then
		state.builder_open = not state.builder_open
		if state.builder_open then
			state.builder_slot = H.clamp(state.active_slot or 0, 0, ui.slot_count:Get())
		end
	end
	if ui.slot_bind_d:IsPressed() then
		state.active_slot = 0
		H.reset_combo_run()
		H.save_store()
	end
	for i = 1, ui.slot_count:Get() do
		if ui.slot_binds[i]:IsPressed() then
			state.active_slot = i
			H.reset_combo_run()
			H.save_store()
		end
	end
end

function H.tick_binds(me, now)
	if Input.IsInputCaptured() then return end
	if ui.bind_self_ghost:IsPressed() then
		state.farm_toggle_on = false
		state.farm_run = nil
		H.try_ghost_purge(me, now)
		local ok = H.can_cast_action(me, "ghost_walk", true)
		if ok then
			H.queue_invoke(me, "ghost_walk", false, function()
				H.cast_order(me, "ghost_walk", me, Entity.GetAbsOrigin(me), nil)
				state.ghost_cast_at = GameRules.GetGameTime()
				if ui.self_ghost_wex:Get() and (state.orb_lv and state.orb_lv.W or 0) > 0 then
					local w_ab = NPC.GetAbility(me, K.ORBS.W)
					if w_ab then
						for _ = 1, 3 do Ability.CastNoTarget(w_ab, false, false, false, "ivp_gw") end
					end
				end
			end)
		end
		return
	end
	if ui.bind_self_alacrity:IsPressed() then
		state.farm_toggle_on = false
		state.farm_run = nil
		local ok = H.can_cast_action(me, "alacrity", true)
		if ok then
			H.queue_invoke(me, "alacrity", false, function()
				H.cast_order(me, "alacrity", me, Entity.GetAbsOrigin(me), nil)
			end)
		end
		return
	end
	for _, id in ipairs(K.BIND_SPELLS) do
		if ui.spell_binds[id]:IsPressed() then
			state.farm_toggle_on = false
			state.farm_run = nil
			if id == "cataclysm" and not H.has_scepter(me) then
				return
			end
			local mode_ctl = ui.spell_bind_modes[id]
			local mode = mode_ctl and mode_ctl:Get() or 0
			local quick = (mode == 1) or (mode == 0 and ui.spell_bind_quick:Get())
			local cpos = Input.GetWorldCursorPos()
			local inv_id = (id == "cataclysm") and "sun_strike" or id
			H.queue_invoke(me, inv_id, ui.precast_d:Get(), function()
				if not quick then return end
				local ok, ent, def = H.can_cast_action(me, id, false)
				if not ok or not ent then return end
				local tgt = nil
				if def.target == "enemy" then
					tgt = Input.GetNearestHeroToCursor(Entity.GetTeamNum(me), Enum.TeamType.TEAM_ENEMY)
					if not H.is_target_eligible(tgt, me) then return end
				elseif def.target == "self" or def.target == "cataclysm" then
					tgt = me
				end
				if id == "ice_wall" and H.has_quas_scepter(me) then
					local near_enemy = nil
					if cpos then
						local cand = Input.GetNearestHeroToCursor(Entity.GetTeamNum(me), Enum.TeamType.TEAM_ENEMY)
						if cand and H.is_target_eligible(cand, me) then
							local cp_e = Entity.GetAbsOrigin(cand)
							if cp_e and H.dist2d(cpos, cp_e) <= 400 then
								near_enemy = cand
							end
						end
					end
					local iw_locked = nil
					if not near_enemy then
						iw_locked = cpos or Entity.GetAbsOrigin(me)
					end
					local iw_pos, iw_vec = H.aim_for_action(me, "ice_wall", near_enemy, iw_locked, GameRules.GetGameTime())
					H.cast_order(me, "ice_wall", near_enemy, iw_pos or cpos or Entity.GetAbsOrigin(me), iw_vec)
					return
				end
				if id == "ice_wall" and not H.has_quas_scepter(me) and ui.sb_wall_angled:Get() and cpos then
					if not H.ice_wall_hits_now(me, cpos, false) then
						state.quick_wall = { pos = H.copy_vec(cpos), expire_at = GameRules.GetGameTime() + 0.70 }
						return
					end
				end
				H.cast_order(me, id, tgt, cpos or Entity.GetAbsOrigin(me), nil)
			end)
			return
		end
	end
end

function H.ensure_render()
	if not R.font_b then
		R.font_b = Render.LoadFont("Inter", Enum.FontCreate.FONTFLAG_ANTIALIAS, Enum.FontWeight.BOLD)
		R.font_n = Render.LoadFont("Inter", Enum.FontCreate.FONTFLAG_ANTIALIAS, Enum.FontWeight.NORMAL)
	end
	if not R.ss_ring_20 then
		local r20 = {}
		for k = 0, 20 do
			local ang = (k / 20) * (math.pi * 2)
			r20[k] = { c = math.cos(ang), s = math.sin(ang) }
		end
		R.ss_ring_20 = r20
	end
	if not R.ss_ring_12 then
		local r12 = {}
		for k = 0, 11 do
			local a1 = (k / 12) * (math.pi * 2)
			local a2 = ((k + 0.52) / 12) * (math.pi * 2)
			r12[k] = { c1 = math.cos(a1), s1 = math.sin(a1), c2 = math.cos(a2), s2 = math.sin(a2) }
		end
		R.ss_ring_12 = r12
	end
	if not R.ab_to_spell then
		local map = {}
		for id, def in pairs(K.SPELLS) do
			if id ~= "cataclysm" and def.ability then
				map[def.ability] = id
			end
		end
		R.ab_to_spell = map
	end
end

function H.img(path)
	if not path then return nil end
	local h = R.imgs[path]
	if h == nil then
		h = Render.LoadImage(path)
		R.imgs[path] = h
	end
	return h
end

function H.text_size(font, sz, txt)
	local k = (font == R.font_b and "b:" or "n:") .. tostring(sz) .. ":" .. tostring(txt)
	local v = R.tsz_cache[k]
	if v then return v end
	if R.tsz_count > 512 then
		R.tsz_cache = {}
		R.tsz_count = 0
	end
	v = Render.TextSize(font, sz, txt)
	R.tsz_cache[k] = v
	R.tsz_count = R.tsz_count + 1
	return v
end

function H.draw_action_icon(aid, x, y, sz, rounding, gray, alpha)
	local col = Color(255, 255, 255, alpha or 255)
	local gs = gray or 0
	local rnd = rounding or 0
	local pair = K.PAIRED_ITEMS and K.PAIRED_ITEMS[aid]
	if pair then
		local ihl = H.img(pair.left_icon)
		local ihr = H.img(pair.right_icon)
		local hw = math.floor(sz * 0.5)
		local rw = sz - hw
		if ihl then
			Render.Image(ihl, Vec2(x, y), Vec2(hw, sz), col, rnd, Enum.DrawFlags.RoundCornersLeft, Vec2(0, 0), Vec2(0.5, 1), gs)
		end
		if ihr then
			Render.Image(ihr, Vec2(x + hw, y), Vec2(rw, sz), col, rnd, Enum.DrawFlags.RoundCornersRight, Vec2(0.5, 0), Vec2(1, 1), gs)
		end
		Render.FilledRect(Vec2(x + hw, y + 1), Vec2(x + hw + 1, y + sz - 1), Color(16, 18, 22, math.min(220, alpha or 255)))
		return ihl ~= nil or ihr ~= nil
	end
	local ih = H.img(H.action_icon(aid))
	if ih then
		if aid == "cataclysm" then
			local is_imm = ui.icon_style and ui.icon_style:Get() == 1
			if is_imm then
				local hw = math.floor(sz * 0.5)
				local rw = sz - hw
				Render.Image(ih, Vec2(x, y), Vec2(hw, sz), col, rnd, Enum.DrawFlags.RoundCornersLeft, Vec2(0.18, 0), Vec2(0.82, 1), gs)
				Render.Image(ih, Vec2(x + hw, y), Vec2(rw, sz), col, rnd, Enum.DrawFlags.RoundCornersRight, Vec2(0.18, 0), Vec2(0.82, 1), gs)
				Render.FilledRect(Vec2(x + hw, y + 1), Vec2(x + hw + 1, y + sz - 1), Color(16, 18, 22, math.min(220, alpha or 255)))
			else
				Render.Image(ih, Vec2(x, y), Vec2(sz, sz), col, rnd, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), gs)
			end
			if sz >= 18 and R.font_b then
				local bsz = math.max(9, math.floor(sz * 0.34))
				local ts = H.text_size(R.font_b, bsz, "2x")
				local bx1 = x + sz - math.floor(ts.x + 5)
				local by1 = y + sz - math.floor(ts.y + 3)
				local alp = alpha or 255
				Render.FilledRect(Vec2(bx1, by1), Vec2(x + sz - 1, y + sz - 1), Color(18, 12, 8, math.min(215, alp)), 3, Enum.DrawFlags.RoundCornersAll)
				Render.Text(R.font_b, bsz, "2x", Vec2(bx1 + 2, by1 + 1), Color(255, 206, 92, alp))
			end
			return true
		end
		Render.Image(ih, Vec2(x, y), Vec2(sz, sz), col, rnd, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), gs)
		return true
	end
	return false
end

function H.primary_color()
	if Menu and Menu.Style then
		local c = Menu.Style("primary")
		if c then return c end
	end
	return Color(255, 78, 165, 255)
end

function H.register_hit(x, y, w, h, kind, payload)
	R.hitboxes[#R.hitboxes + 1] = { x = x, y = y, w = w, h = h, kind = kind, payload = payload }
end

function H.is_my_hero_hud_active(me)
	if not me then return false end
	local pl = Players.GetLocal()
	if not pl then return false end
	local sel = Player.GetSelectedUnits(pl)
	if type(sel) ~= "table" or #sel == 0 or sel[1] ~= me then
		return false
	end
	if Player.GetTeamPlayer then
		R.team_player_buf = R.team_player_buf or {}
		local tp = Player.GetTeamPlayer(pl, R.team_player_buf)
		if tp and tp.override_selection_entity and Entity.IsNPC(tp.override_selection_entity) and tp.override_selection_entity ~= me then
			return false
		end
	end
	if R.lower_hud_panel and R.lower_hud_panel:IsValid() and not R.lower_hud_panel:IsVisible() then
		return false
	end
	return true
end

function H.refresh_inv_rects(scr, now)
	local has_inv = next(R.inv_rects) ~= nil
	local ttl = has_inv and 2.5 or 0.65
	if (now >= (R.inv_rects_at or 0)) and (now - (R.inv_rects_at or 0) < ttl) and R.inv_rects_w == scr.x then return end
	R.inv_rects_at = now
	R.inv_rects_w = scr.x
	R.inv_rects = {}
	R.inv_panels = {}
	local hud = Panorama.GetPanelByPath({ "DotaHud", "Hud", "HUDElements", "lower_hud" })
	R.lower_hud_panel = hud
	for slot = 0, 5 do
		local name = "inventory_slot_" .. slot
		local p = hud and hud:FindChildTraverse(name) or Panorama.GetPanelByName(name, false)
		if p and p:IsValid() and p:IsVisible() then
			local b = p:GetBounds()
			if b and b.w and b.w > 12 and b.h > 12 and b.x >= 0 and b.x < scr.x and b.y >= 0 and b.y < scr.y then
				R.inv_rects[slot] = { x = b.x, y = b.y, w = b.w, h = b.h }
				R.inv_panels[slot] = p
			end
		end
	end
end

function H.draw_inventory_badges(me, scr, now)
	if not ui.inv_item_badges:Get() or Menu.Opened() then return end
	if not H.is_my_hero_hud_active(me) then return end
	H.refresh_inv_rects(scr, now)
	local need_cache = (not R.inv_badge_cache_at) or R.inv_badge_cache_at < 0 or (now - R.inv_badge_cache_at) >= 0.08 or now < R.inv_badge_cache_at
	if need_cache then
		R.inv_badge_cache_at = now
		local nc = {}
		for slot = 0, 5 do
			local it = NPC.GetItemByIndex(me, slot)
			if it then
				local info = K.HUD_ITEM_MAP[Ability.GetName(it)]
				if info then
					nc[slot] = { info = info, on = H.is_hud_item_enabled(info.id, info.kind) }
				end
			end
		end
		R.inv_badge_cache = nc
	end
	if not R.inv_badge_cache or next(R.inv_badge_cache) == nil then return end
	local accent = H.primary_color()
	local fsz = math.max(10, math.floor(scr.y / 96))
	local on_lbl = L("ivp_badge_on")
	local off_lbl = L("ivp_badge_off")
	local bw_fixed = math.max(28, math.floor(math.max(H.text_size(R.font_b, fsz, on_lbl).x, H.text_size(R.font_b, fsz, off_lbl).x) + 8))
	local ctrl_req = ui.inv_ctrl_toggle:Get()
	local ctrl_down = ctrl_req and H.is_ctrl_down()
	local alt_down = (not ctrl_req) and ui.inv_hotkey_toggle:Get() and Input.IsKeyDown(Enum.ButtonCode.KEY_LALT)
	for slot = 0, 5 do
		local b = R.inv_rects[slot]
		local entry = R.inv_badge_cache[slot]
		local sp = R.inv_panels and R.inv_panels[slot]
		local sp_vis = (not sp) or (not sp:IsValid()) or sp:IsVisible()
		if b and entry and sp_vis then
			local info = entry.info
			local on = entry.on
			local lbl = on and on_lbl or off_lbl
			local tsz = H.text_size(R.font_b, fsz, lbl)
			local bw = bw_fixed
			local bh = math.max(14, math.floor(tsz.y + 3))
			local bx = math.floor(b.x + b.w - bw - 1)
			local by = math.floor(b.y + 1)
			local hov = ctrl_req and (ctrl_down and Input.IsCursorInRect(b.x, b.y, b.w, b.h)) or ((not ctrl_req) and Input.IsCursorInRect(bx - 2, by - 2, bw + 4, bh + 4))
			Render.FilledRect(Vec2(bx, by), Vec2(bx + bw, by + bh), Color(10, 12, 16, 230), 3, Enum.DrawFlags.RoundCornersAll)
			if hov then
				Render.Rect(Vec2(bx, by), Vec2(bx + bw, by + bh), accent, 3, Enum.DrawFlags.RoundCornersAll, 1)
			end
			local tc = on and accent or Color(235, 235, 240, 235)
			Render.Text(R.font_b, fsz, lbl, Vec2(bx + (bw - tsz.x) * 0.5, by + (bh - tsz.y) * 0.5), tc)
			if ctrl_req then
				if ctrl_down then
					H.register_hit(b.x, b.y, b.w, b.h, "toggle_inv_item", { id = info.id, kind = info.kind })
				end
			elseif alt_down then
				H.register_hit(b.x, b.y, b.w, b.h, "toggle_inv_item", { id = info.id, kind = info.kind })
			else
				H.register_hit(bx - 2, by - 2, bw + 4, bh + 4, "toggle_inv_item", { id = info.id, kind = info.kind })
			end
		end
	end
end

function H.draw_ability_indicator(me)
	if not ui.hud_ability_ind:Get() then return end
	if ui.hide_under_menu:Get() and Menu.Opened() then return end
	if ui.hud_ind_only_combo:Get() then
		local in_use = ui.combo_key:IsDown() or ui.cursor_key:IsDown() or (ui.precast_mode:Get() == 1 and ui.precast_key:IsDown()) or state.invoke_q ~= nil
		if not in_use then return end
	end
	local d_name = state.d_name
	local f_name = state.f_name
	if not d_name and not f_name then
		d_name, f_name = H.slot_names(me)
	end
	local map = R.ab_to_spell
	local d_id = (map and d_name) and map[d_name] or nil
	local f_id = (map and f_name) and map[f_name] or nil
	local q_id = (ui.hud_ind_show_queue:Get() and state.invoke_q) and state.invoke_q.spell_id or nil
	if not d_id and not f_id and not q_id then return end
	local mp = Entity.GetAbsOrigin(me)
	if R.me_hbo_ent ~= me then
		local raw_hbo = (NPC.GetHealthBarOffset and NPC.GetHealthBarOffset(me, true)) or 210
		R.me_hbo = H.clamp(tonumber(raw_hbo) or 210, 140, 360)
		R.me_hbo_ent = me
	end
	local hbo = R.me_hbo or 210
	local sp, vis = Render.WorldToScreen(Vector(mp.x, mp.y, mp.z + hbo))
	if not vis or not sp then return end
	local sc = (ui.hud_ind_scale:Get() or 100) / 100
	local sz = math.max(12, math.floor(20 * sc + 0.5))
	local gap = math.max(2, math.floor(3 * sc + 0.5))
	local pad_x = math.max(3, math.floor(4 * sc + 0.5))
	local pad_y = math.max(2, math.floor(3 * sc + 0.5))
	local rad = math.max(3, math.floor(5 * sc + 0.5))
	local irad = math.max(2, math.floor(3 * sc + 0.5))
	local am = (ui.hud_ind_alpha:Get() or 100) / 100
	local cnt = (d_id and 1 or 0) + (f_id and 1 or 0) + (q_id and 1 or 0)
	local total_w = cnt * sz + math.max(0, cnt - 1) * gap + pad_x * 2
	local box_h = sz + pad_y * 2
	local sx = math.floor(sp.x - total_w * 0.5)
	local sy = math.floor(sp.y + (ui.hud_ind_offset_y:Get() or -72))
	Render.FilledRect(Vec2(sx, sy), Vec2(sx + total_w, sy + box_h), Color(14, 16, 18, math.floor(205 * am + 0.5)), rad, Enum.DrawFlags.RoundCornersAll)
	Render.Rect(Vec2(sx, sy), Vec2(sx + total_w, sy + box_h), Color(255, 255, 255, math.floor(42 * am + 0.5)), rad, Enum.DrawFlags.RoundCornersAll, 1)
	local cx = sx + pad_x
	local icon_a = math.floor(255 * am + 0.5)
	for _, sid in ipairs({ d_id, f_id }) do
		if sid then
			local ih = H.img(H.spell_icon(sid))
			if ih then
				Render.Image(ih, Vec2(cx, sy + pad_y), Vec2(sz, sz), Color(255, 255, 255, icon_a), irad, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), 0)
			end
			cx = cx + sz + gap
		end
	end
	if q_id then
		local ih = H.img(H.spell_icon(q_id))
		if ih then
			Render.Image(ih, Vec2(cx, sy + pad_y), Vec2(sz, sz), Color(255, 220, 120, icon_a), irad, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), 0)
			Render.Rect(Vec2(cx, sy + pad_y), Vec2(cx + sz, sy + pad_y + sz), Color(255, 200, 80, math.floor(240 * am + 0.5)), irad, Enum.DrawFlags.RoundCornersAll, 1.5)
		end
	end
end

function H.draw_spell_bar(me, scr, now)
	if not ui.cd_panel:Get() then return end
	if ui.hide_under_menu:Get() and Menu.Opened() then return end
	local sc = ui.cd_scale:Get() / 100
	local sz = math.floor(32 * sc)
	local gap = math.floor(4 * sc)
	local pad = math.floor(6 * sc)
	local style = ui.cd_style:Get()
	local round_bg = (style == 0 and 2) or (style == 1 and 8) or 6
	local round_icon = (style == 0 and 0) or (style == 1 and 12) or 5
	local ext = ui.cd_format:Get() == 1
	local extra_h = ext and math.floor(11 * sc) or 0
	local levels = state.orb_lv or H.orb_levels(me)
	local only_cd = ui.cd_filter:Get() == 1
	local d_nm, f_nm = state.d_name, state.f_name

	local cur_now = now or GameRules.GetGameTime()
	local need_cd_refresh = (R.bar_ab_me ~= me) or (not R.bar_cd_cache_at) or R.bar_cd_cache_at < 0 or (cur_now - R.bar_cd_cache_at) >= 0.05 or cur_now < R.bar_cd_cache_at
	if R.bar_ab_me ~= me then
		R.bar_ab = {}
		R.bar_ab_me = me
		R.bar_cd_cache = {}
	end
	if need_cd_refresh then
		R.bar_cd_cache_at = cur_now
		for _, id in ipairs(K.BAR_SPELLS) do
			local def = K.SPELLS[id]
			local ab = R.bar_ab[def.ability]
			if not ab then
				ab = NPC.GetAbility(me, def.ability)
				if ab then R.bar_ab[def.ability] = ab end
			end
			R.bar_cd_cache[id] = ab and Ability.GetCooldown(ab) or 0
		end
	end
	local visible_spells = {}
	local visible_cds = {}
	for _, id in ipairs(K.BAR_SPELLS) do
		local cd = R.bar_cd_cache[id] or 0
		if not only_cd or cd > 0.05 then
			local idx_v = #visible_spells + 1
			visible_spells[idx_v] = id
			visible_cds[idx_v] = cd
		end
	end
	if #visible_spells == 0 then return end

	local orient = ui.cd_orient:Get()
	local cols = (orient == 0 and #visible_spells) or (orient == 1 and 1) or math.min(5, #visible_spells)
	local rows = math.ceil(#visible_spells / math.max(1, cols))
	local cell_h = sz + extra_h
	local w = pad * 2 + cols * sz + (cols - 1) * gap
	local h = pad * 2 + rows * cell_h + (rows - 1) * gap
	if not state.cd_pos then
		state.cd_pos = { x = math.floor((scr.x - w) * 0.5), y = math.floor(scr.y - h - 185) }
	end
	local px = H.clamp(math.floor(state.cd_pos.x), 8, math.max(8, scr.x - w - 8))
	local py = H.clamp(math.floor(state.cd_pos.y), 8, math.max(8, scr.y - h - 8))
	Render.FilledRect(Vec2(px, py), Vec2(px + w, py + h), Color(12, 14, 18, 222), round_bg, Enum.DrawFlags.RoundCornersAll)
	Render.FilledRect(Vec2(px + 2, py + 1), Vec2(px + w - 2, py + 2), Color(255, 255, 255, 16))
	Render.Rect(Vec2(px, py), Vec2(px + w, py + h), Color(255, 255, 255, 32), round_bg, Enum.DrawFlags.RoundCornersAll, 1)
	if (not ui.panels_ctrl_drag:Get()) or H.is_ctrl_down() then
		H.register_hit(px, py, w, h, "drag_cd", { ox = px, oy = py })
	end

	local cd_fsz = math.floor(11 * sc)
	local sub_fsz = math.floor(9 * sc)
	for i, id in ipairs(visible_spells) do
		local def = K.SPELLS[id]
		local c = (i - 1) % cols
		local r = math.floor((i - 1) / cols)
		local ix = px + pad + c * (sz + gap)
		local iy = py + pad + r * (cell_h + gap)
		local learned = H.recipe_learned(def.recipe, levels)
		local inv_slot = (d_nm == def.ability and 3) or (f_nm == def.ability and 4) or nil
		local inv = learned and (inv_slot ~= nil)
		local queuing = state.invoke_q and state.invoke_q.spell_id == id
		local cd = visible_cds[i] or 0
		local ih = H.img(H.spell_icon(id))
		local hov = Input.IsCursorInRect(ix, iy, sz, sz)
		if ih then
			Render.Image(ih, Vec2(ix, iy), Vec2(sz, sz), Color(255, 255, 255, learned and 255 or 130), round_icon, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), learned and 0.0 or 1.0)
		end
		if queuing then
			Render.Rect(Vec2(ix, iy), Vec2(ix + sz, iy + sz), Color(255, 205, 80, 240), round_icon, Enum.DrawFlags.RoundCornersAll, 1.5)
		elseif inv then
			Render.Rect(Vec2(ix, iy), Vec2(ix + sz, iy + sz), Color(111, 214, 111, 225), round_icon, Enum.DrawFlags.RoundCornersAll, 1.5)
		elseif hov then
			Render.Rect(Vec2(ix, iy), Vec2(ix + sz, iy + sz), Color(255, 255, 255, 165), round_icon, Enum.DrawFlags.RoundCornersAll, 1)
		end
		if learned and cd > 0.05 and ui.cd_show_cd:Get() then
			Render.FilledRect(Vec2(ix, iy), Vec2(ix + sz, iy + sz), Color(0, 0, 0, 155), round_icon, Enum.DrawFlags.RoundCornersAll)
			local txt = cd >= 10 and string.format("%d", math.ceil(cd)) or string.format("%.1f", cd)
			local tsz = H.text_size(R.font_b, cd_fsz, txt)
			Render.Text(R.font_b, cd_fsz, txt, Vec2(ix + (sz - tsz.x) * 0.5, iy + (sz - tsz.y) * 0.5), Color(240, 240, 242, 255))
		end
		if ext then
			local sub = inv and (inv_slot == 3 and "D" or "F") or (K.RECIPE_STR[id] or "")
			local ssz = H.text_size(R.font_n, sub_fsz, sub)
			local sc_col = inv and Color(111, 214, 111, 255) or Color(168, 174, 184, 230)
			Render.Text(R.font_n, sub_fsz, sub, Vec2(ix + (sz - ssz.x) * 0.5, iy + sz + math.floor(1 * sc)), sc_col)
		end
		if ui.cd_click_invoke:Get() and learned then
			H.register_hit(ix, iy, sz, sz, "invoke_spell", id)
		end
	end
end

function H.draw_combo_bar(me, scr)
	if not ui.combo_bar:Get() then
		R.bar_rect = nil
		return
	end
	if ui.hide_under_menu:Get() and Menu.Opened() then
		R.bar_rect = nil
		return
	end
	local sc = ui.combo_bar_scale:Get() / 100
	local count = ui.slot_count:Get()
	local btn_w = math.floor(24 * sc)
	local btn_h = math.floor(24 * sc)
	local gap = math.floor(4 * sc)
	local pad = math.floor(6 * sc)
	local status_h = ui.combo_bar_status:Get() and math.floor(18 * sc) or 0
	local sl_cur = state.active_slot > 0 and state.slots[state.active_slot] or nil
	local show_prev = ui.combo_bar_preview:Get() and sl_cur and sl_cur.actions and #sl_cur.actions > 0
	local prev_h = show_prev and math.floor(20 * sc) or 0
	local w = pad * 2 + (count + 2) * btn_w + (count + 1) * gap
	local h = pad * 2 + btn_h + status_h + prev_h
	if not state.bar_pos then
		state.bar_pos = { x = 36, y = 240 }
	end
	local px = H.clamp(math.floor(state.bar_pos.x), 8, math.max(8, scr.x - w - 8))
	local py = H.clamp(math.floor(state.bar_pos.y), 8, math.max(8, scr.y - h - 8))
	R.bar_rect = { x = px, y = py, w = w, h = h }
	Render.FilledRect(Vec2(px, py), Vec2(px + w, py + h), Color(12, 14, 18, 222), 8, Enum.DrawFlags.RoundCornersAll)
	Render.FilledRect(Vec2(px + 2, py + 1), Vec2(px + w - 2, py + 2), Color(255, 255, 255, 16))
	Render.Rect(Vec2(px, py), Vec2(px + w, py + h), Color(255, 255, 255, 32), 8, Enum.DrawFlags.RoundCornersAll, 1)
	if (not ui.panels_ctrl_drag:Get()) or H.is_ctrl_down() then
		H.register_hit(px, py, w, h, "drag_bar", { ox = px, oy = py })
	end

	local fsz = math.floor(12 * sc)
	for idx = 0, count do
		local bx = px + pad + idx * (btn_w + gap)
		local by = py + pad
		local active = state.active_slot == idx
		local bg = active and Color(111, 214, 111, 75) or Color(255, 255, 255, 18)
		Render.FilledRect(Vec2(bx, by), Vec2(bx + btn_w, by + btn_h), bg, 5, Enum.DrawFlags.RoundCornersAll)
		Render.Rect(Vec2(bx, by), Vec2(bx + btn_w, by + btn_h), active and Color(111, 214, 111, 220) or Color(255, 255, 255, 32), 5, Enum.DrawFlags.RoundCornersAll, 1)
		local lbl = idx == 0 and "D" or tostring(idx)
		local tsz = H.text_size(R.font_b, fsz, lbl)
		Render.Text(R.font_b, fsz, lbl, Vec2(bx + (btn_w - tsz.x) * 0.5, by + (btn_h - tsz.y) * 0.5), Color(240, 240, 242, 255))
		H.register_hit(bx, by, btn_w, btn_h, "select_slot", idx)
	end

	local ex = px + pad + (count + 1) * (btn_w + gap)
	local ey = py + pad
	local e_bg = state.builder_open and Color(102, 181, 255, 80) or Color(255, 255, 255, 18)
	Render.FilledRect(Vec2(ex, ey), Vec2(ex + btn_w, ey + btn_h), e_bg, 5, Enum.DrawFlags.RoundCornersAll)
	local elbl = "+"
	local esz = H.text_size(R.font_b, fsz, elbl)
	Render.Text(R.font_b, fsz, elbl, Vec2(ex + (btn_w - esz.x) * 0.5, ey + (btn_h - esz.y) * 0.5), Color(240, 240, 242, 255))
	H.register_hit(ex, ey, btn_w, btn_h, "toggle_builder", true)

	local cur_y = py + pad + btn_h
	local v_txt = K.VERSION
	local v_fsz = math.max(9, math.floor(10 * sc))
	local vsz = H.text_size(R.font_n, v_fsz, v_txt)
	local v_drawn = false
	if status_h > 0 then
		local sn = state.active_slot == 0 and L("ivp_hud_dyn") or (L("ivp_hud_slot") .. " " .. state.active_slot)
		local mode_txt = ""
		if sl_cur then
			local si_tag = (sl_cur.smart_items ~= false) and L("ivp_hud_smart_items_on") or L("ivp_hud_smart_items_off")
			mode_txt = " | " .. (sl_cur.timed and L("ivp_hud_timed") or L("ivp_hud_strict")) .. " | " .. si_tag
		end
		local det = state.status_detail ~= "" and (": " .. state.status_detail) or ""
		local st_line = sn .. mode_txt .. " | " .. L(state.status_key) .. det
		Render.PushClip(Vec2(px + pad, cur_y), Vec2(px + w - pad - vsz.x - math.floor(6 * sc), cur_y + status_h), false)
		Render.Text(R.font_n, math.floor(11 * sc), st_line, Vec2(px + pad, cur_y + math.floor(3 * sc)), Color(180, 184, 190, 255))
		Render.PopClip()
		Render.Text(R.font_n, v_fsz, v_txt, Vec2(px + w - pad - vsz.x, cur_y + math.floor(3 * sc)), Color(150, 155, 165, 130))
		v_drawn = true
		cur_y = cur_y + status_h
	end
	if show_prev then
		local psz = math.floor(16 * sc)
		local pgap = math.floor(3 * sc)
		local prev_r = (not v_drawn) and (px + w - pad - vsz.x - math.floor(6 * sc)) or (px + w - pad)
		Render.PushClip(Vec2(px + pad, cur_y), Vec2(prev_r, cur_y + prev_h), false)
		for i, aid in ipairs(sl_cur.actions) do
			local ix = px + pad + (i - 1) * (psz + pgap)
			local iy = cur_y + math.floor(2 * sc)
			if H.draw_action_icon(aid, ix, iy, psz, 3, 0, 255) then
				local cur_step = state.wave and not state.wave.dynamic and state.wave.idx == i
				if cur_step then
					Render.Rect(Vec2(ix, iy), Vec2(ix + psz, iy + psz), Color(111, 214, 111, 235), 3, Enum.DrawFlags.RoundCornersAll, 1.5)
				end
			end
		end
		Render.PopClip()
		if not v_drawn then
			Render.Text(R.font_n, v_fsz, v_txt, Vec2(px + w - pad - vsz.x, cur_y + math.floor((prev_h - vsz.y) * 0.5)), Color(150, 155, 165, 130))
		end
	end
end

function H.draw_switch_toast(scr)
	local st = state.switch_toast
	if not st or not ui.switch_enable:Get() or not ui.switch_toast:Get() then
		state.switch_toast = nil
		return
	end
	local clk = os.clock()
	if clk >= (st.expire_at or 0) then
		state.switch_toast = nil
		return
	end
	local alpha = H.clamp((st.expire_at - clk) / 0.25, 0, 1)
	local a_bg = math.floor(210 * alpha)
	local a_fg = math.floor(255 * alpha)
	local a_bd = math.floor(215 * alpha)
	local pad = 7
	local isz = 16
	local igap = 3
	local sl = (st.slot > 0) and state.slots[st.slot] or nil
	local acts = (sl and sl.actions) or {}
	local show_n = math.min(#acts, 6)
	local lbl = st.slot == 0 and ("[D] " .. L("ivp_hud_dyn")) or (show_n > 0 and ("[" .. st.slot .. "]") or ("[" .. st.slot .. "] " .. L("ivp_hud_slot") .. " " .. st.slot))
	local tsz = H.text_size(R.font_b, 12, lbl)
	local icons_w = show_n > 0 and (6 + show_n * isz + (show_n - 1) * igap) or 0
	local tw = pad * 2 + tsz.x + icons_w
	local th = math.max(24, math.ceil(tsz.y) + 10)
	local mx, my = Input.GetCursorPos()
	local tx = H.clamp(math.floor(mx + 16), 8, math.max(8, scr.x - tw - 8))
	local ty = H.clamp(math.floor(my + 18), 8, math.max(8, scr.y - th - 8))
	Render.FilledRect(Vec2(tx, ty), Vec2(tx + tw, ty + th), Color(14, 16, 18, a_bg), 6, Enum.DrawFlags.RoundCornersAll)
	Render.Rect(Vec2(tx, ty), Vec2(tx + tw, ty + th), Color(111, 214, 111, a_bd), 6, Enum.DrawFlags.RoundCornersAll, 1)
	Render.Text(R.font_b, 12, lbl, Vec2(tx + pad, ty + (th - tsz.y) * 0.5), Color(240, 244, 240, a_fg))
	if show_n > 0 then
		local x0 = tx + pad + tsz.x + 6
		local iy = ty + math.floor((th - isz) * 0.5)
		for i = 1, show_n do
			H.draw_action_icon(acts[i], x0 + (i - 1) * (isz + igap), iy, isz, 3, 0, a_fg)
		end
	end
end

function H.queue_drop_target(bq, mx, from_idx)
	local step = bq.qsz + bq.gap
	local gap_idx = H.clamp(math.floor((mx - bq.x0 + step * 0.5) / step), 0, bq.count)
	local to_idx = (gap_idx >= from_idx) and gap_idx or (gap_idx + 1)
	return gap_idx, H.clamp(to_idx, 1, bq.count)
end

function H.finish_drag(mx, my)
	local dq = R.drag
	if not dq then return false end
	R.drag = nil
	if dq.kind == "reorder_queue" then
		local sl = state.slots[dq.slot]
		local bq = R.builder_queue
		if sl and sl.actions and bq and bq.slot == dq.slot and bq.count == #sl.actions and bq.count > 0 then
			if dq.from_idx >= 1 and dq.from_idx <= #sl.actions then
				local q_mid_y = bq.y0 + bq.qh * 0.5
				if math.abs(my - q_mid_y) <= math.max(90, bq.qh * 2.6) then
					local _, to_idx = H.queue_drop_target(bq, mx, dq.from_idx)
					if to_idx ~= dq.from_idx then
						local test, valid = H.build_reordered_actions(sl.actions, dq.from_idx, to_idx)
						if valid then
							sl.actions = test
							state.slots_customized = true
							H.save_store()
						end
					end
				end
			end
		end
		return true
	else
		local dx = mx - dq.sx
		local dy = my - dq.sy
		if dq.kind == "drag_cd" then
			state.cd_pos = { x = dq.ox + dx, y = dq.oy + dy }
		elseif dq.kind == "drag_bar" then
			state.bar_pos = { x = dq.ox + dx, y = dq.oy + dy }
		elseif dq.kind == "drag_builder" then
			state.builder_pos = { x = dq.ox + dx, y = dq.oy + dy }
		end
		H.save_store()
		return true
	end
end

function H.draw_builder(me, scr)
	if not state.builder_open then
		R.builder_rect = nil
		R.builder_queue = nil
		return
	end
	local sc = ui.builder_scale:Get() / 100
	local count = ui.slot_count:Get()
	if state.builder_slot > count then
		state.builder_slot = count
	end
	local pad = math.floor(10 * sc)
	local gap = math.floor(5 * sc)
	local isz = math.floor(32 * sc)
	local cols = 10
	local tw = math.floor(24 * sc)
	local th = math.floor(22 * sc)
	local tab_gap = math.floor(3 * sc)
	local w = math.max(math.floor(452 * sc), pad * 2 + cols * isz + (cols - 1) * gap, pad * 2 + (count + 1) * tw + count * tab_gap)
	local h = math.floor(355 * sc)
	if not state.builder_pos then
		state.builder_pos = { x = math.floor((scr.x - w) * 0.5), y = math.floor((scr.y - h) * 0.4) }
	end
	local px = H.clamp(math.floor(state.builder_pos.x), 8, math.max(8, scr.x - w - 8))
	local py = H.clamp(math.floor(state.builder_pos.y), 8, math.max(8, scr.y - h - 8))
	R.builder_rect = { x = px, y = py, w = w, h = h }
	Render.FilledRect(Vec2(px, py), Vec2(px + w, py + h), Color(12, 14, 18, 236), 10, Enum.DrawFlags.RoundCornersAll)
	Render.FilledRect(Vec2(px + 2, py + 1), Vec2(px + w - 2, py + 2), Color(255, 255, 255, 18))
	Render.Rect(Vec2(px, py), Vec2(px + w, py + h), Color(255, 255, 255, 36), 10, Enum.DrawFlags.RoundCornersAll, 1)

	local header_h = math.floor(28 * sc)
	if (not ui.panels_ctrl_drag:Get()) or H.is_ctrl_down() then
		H.register_hit(px, py, w - math.floor(28 * sc), header_h, "drag_builder", { ox = px, oy = py })
	end
	Render.Text(R.font_b, math.floor(13 * sc), L("ivp_hud_builder_title"), Vec2(px + pad, py + math.floor(7 * sc)), Color(240, 240, 242, 255))
	local cx = px + w - pad - math.floor(18 * sc)
	local cy = py + math.floor(5 * sc)
	local v_fsz = math.max(9, math.floor(10 * sc))
	local vsz = H.text_size(R.font_n, v_fsz, K.VERSION)
	Render.Text(R.font_n, v_fsz, K.VERSION, Vec2(cx - math.floor(8 * sc) - vsz.x, py + math.floor(8 * sc)), Color(150, 155, 165, 155))
	Render.FilledRect(Vec2(cx, cy), Vec2(cx + math.floor(18 * sc), cy + math.floor(18 * sc)), Color(232, 98, 90, 90), 4, Enum.DrawFlags.RoundCornersAll)
	Render.Text(R.font_b, math.floor(11 * sc), "X", Vec2(cx + math.floor(5 * sc), cy + math.floor(2 * sc)), Color(240, 240, 242, 255))
	H.register_hit(cx, cy, math.floor(18 * sc), math.floor(18 * sc), "toggle_builder", false)

	local y = py + header_h + math.floor(4 * sc)
	for i = 0, count do
		local tx = px + pad + i * (tw + tab_gap)
		local sel = state.builder_slot == i
		local is_dyn = (i == 0)
		local t_bg = is_dyn and (sel and Color(225, 92, 62, 105) or Color(225, 92, 62, 28)) or (sel and Color(111, 214, 111, 80) or Color(255, 255, 255, 18))
		local t_bdr = is_dyn and (sel and Color(245, 118, 76, 240) or Color(235, 110, 72, 100)) or (sel and Color(111, 214, 111, 230) or Color(255, 255, 255, 30))
		Render.FilledRect(Vec2(tx, y), Vec2(tx + tw, y + th), t_bg, 5, Enum.DrawFlags.RoundCornersAll)
		Render.Rect(Vec2(tx, y), Vec2(tx + tw, y + th), t_bdr, 5, Enum.DrawFlags.RoundCornersAll, 1)
		local lbl = is_dyn and "D" or tostring(i)
		local ls = H.text_size(R.font_b, math.floor(11 * sc), lbl)
		Render.Text(R.font_b, math.floor(11 * sc), lbl, Vec2(tx + (tw - ls.x) * 0.5, y + (th - ls.y) * 0.5), Color(240, 240, 242, 255))
		H.register_hit(tx, y, tw, th, "builder_tab", i)
	end

	y = y + th + math.floor(8 * sc)
	if state.builder_slot == 0 then
		R.builder_queue = nil
		local on_cnt = 0
		for _, entry in ipairs(K.DYN_SPELLS) do
			if ui.dyn_spells:Get(entry.label) then
				on_cnt = on_cnt + 1
			end
		end
		local mh = math.floor(22 * sc)
		local title_txt = L("ivp_hud_dyn_title") .. " (" .. tostring(on_cnt) .. "/" .. tostring(#K.DYN_SPELLS) .. ")"
		local all_w = math.floor(88 * sc)
		local all_x = px + w - pad - all_w
		local cd_on = ui.cast_crafted_disabled:Get() == true
		local cd_txt = cd_on and L("ivp_hud_dyn_crafted_on") or L("ivp_hud_dyn_crafted_off")
		local cd_ts = H.text_size(R.font_b, math.floor(11 * sc), cd_txt)
		local cd_w = math.max(math.floor(96 * sc), math.floor(cd_ts.x + 14 * sc))
		local cd_x = all_x - cd_w - math.floor(6 * sc)
		Render.PushClip(Vec2(px + pad, y), Vec2(cd_x - math.floor(4 * sc), y + mh), false)
		Render.Text(R.font_b, math.floor(13 * sc), title_txt, Vec2(px + pad, y + math.floor(3 * sc)), Color(240, 240, 242, 255))
		Render.PopClip()
		Render.FilledRect(Vec2(cd_x, y), Vec2(cd_x + cd_w, y + mh), cd_on and Color(96, 178, 255, 78) or Color(255, 255, 255, 14), 5, Enum.DrawFlags.RoundCornersAll)
		Render.Rect(Vec2(cd_x, y), Vec2(cd_x + cd_w, y + mh), cd_on and Color(96, 178, 255, 220) or Color(255, 255, 255, 34), 5, Enum.DrawFlags.RoundCornersAll, 1)
		Render.Text(R.font_b, math.floor(11 * sc), cd_txt, Vec2(cd_x + (cd_w - cd_ts.x) * 0.5, y + (mh - cd_ts.y) * 0.5), cd_on and Color(240, 244, 250, 255) or Color(170, 174, 182, 230))
		H.register_hit(cd_x, y, cd_w, mh, "toggle_dyn_crafted_disabled", true)
		local need_all = on_cnt < #K.DYN_SPELLS
		Render.FilledRect(Vec2(all_x, y), Vec2(all_x + all_w, y + mh), need_all and Color(111, 214, 111, 75) or Color(255, 255, 255, 14), 5, Enum.DrawFlags.RoundCornersAll)
		Render.Rect(Vec2(all_x, y), Vec2(all_x + all_w, y + mh), need_all and Color(111, 214, 111, 210) or Color(255, 255, 255, 28), 5, Enum.DrawFlags.RoundCornersAll, 1)
		local als = H.text_size(R.font_b, math.floor(11 * sc), L("ivp_hud_dyn_all"))
		Render.Text(R.font_b, math.floor(11 * sc), L("ivp_hud_dyn_all"), Vec2(all_x + (all_w - als.x) * 0.5, y + (mh - als.y) * 0.5), need_all and Color(240, 240, 242, 255) or Color(150, 154, 162, 220))
		H.register_hit(all_x, y, all_w, mh, "dyn_enable_all", true)
		y = y + mh + math.floor(6 * sc)
		Render.Text(R.font_n, math.floor(11 * sc), L("ivp_hud_dyn_hint"), Vec2(px + pad, y), Color(160, 165, 175, 255))
		y = y + math.floor(18 * sc)

		local dcols = 5
		local drows = math.ceil(#K.DYN_SPELLS / dcols)
		local cg = math.floor(7 * sc)
		local rg = math.floor(12 * sc)
		local cw = math.floor((w - pad * 2 - (dcols - 1) * cg) / dcols)
		local ch = math.floor(82 * sc)
		local dsz = math.floor(48 * sc)
		local grid_w = dcols * cw + (dcols - 1) * cg
		local grid_h = drows * ch + (drows - 1) * rg
		local gx0 = px + math.floor((w - grid_w) * 0.5)
		local rem_h = (py + h - pad) - y
		local gy0 = y + math.max(0, math.floor((rem_h - grid_h) * 0.5))
		local f_lbl = math.floor(10 * sc)
		local f_bdg = math.floor(9 * sc)
		for i, entry in ipairs(K.DYN_SPELLS) do
			local c = (i - 1) % dcols
			local r = math.floor((i - 1) / dcols)
			local bx = gx0 + c * (cw + cg)
			local by = gy0 + r * (ch + rg)
			local on = ui.dyn_spells:Get(entry.label) == true
			local hov = Input.IsCursorInRect(bx, by, cw, ch)
			local bg = on and Color(111, 214, 111, hov and 46 or 24) or Color(232, 98, 90, hov and 42 or 18)
			local bdr = on and Color(111, 214, 111, hov and 245 or 180) or Color(232, 98, 90, hov and 220 or 115)
			Render.FilledRect(Vec2(bx, by), Vec2(bx + cw, by + ch), bg, 6, Enum.DrawFlags.RoundCornersAll)
			Render.Rect(Vec2(bx, by), Vec2(bx + cw, by + ch), bdr, 6, Enum.DrawFlags.RoundCornersAll, hov and 1.5 or 1)
			local ix = bx + math.floor((cw - dsz) * 0.5)
			local iy = by + math.floor(6 * sc)
			H.draw_action_icon(entry.id, ix, iy, dsz, 5, on and 0 or 0.92, on and 255 or 95)
			local btxt = on and L("ivp_badge_on") or L("ivp_badge_off")
			local bsz = H.text_size(R.font_b, f_bdg, btxt)
			local bw = bsz.x + math.floor(6 * sc)
			local bh = bsz.y + math.floor(2 * sc)
			local bpx = ix + dsz - bw + math.floor(2 * sc)
			local bpy = iy - math.floor(2 * sc)
			Render.FilledRect(Vec2(bpx, bpy), Vec2(bpx + bw, bpy + bh), on and Color(30, 128, 56, 225) or Color(155, 42, 42, 225), 3, Enum.DrawFlags.RoundCornersAll)
			Render.Text(R.font_b, f_bdg, btxt, Vec2(bpx + math.floor(3 * sc), bpy + math.floor(1 * sc)), Color(245, 245, 248, 255))
			local sname = L("ivp_act_" .. entry.id)
			local nsz = H.text_size(R.font_n, f_lbl, sname)
			local ly = iy + dsz + math.floor(5 * sc)
			Render.PushClip(Vec2(bx + 2, ly - 1), Vec2(bx + cw - 2, by + ch - 2), false)
			Render.Text(R.font_n, f_lbl, sname, Vec2(bx + math.max(3, math.floor((cw - nsz.x) * 0.5)), ly), on and Color(235, 238, 242, 255) or Color(145, 148, 156, 220))
			Render.PopClip()
			H.register_hit(bx, by, cw, ch, "toggle_dyn_spell", entry.label)
		end
		return
	end
	local sl = state.slots[state.builder_slot]
	if not sl then
		sl = { timed = true, smart_items = true, speed = 0, actions = {} }
		state.slots[state.builder_slot] = sl
	end

	local mw = math.floor(104 * sc)
	local mh = math.floor(22 * sc)
	Render.FilledRect(Vec2(px + pad, y), Vec2(px + pad + mw, y + mh), sl.timed and Color(111, 214, 111, 70) or Color(255, 190, 90, 70), 5, Enum.DrawFlags.RoundCornersAll)
	Render.PushClip(Vec2(px + pad + 2, y), Vec2(px + pad + mw - 2, y + mh), false)
	Render.Text(R.font_b, math.floor(11 * sc), sl.timed and L("ivp_hud_timed") or L("ivp_hud_strict"), Vec2(px + pad + math.floor(6 * sc), y + math.floor(4 * sc)), Color(240, 240, 242, 255))
	Render.PopClip()
	H.register_hit(px + pad, y, mw, mh, "toggle_timed", state.builder_slot)

	local si_on = sl.smart_items ~= false
	local sx = px + pad + mw + math.floor(6 * sc)
	local sw = math.floor(140 * sc)
	Render.FilledRect(Vec2(sx, y), Vec2(sx + sw, y + mh), si_on and Color(102, 181, 255, 75) or Color(255, 175, 80, 75), 5, Enum.DrawFlags.RoundCornersAll)
	Render.PushClip(Vec2(sx + 2, y), Vec2(sx + sw - 2, y + mh), false)
	Render.Text(R.font_b, math.floor(11 * sc), si_on and L("ivp_hud_smart_items_on") or L("ivp_hud_smart_items_off"), Vec2(sx + math.floor(6 * sc), y + math.floor(4 * sc)), Color(240, 240, 242, 255))
	Render.PopClip()
	H.register_hit(sx, y, sw, mh, "toggle_smart_items", state.builder_slot)

	local sl_spd = H.clamp(tonumber(sl.speed) or 0, 0, 3)
	local sp_keys = { "ivp_hud_spd_auto", "ivp_hud_spd_fast", "ivp_hud_spd_normal", "ivp_hud_spd_smooth" }
	local sp_cols = {
		Color(135, 148, 172, 65),
		Color(235, 108, 72, 85),
		Color(111, 214, 111, 75),
		Color(115, 185, 255, 75),
	}
	local spx = sx + sw + math.floor(6 * sc)
	local spw = math.floor(96 * sc)
	Render.FilledRect(Vec2(spx, y), Vec2(spx + spw, y + mh), sp_cols[sl_spd + 1], 5, Enum.DrawFlags.RoundCornersAll)
	Render.PushClip(Vec2(spx + 2, y), Vec2(spx + spw - 2, y + mh), false)
	Render.Text(R.font_b, math.floor(11 * sc), L(sp_keys[sl_spd + 1]), Vec2(spx + math.floor(6 * sc), y + math.floor(4 * sc)), Color(240, 240, 242, 255))
	Render.PopClip()
	H.register_hit(spx, y, spw, mh, "toggle_slot_speed", state.builder_slot)

	local cl_w = math.floor(66 * sc)
	local cl_x = px + w - pad - cl_w
	Render.FilledRect(Vec2(cl_x, y), Vec2(cl_x + cl_w, y + mh), Color(232, 98, 90, 65), 5, Enum.DrawFlags.RoundCornersAll)
	local cls = H.text_size(R.font_b, math.floor(11 * sc), L("ivp_hud_clear"))
	Render.Text(R.font_b, math.floor(11 * sc), L("ivp_hud_clear"), Vec2(cl_x + (cl_w - cls.x) * 0.5, y + math.floor(4 * sc)), Color(240, 240, 242, 255))
	H.register_hit(cl_x, y, cl_w, mh, "clear_slot", state.builder_slot)

	y = y + mh + math.floor(8 * sc)
	Render.Text(R.font_n, math.floor(11 * sc), L("ivp_hud_queue"), Vec2(px + pad, y), Color(160, 165, 175, 255))
	y = y + math.floor(16 * sc)
	local qh = math.floor(40 * sc)
	Render.FilledRect(Vec2(px + pad, y), Vec2(px + w - pad, y + qh), Color(255, 255, 255, 10), 6, Enum.DrawFlags.RoundCornersAll)
	local acts = sl.actions or {}
	local dq = (R.drag and R.drag.kind == "reorder_queue" and R.drag.slot == state.builder_slot) and R.drag or nil
	local d_qsz, d_mx, d_my = isz, 0, 0
	if #acts == 0 then
		R.builder_queue = nil
		Render.Text(R.font_n, math.floor(11 * sc), L("ivp_hud_empty"), Vec2(px + pad + math.floor(8 * sc), y + math.floor(12 * sc)), Color(130, 134, 142, 255))
	else
		local qsz = math.min(isz, math.floor((w - pad * 2 - (#acts - 1) * gap - 8) / math.max(1, #acts)))
		local qx0 = px + pad + math.floor(4 * sc)
		local ay0 = y + math.floor((qh - qsz) * 0.5)
		d_qsz = qsz
		R.builder_queue = { slot = state.builder_slot, x0 = qx0, y0 = y, ay0 = ay0, qsz = qsz, gap = gap, qh = qh, count = #acts }
		for i, aid in ipairs(acts) do
			local ax = qx0 + (i - 1) * (qsz + gap)
			local ay = ay0
			local is_src = dq and dq.from_idx == i
			H.draw_action_icon(aid, ax, ay, qsz, 5, is_src and 0.5 or 0, is_src and 85 or 255)
			if not dq and Input.IsCursorInRect(ax, ay, qsz, qsz) then
				Render.Rect(Vec2(ax, ay), Vec2(ax + qsz, ay + qsz), Color(120, 200, 255, 220), 5, Enum.DrawFlags.RoundCornersAll, 1.5)
			end
			H.register_hit(ax, ay, qsz, qsz, "queue_action", i)
		end
		if dq and dq.from_idx >= 1 and dq.from_idx <= #acts then
			d_mx, d_my = Input.GetCursorPos()
			local gap_idx, to_idx = H.queue_drop_target(R.builder_queue, d_mx, dq.from_idx)
			local _, valid = H.build_reordered_actions(acts, dq.from_idx, to_idx)
			local bar_x = math.floor(qx0 + gap_idx * (qsz + gap) - gap * 0.5)
			local bar_col = valid and Color(111, 235, 130, 240) or Color(235, 88, 82, 240)
			Render.FilledRect(Vec2(bar_x - 1, y + 3), Vec2(bar_x + 2, y + qh - 3), bar_col, 1, Enum.DrawFlags.RoundCornersAll)
			dq.valid = valid
		end
	end

	y = y + qh + math.floor(10 * sc)
	Render.Text(R.font_n, math.floor(11 * sc), L("ivp_hud_palette"), Vec2(px + pad, y), Color(160, 165, 175, 255))
	y = y + math.floor(16 * sc)

	local pal = {}
	for _, id in ipairs(K.SPELL_ORDER) do pal[#pal + 1] = id end
	for _, id in ipairs(K.PALETTE_ITEMS) do pal[#pal + 1] = id end
	for i, aid in ipairs(pal) do
		local c = (i - 1) % cols
		local r = math.floor((i - 1) / cols)
		local ix = px + pad + c * (isz + gap)
		local iy = y + r * (isz + gap)
		local can_add = H.can_add_action_to_slot(acts, aid)
		H.draw_action_icon(aid, ix, iy, isz, 5, can_add and 0 or 0.85, can_add and 255 or 105)
		if can_add and Input.IsCursorInRect(ix, iy, isz, isz) then
			Render.Rect(Vec2(ix, iy), Vec2(ix + isz, iy + isz), Color(111, 214, 111, 220), 5, Enum.DrawFlags.RoundCornersAll, 1.5)
		end
		H.register_hit(ix, iy, isz, isz, "add_action", aid)
	end
	if dq and dq.aid then
		local fx = math.floor(d_mx - d_qsz * 0.5)
		local fy = math.floor(d_my - d_qsz * 0.5)
		local bcol = (dq.valid ~= false) and Color(111, 235, 130, 245) or Color(235, 88, 82, 245)
		H.draw_action_icon(dq.aid, fx, fy, d_qsz, 5, 0, 235)
		Render.Rect(Vec2(fx, fy), Vec2(fx + d_qsz, fy + d_qsz), bcol, 5, Enum.DrawFlags.RoundCornersAll, 1.8)
	end
end

function H.ground_z(x, y, fallback_z)
	if World and World.GetGroundZ then
		local z = World.GetGroundZ(x, y)
		if type(z) == "number" and z > -4000 and z < 4000 then
			return z
		end
	end
	return fallback_z or 128
end

function H.farm_point_traversable(pt)
	if not GridNav or not GridNav.IsTraversable then return true end
	return GridNav.IsTraversable(pt) == true
end

function H.farm_stand_clear(pt)
	if not H.farm_point_traversable(pt) then return false end
	if Trees and Trees.InRadius then
		local trs = Trees.InRadius(pt, 26, true)
		if type(trs) == "table" and #trs > 0 then
			return false
		end
	end
	return true
end

function H.farm_wall_interior_pos(stand, fx, fy)
	if not stand or not fx or not fy then return nil end
	local wrx, wry = -fy, fx
	for _, df in ipairs({ 130, 145, 115, 160 }) do
		for _, ds in ipairs({ 0, -30, 30 }) do
			local px = stand.x + fx * df + wrx * ds
			local py = stand.y + fy * df + wry * ds
			local pz = H.ground_z(px, py, stand.z)
			if math.abs(pz - stand.z) <= 72 then
				local pt = Vector(px, py, pz)
				if H.farm_stand_clear(pt) and (not Trees or not Trees.InRadius or #Trees.InRadius(pt, 34, true) == 0) then
					local mx = (stand.x + px) * 0.5
					local my = (stand.y + py) * 0.5
					local mz = H.ground_z(mx, my, stand.z)
					local mid = Vector(mx, my, mz)
					if math.abs(mz - stand.z) <= 72 and H.farm_point_traversable(mid) then
						if not GridNav or not GridNav.IsTraversableFromTo or GridNav.IsTraversableFromTo(stand, pt, false) then
							return pt
						end
					end
				end
			end
		end
	end
	return nil
end

function H.farm_point_in_box(pt, box, pad)
	if not box or not box.min or not box.max then return false end
	local p = pad or 0
	return pt.x >= (box.min.x - p) and pt.x <= (box.max.x + p)
		and pt.y >= (box.min.y - p) and pt.y <= (box.max.y + p)
end

function H.point_to_seg_dist2d(px, py, x1, y1, x2, y2)
	local vx, vy = x2 - x1, y2 - y1
	local l2 = vx * vx + vy * vy
	local t = l2 > 0.0001 and H.clamp(((px - x1) * vx + (py - y1) * vy) / l2, 0, 1) or 0
	local qx, qy = x1 + vx * t, y1 + vy * t
	local ex, ey = px - qx, py - qy
	return math.sqrt(ex * ex + ey * ey)
end

function H.seg_dist2d(ax, ay, bx, by, cx, cy, dx, dy)
	local function ccw(px, py, qx, qy, rx, ry)
		return (rx - px) * (qy - py) - (ry - py) * (qx - px)
	end
	local d1 = ccw(cx, cy, dx, dy, ax, ay)
	local d2 = ccw(cx, cy, dx, dy, bx, by)
	local d3 = ccw(ax, ay, bx, by, cx, cy)
	local d4 = ccw(ax, ay, bx, by, dx, dy)
	if ((d1 > 0 and d2 < 0) or (d1 < 0 and d2 > 0)) and ((d3 > 0 and d4 < 0) or (d3 < 0 and d4 > 0)) then
		return 0
	end
	return math.min(
		H.point_to_seg_dist2d(ax, ay, cx, cy, dx, dy),
		H.point_to_seg_dist2d(bx, by, cx, cy, dx, dy),
		H.point_to_seg_dist2d(cx, cy, ax, ay, bx, by),
		H.point_to_seg_dist2d(dx, dy, ax, ay, bx, by)
	)
end

function H.build_farm_spots(now)
	state.farm_build_at = now
	local camps = {}
	local function add_camp(cx, cy, fz, box, ctype)
		if not cx or not cy or (math.abs(cx) <= 1 and math.abs(cy) <= 1) then return end
		for _, ex in ipairs(camps) do
			local dx, dy = ex.pos.x - cx, ex.pos.y - cy
			if dx * dx + dy * dy < 48400 then
				if not ex.box and box then ex.box = box end
				if type(ctype) == "number" and ctype > (ex.ctype or 0) then ex.ctype = ctype end
				return
			end
		end
		local cz = H.ground_z(cx, cy, fz)
		camps[#camps + 1] = {
			pos = Vector(cx, cy, cz),
			box = box,
			ctype = type(ctype) == "number" and ctype or 1,
		}
	end

	if JungleCampsManager and type(JungleCampsManager.camps) == "table" then
		for _, jc in ipairs(JungleCampsManager.camps) do
			local p = jc.position_
			local box = jc.box
			local cx, cy, fz = nil, nil, 128
			if p and (math.abs(p.x) > 1 or math.abs(p.y) > 1) then
				cx, cy, fz = p.x, p.y, p.z or 128
			elseif box and box.min and box.max then
				cx = (box.min.x + box.max.x) * 0.5
				cy = (box.min.y + box.max.y) * 0.5
				fz = box.min.z or 128
			end
			add_camp(cx, cy, fz, box, jc.camp_type)
		end
	end
	if Camps and Camps.GetAll then
		local raw_camps = Camps.GetAll()
		if type(raw_camps) == "table" then
			for _, camp in ipairs(raw_camps) do
				local ctype = Camp and Camp.GetType and Camp.GetType(camp) or nil
				local box = Camp and Camp.GetCampBox and Camp.GetCampBox(camp) or nil
				local orig = Entity.GetAbsOrigin(camp)
				local cx, cy, fz = nil, nil, 128
				if orig and (math.abs(orig.x) > 1 or math.abs(orig.y) > 1) then
					cx, cy, fz = orig.x, orig.y, orig.z or 128
				elseif box and box.min and box.max then
					cx = (box.min.x + box.max.x) * 0.5
					cy = (box.min.y + box.max.y) * 0.5
					fz = box.min.z or 128
				end
				add_camp(cx, cy, fz, box, ctype)
			end
		end
	end
	local jc_cnt = (JungleCampsManager and type(JungleCampsManager.camps) == "table") and #JungleCampsManager.camps or 0
	local raw_cnt = (Camps and Camps.GetAll) and #(Camps.GetAll() or {}) or 0
	state.farm_camp_count = math.max(#camps, jc_cnt, raw_cnt)
	state.farm_camp_sig = select(1, H.farm_camp_signature())
	if #camps < 2 then
		state.farm_spots = {}
		return
	end

	local candidates = {}
	local sides = { 1, -1 }
	local d_offs = { 200, 180, 220, 160, 240 }
	local p_offs = { 0, -40, 40, -80, 80, -120, 120, -160, 160, -210, 210 }
	for i = 1, #camps - 1 do
		local a = camps[i]
		for j = i + 1, #camps do
			local b = camps[j]
			local dx, dy = b.pos.x - a.pos.x, b.pos.y - a.pos.y
			local d2 = dx * dx + dy * dy
			local d = math.sqrt(d2)
			if d >= 240 and d <= 2250 and math.abs(a.pos.z - b.pos.z) <= 340 then
				local rx, ry = dx / d, dy / d
				local mx, my = (a.pos.x + b.pos.x) * 0.5, (a.pos.y + b.pos.y) * 0.5
				local direct = true
				if mx >= 2000 and mx <= 4800 and my >= -1600 and my <= 400 and math.abs(dx) > math.abs(dy) * 1.55 then
					direct = false
				end
				if direct and d > 1220 then
					for k = 1, #camps do
						if k ~= i and k ~= j then
							local c = camps[k]
							if math.abs(c.pos.z - a.pos.z) <= 190 and math.abs(c.pos.z - b.pos.z) <= 190 then
								local cx, cy = c.pos.x - a.pos.x, c.pos.y - a.pos.y
								local proj = (cx * rx + cy * ry) / d
								if proj > 0.20 and proj < 0.80 then
									local perp = math.abs(cx * ry - cy * rx)
									if perp < 260 then
										direct = false
										break
									end
								end
							end
						end
					end
				end
				if direct then
					local min_z = math.min(a.pos.z, b.pos.z)
					local dz_pair = math.abs(a.pos.z - b.pos.z)
					local is_dire_top_river = (mx >= -1800 and mx <= 2600 and my >= 6400)
					local is_dire_tri = (mx >= 2000 and mx <= 4800 and my >= -1600 and my <= 800)
					local op_pos, op_min_d = nil, 134
					if is_dire_tri and NPCs and NPCs.GetAll then
						local best_op_d = 900
						for _, u in ipairs(NPCs.GetAll() or {}) do
							local nm = NPC.GetUnitName and NPC.GetUnitName(u) or ""
							local is_op = (type(nm) == "string" and (nm:find("watch_tower", 1, true) ~= nil or nm:find("outpost", 1, true) ~= nil))
							if is_op or (NPC.IsStructure and NPC.IsStructure(u) and nm:find("tower", 1, true) == nil) then
								local up = Entity.GetAbsOrigin(u)
								if up and math.abs(up.z - min_z) <= 220 then
									local du = math.sqrt((up.x - mx) ^ 2 + (up.y - my) ^ 2)
									if du < best_op_d then
										best_op_d = du
										op_pos = up
										local h_r = (NPC.GetHullRadius and NPC.GetHullRadius(u)) or 96
										local p_r = (NPC.GetPaddedCollisionRadius and NPC.GetPaddedCollisionRadius(u)) or 106
										op_min_d = math.max(h_r + 40, p_r + 30, 138)
									end
								end
							end
						end
					end
					local low_camp = (a.pos.z <= b.pos.z) and a.pos or b.pos
					local high_camp = (a.pos.z <= b.pos.z) and b.pos or a.pos
					local is_rad_bounty = (mx >= 400 and mx <= 4400 and my >= -5400 and my <= -2400)
						and min_z <= 192 and dz_pair >= 64 and d >= 850 and d <= 2250
						and high_camp.x > low_camp.x + 150 and high_camp.y > low_camp.y + 100
					local is_dir_bounty = (mx >= -4400 and mx <= -400 and my >= 2400 and my <= 5400)
						and min_z <= 192 and dz_pair >= 64 and d >= 850 and d <= 2250
						and low_camp.x > high_camp.x + 150 and low_camp.y > high_camp.y + 100
					local bounty_side = is_rad_bounty and "rad" or (is_dir_bounty and "dir" or nil)
					local best_pair = nil
					if not bounty_side and not is_dire_top_river and d > 1950 then
					elseif is_dire_top_river then
						local wrx, wry = rx, ry
						if wrx < 0 then wrx, wry = -wrx, -wry end
						local fx, fy = -wry, wrx
						if fy < 0 then fx, fy = -fx, -fy end
						for _, ox in ipairs({ -180, -240, -120, -300, -60 }) do
							for _, oy in ipairs({ -260, -220, -300, -180, -340 }) do
								for _, d_off in ipairs({ 200, 190, 210 }) do
									local wc_x, wc_y = mx + ox, my + oy
									local sx, sy = wc_x - fx * d_off, wc_y - fy * d_off
									local sz = H.ground_z(sx, sy, min_z)
									local stand = Vector(sx, sy, sz)
									if H.farm_stand_clear(stand) and math.abs(sz - min_z) <= 220 then
										local s_open = 0
										for k = 0, 7 do
											local ang = k * 0.78539816
											local px, py = sx + math.cos(ang) * 36, sy + math.sin(ang) * 36
											if H.farm_point_traversable(Vector(px, py, H.ground_z(px, py, sz))) then
												s_open = s_open + 1
											end
										end
										if s_open >= 2 then
											local w_cx, w_cy = sx + fx * 200, sy + fy * 200
											local w_clear = 0
											for _, wt_off in ipairs({ -480, -320, -160, 0, 160, 320, 480 }) do
												local wx, wy = w_cx + wrx * wt_off, w_cy + wry * wt_off
												local wz = H.ground_z(wx, wy, sz)
												local wpt = Vector(wx, wy, wz)
												if math.abs(wz - sz) <= 200 and H.farm_point_traversable(wpt) then
													if not Trees or not Trees.InRadius or #Trees.InRadius(wpt, 36, true) == 0 then
														w_clear = w_clear + 1
													end
												end
											end
											local sc = 12.0 + s_open * 0.55 + w_clear * 0.70
												- math.abs(ox + 180) / 140
												- math.abs(oy + 260) / 140
												+ (d_off == 200 and 0.4 or 0)
											if not best_pair or sc > best_pair.score then
												best_pair = {
													i = i,
													j = j,
													d = d,
													score = sc,
													stand = stand,
													wall_cx = w_cx,
													wall_cy = w_cy,
													fx = fx,
													fy = fy,
													camp_a = a.pos,
													camp_b = b.pos,
													camp_a_box = a.box,
													camp_b_box = b.box,
													hits_both = true,
												}
											end
										end
									end
								end
							end
						end
					elseif is_dire_tri and op_pos then
						local wrx, wry = rx, ry
						if wry < 0 then wrx, wry = -wrx, -wry end
						local fx, fy = wry, -wrx
						if (mx - op_pos.x) * fx + (my - op_pos.y) * fy < 0 then
							fx, fy = -fx, -fy
						end
						for _, d_op in ipairs({ op_min_d, op_min_d + 10, op_min_d + 20, op_min_d + 32, op_min_d + 46, op_min_d + 64, op_min_d + 84 }) do
							for _, l_op in ipairs({ 0, -24, 24, -48, 48, -72, 72, -96, 96 }) do
								local sx = op_pos.x + fx * d_op + wrx * l_op
								local sy = op_pos.y + fy * d_op + wry * l_op
								local sz = H.ground_z(sx, sy, (a.pos.z + b.pos.z) * 0.5)
								local stand = Vector(sx, sy, sz)
								if H.dist2d(stand, op_pos) >= op_min_d - 2 and H.farm_stand_clear(stand) and math.abs(sz - a.pos.z) <= 240 then
									local hull_ok = true
									for _, h_off in ipairs({ { 24, 0 }, { -24, 0 }, { 0, 24 }, { 0, -24 } }) do
										local hx, hy = sx + h_off[1], sy + h_off[2]
										local hz = H.ground_z(hx, hy, sz)
										if math.abs(hz - sz) > 64 or not H.farm_point_traversable(Vector(hx, hy, hz)) then
											hull_ok = false
											break
										end
									end
									if hull_ok then
										local w_cx, w_cy = sx + fx * 200, sy + fy * 200
										local w_clear = 0
										for _, wt_off in ipairs({ -480, -320, -160, 0, 160, 320, 480 }) do
											local wx, wy = w_cx + wrx * wt_off, w_cy + wry * wt_off
											local wz = H.ground_z(wx, wy, sz)
											local wpt = Vector(wx, wy, wz)
											if math.abs(wz - sz) <= 185 and H.farm_point_traversable(wpt) then
												if not Trees or not Trees.InRadius or #Trees.InRadius(wpt, 48, true) == 0 then
													w_clear = w_clear + 1
												end
											end
										end
										local w_pt = Vector(w_cx, w_cy, H.ground_z(w_cx, w_cy, sz))
										local d_wa = H.dist2d(w_pt, a.pos)
										local d_wb = H.dist2d(w_pt, b.pos)
										local max_dw = math.max(d_wa, d_wb)
										local sc = 24.0 - (d_op - op_min_d) * 0.22 - math.abs(l_op) * 0.04 + w_clear * 0.35
											- math.max(0, max_dw - 560) * 0.025 - math.abs(d_wa - d_wb) * 0.015
										if not best_pair or sc > best_pair.score then
											best_pair = {
												i = i,
												j = j,
												d = d,
												score = sc,
												stand = stand,
												wall_cx = w_cx,
												wall_cy = w_cy,
												fx = fx,
												fy = fy,
												camp_a = a.pos,
												camp_b = b.pos,
												camp_a_box = a.box,
												camp_b_box = b.box,
												hits_both = true,
												bounty_side = nil,
												is_dire_tri = true,
												is_dire_mid_rock = false,
											}
										end
									end
								end
							end
						end
					else
						local is_river_bank = (min_z <= 40 and dz_pair >= 64)
						local is_rad_tri = (mx >= -5000 and mx <= -1800 and my >= -600 and my <= 1800) and dz_pair <= 120 and d <= 1500
						local is_dire_mid_rock = (mx >= 200 and mx <= 2600 and my >= 1800 and my <= 4000)
						local is_rad_mid_bot = (not bounty_side) and (mx >= -3600 and mx <= -400 and my >= -5600 and my <= -2400)
						local is_rad_bot_right = (not bounty_side) and (mx >= 2400 and mx <= 5800 and my >= -6800 and my <= -3200) and dz_pair < 64
						local is_dire_top_left = (not bounty_side) and (mx >= -5600 and mx <= -2400 and my >= 3000 and my <= 6200) and dz_pair < 64
						local slides = bounty_side and { 0, -80, 80, -160, 160, -240, 240 } or { 0, -75, 75, -150, 150, -225, 225 }
						if not bounty_side and d > 940 then
							local se = math.min(580, math.max(180, d * 0.5 - 105))
							slides[#slides + 1] = se
							slides[#slides + 1] = -se
						end
						local use_p_offs = is_rad_bounty and { 0, -60, 60, -120, 120, -180, 180, -240, 240, -300, 300, -360, 360, -420, 420 }
							or (bounty_side and { 0, -60, 60, -120, 120, -180, 180, -240, 240, -300, 300 }
								or (is_dire_mid_rock and { 0, -40, 40, -80, 80, -120, 120, -160, 160, -210, 210, -255, 255, -300, 300 } or p_offs))
						local use_d_offs = bounty_side and { 200, 180, 220 } or d_offs
						for _, slide in ipairs(slides) do
							local da_w = math.abs(-d * 0.5 - slide)
							local db_w = math.abs(d * 0.5 - slide)
							local near_w = math.min(da_w, db_w)
							local far_w = math.max(da_w, db_w)
							local max_nw = bounty_side and 1180 or 980
							local max_fw = bounty_side and 1350 or 1060
							if near_w <= max_nw and far_w <= max_fw then
								local hits_both = far_w <= (bounty_side and 680 or 555)
								for _, p_off in ipairs(use_p_offs) do
									local wc_x = mx + rx * slide + (-ry) * p_off
									local wc_y = my + ry * slide + rx * p_off
									for _, sgn in ipairs(sides) do
										local fx, fy = -ry * sgn, rx * sgn
										local wrx, wry = -fy, fx
										for _, d_off in ipairs(use_d_offs) do
											local sx, sy = wc_x - fx * d_off, wc_y - fy * d_off
											local sz = H.ground_z(sx, sy, (a.pos.z + b.pos.z) * 0.5)
											local stand = Vector(sx, sy, sz)
											if H.farm_stand_clear(stand) and (math.abs(sz - a.pos.z) <= 300 or math.abs(sz - b.pos.z) <= 300) then
												local s_open = 0
												local s_room = 0
												for k = 0, 7 do
													local ang = k * 0.78539816
													local px, py = sx + math.cos(ang) * 36, sy + math.sin(ang) * 36
													local pt36 = Vector(px, py, H.ground_z(px, py, sz))
													if H.farm_point_traversable(pt36) then
														s_open = s_open + 1
													end
													local rx90, ry90 = sx + math.cos(ang) * 90, sy + math.sin(ang) * 90
													local pt90 = Vector(rx90, ry90, H.ground_z(rx90, ry90, sz))
													if H.farm_point_traversable(pt90) and (not Trees or not Trees.InRadius or #Trees.InRadius(pt90, 32, true) == 0) then
														s_room = s_room + 1
													end
												end
												if s_open >= 1 then
													local stand_wide_clear = (not Trees or not Trees.InRadius or #Trees.InRadius(stand, 56, true) == 0)
													local w_clear = 0
													local w_center_walk = 0
													local w_cx, w_cy = sx + fx * 200, sy + fy * 200
													for _, wt_off in ipairs({ -480, -320, -160, 0, 160, 320, 480 }) do
														local wx, wy = w_cx + wrx * wt_off, w_cy + wry * wt_off
														local wz = H.ground_z(wx, wy, sz)
														local wpt = Vector(wx, wy, wz)
														if math.abs(wz - sz) <= 185 and H.farm_point_traversable(wpt) then
															if (wt_off == -160 or wt_off == 0 or wt_off == 160) and math.abs(wz - sz) <= 96 then
																w_center_walk = w_center_walk + 1
															end
															local t_ok = not Trees or not Trees.InRadius or #Trees.InRadius(wpt, 58, true) == 0
															if t_ok then
																w_clear = w_clear + 1
															end
														end
													end
													local w_cz = H.ground_z(w_cx, w_cy, sz)
													local rb_bonus = 0
													if is_river_bank and not bounty_side then
														if sz <= min_z + 44 then rb_bonus = rb_bonus + 2.0 end
														if w_cz <= min_z + 52 then rb_bonus = rb_bonus + 1.6 end
														local w_pt = Vector(w_cx, w_cy, w_cz)
														local d_low = H.dist2d(w_pt, low_camp)
														local d_high = H.dist2d(w_pt, high_camp)
														if d_low < d_high and (d_high - d_low) >= 60 and (d_high - d_low) <= 340 then
															rb_bonus = rb_bonus + 1.2
														end
													elseif bounty_side then
														local w_pt = Vector(w_cx, w_cy, w_cz)
														local d_low = H.dist2d(w_pt, low_camp)
														local d_high = H.dist2d(w_pt, high_camp)
														if sz <= min_z + 60 then rb_bonus = rb_bonus + 2.2 end
														if w_cz <= min_z + 70 then rb_bonus = rb_bonus + 2.4 end
														if d_low < d_high and (d_high - d_low) >= 60 and (d_high - d_low) <= 420 then
															rb_bonus = rb_bonus + 2.2
														end
														if is_dir_bounty then
															local y_shift = w_cy - my
															if y_shift >= 80 and y_shift <= 290 then
																rb_bonus = rb_bonus + 12.0 - math.abs(y_shift - 185) / 24
															end
															if fy < -0.25 then
																rb_bonus = rb_bonus + 4.5
															end
														else
															local y_shift = my - w_cy
															if y_shift >= 155 and y_shift <= 355 then
																rb_bonus = rb_bonus + 14.5 - math.abs(y_shift - 250) / 22
															end
															if w_cz <= min_z + 45 then
																rb_bonus = rb_bonus + 3.5
															end
															if fy > 0.25 then
																rb_bonus = rb_bonus + 5.5
															end
														end
													end
													if is_rad_tri then
														if (fx * (-0.707) + fy * 0.707) > 0.25 then
															rb_bonus = rb_bonus + 4.0
														end
														local ne_c = (a.pos.x + a.pos.y >= b.pos.x + b.pos.y) and a.pos or b.pos
														local nedx, nedy = ne_c.x - w_cx, ne_c.y - w_cy
														local ne_al = math.abs(nedx * wrx + nedy * wry)
														local ne_pe = math.abs(nedx * fx + nedy * fy)
														if ne_al <= 565 and ne_pe <= 95 then
															rb_bonus = rb_bonus + 9.0
															if ne_al <= 510 and ne_pe <= 60 then
																rb_bonus = rb_bonus + 2.0
															end
														end
													elseif is_dire_tri then
														if (fx * 0.707 - fy * 0.707) > 0.25 then
															rb_bonus = rb_bonus + 5.5
														end
														if math.abs(slide) <= 85 and p_off <= 0 and p_off >= -165 then
															rb_bonus = rb_bonus + 4.5
														end
													elseif is_dire_mid_rock then
														local dx_dm = w_cx - mx
														if w_center_walk >= 3 and dx_dm >= 115 and dx_dm <= 295 and fx < -0.35 then
															rb_bonus = rb_bonus + 13.5 - math.abs(dx_dm - 190) / 22
														elseif w_center_walk >= 2 and dx_dm >= 95 and dx_dm <= 295 and fx < -0.25 then
															rb_bonus = rb_bonus + 7.5 - math.abs(dx_dm - 185) / 30
														end
													elseif is_rad_mid_bot then
														if fx > 0.35 then
															rb_bonus = rb_bonus + 11.5
														end
													elseif is_dire_top_left then
														if (fx * (-0.707) + fy * 0.707) > 0.25 then
															rb_bonus = rb_bonus + 9.5
														end
													elseif is_rad_bot_right then
														if (fx * 0.707 - fy * 0.707) > 0.25 then
															rb_bonus = rb_bonus + 12.0
														end
														local low_y = (a.pos.y <= b.pos.y) and a.pos or b.pos
														local lydx, lydy = low_y.x - w_cx, low_y.y - w_cy
														local ly_al = math.abs(lydx * wrx + lydy * wry)
														local ly_pe = math.abs(lydx * fx + lydy * fy)
														if ly_al <= 605 and ly_pe <= 105 then
															rb_bonus = rb_bonus + 8.5
															if ly_pe <= 55 then
																rb_bonus = rb_bonus + 2.5
															end
														end
													end
													if not bounty_side and not is_dire_tri and not is_dire_mid_rock and d <= 1360 then
														local dax, day = a.pos.x - w_cx, a.pos.y - w_cy
														local dbx, dby = b.pos.x - w_cx, b.pos.y - w_cy
														local a_al = math.abs(dax * wrx + day * wry)
														local a_pe = math.abs(dax * fx + day * fy)
														local b_al = math.abs(dbx * wrx + dby * wry)
														local b_pe = math.abs(dbx * fx + dby * fy)
														local a_hit = (a_al <= 615 and a_pe <= 108)
														local b_hit = (b_al <= 615 and b_pe <= 108)
														if a_hit and b_hit then
															rb_bonus = rb_bonus + 12.0
															if a_pe <= 50 and b_pe <= 50 then
																rb_bonus = rb_bonus + 2.5
															end
														elseif (a_hit or b_hit) and far_w <= 820 then
															rb_bonus = rb_bonus + 5.0
															local best_pe = a_hit and a_pe or b_pe
															if best_pe <= 60 then
																rb_bonus = rb_bonus + 1.0
															end
														end
													end
													local in_a = H.farm_point_in_box(stand, a.box, 24)
													local in_b = H.farm_point_in_box(stand, b.box, 24)
													local sc = s_open * 0.45 + s_room * 0.65 + w_clear * 0.30
														+ (stand_wide_clear and 2.6 or 0)
														- math.max(0, d - 700) / 140
														- math.max(0, dz_pair - 145) / 100
														+ ((hits_both and math.abs(p_off) <= (is_rad_bounty and 420 or (bounty_side and 300 or (is_dire_mid_rock and 300 or 125)))) and 4.5 or 0)
														+ (d_off == 200 and 0.6 or 0)
														+ (slide == 0 and 0.35 or 0)
														+ (p_off == 0 and 0.25 or 0)
														- math.abs(p_off) / 170
														+ ((not in_a and not in_b) and 1.8 or -1.6)
														+ ((math.abs(sz - a.pos.z) <= 145 and math.abs(sz - b.pos.z) <= 145) and 1.4 or 0)
														+ (a.ctype + b.ctype) * 0.45
														+ rb_bonus
													if not best_pair or sc > best_pair.score then
														best_pair = {
															i = i,
															j = j,
															d = d,
															score = sc,
															stand = stand,
															wall_cx = w_cx,
															wall_cy = w_cy,
															fx = fx,
															fy = fy,
															camp_a = a.pos,
															camp_b = b.pos,
															camp_a_box = a.box,
															camp_b_box = b.box,
															hits_both = hits_both,
															bounty_side = bounty_side,
															is_dire_tri = is_dire_tri,
															is_dire_mid_rock = is_dire_mid_rock,
														}
													end
												end
											end
										end
									end
								end
							end
						end
					end
					if best_pair then
						candidates[#candidates + 1] = best_pair
					end
				end
			end
		end
	end

	table.sort(candidates, function(x, y)
		return x.score > y.score
	end)

	local selected = {}
	local used_cnt = {}
	local function add_candidate(c, allow_share, skip_seg)
		local sx, sy, sz = c.stand.x, c.stand.y, c.stand.z
		local fx, fy = c.fx, c.fy
		local wrx, wry = -fy, fx
		local wcx, wcy = sx + fx * 200, sy + fy * 200
		local wcz = H.ground_z(wcx, wcy, sz)
		local wpos = Vector(wcx, wcy, wcz)
		local p0x, p0y = wcx - wrx * 600, wcy - wry * 600
		local p1x, p1y = wcx + wrx * 600, wcy + wry * 600
		local min_st = allow_share and 340 or 380
		local min_wc = allow_share and 380 or 460
		local min_seg = allow_share and 110 or 280
		for _, ex in ipairs(selected) do
			if ex.camp_i == c.i and ex.camp_j == c.j then
				return false
			end
			if skip_seg then
				if H.dist2d(ex.stand, c.stand) < 260 or H.dist2d(ex.wall_center, wpos) < 280 then
					return false
				end
			elseif H.dist2d(ex.stand, c.stand) < min_st
				or H.dist2d(ex.wall_center, wpos) < min_wc
				or H.seg_dist2d(ex.w_x0, ex.w_y0, ex.w_x1, ex.w_y1, p0x, p0y, p1x, p1y) < min_seg
			then
				return false
			end
		end
		local strip_near, strip_far, strip_mid = {}, {}, {}
		for idx, t in ipairs({ -600, -400, -200, 0, 200, 400, 600 }) do
			local bx, by = wcx + wrx * t, wcy + wry * t
			local nx, ny = bx - fx * 105, by - fy * 105
			local rx, ry = bx + fx * 105, by + fy * 105
			strip_near[idx] = Vector(nx, ny, H.ground_z(nx, ny, wcz) + 10)
			strip_far[idx] = Vector(rx, ry, H.ground_z(rx, ry, wcz) + 10)
			strip_mid[idx] = Vector(bx, by, H.ground_z(bx, by, wcz) + 12)
		end
		local ring_pts = {}
		for k = 0, 18 do
			local ang = (k / 18) * (math.pi * 2)
			local px, py = sx + math.cos(ang) * 44, sy + math.sin(ang) * 44
			ring_pts[k + 1] = Vector(px, py, H.ground_z(px, py, sz) + 10)
		end
		local ax0, ay0 = sx + fx * 48, sy + fy * 48
		local ax1, ay1 = sx + fx * 118, sy + fy * 118
		local alx, aly = sx + fx * 94 - wrx * 18, sy + fy * 94 - wry * 18
		local arx, ary = sx + fx * 94 + wrx * 18, sy + fy * 94 + wry * 18
		local tdx, tdy = sx + fx * 138, sy + fy * 138
		local dax_s, day_s = c.camp_a.x - wcx, c.camp_a.y - wcy
		local dbx_s, dby_s = c.camp_b.x - wcx, c.camp_b.y - wcy
		local a_al_s = math.abs(dax_s * wrx + day_s * wry)
		local a_pe_s = math.abs(dax_s * fx + day_s * fy)
		local b_al_s = math.abs(dbx_s * wrx + dby_s * wry)
		local b_pe_s = math.abs(dbx_s * fx + dby_s * fy)
		local mx_s = (c.camp_a.x + c.camp_b.x) * 0.5
		local my_s = (c.camp_a.y + c.camp_b.y) * 0.5
		local dz_s = math.abs(c.camp_a.z - c.camp_b.z)
		local is_dtri_s = (mx_s >= 2000 and mx_s <= 4800 and my_s >= -1600 and my_s <= 800)
		local is_dmrock_s = (mx_s >= 200 and mx_s <= 2600 and my_s >= 1800 and my_s <= 4000)
		local is_rbr_s = (not c.bounty_side) and (mx_s >= 2400 and mx_s <= 5800 and my_s >= -6800 and my_s <= -3200) and dz_s < 64
		local wall_stand = H.farm_wall_interior_pos(c.stand, fx, fy)
		selected[#selected + 1] = {
			id = #selected + 1,
			camp_i = c.i,
			camp_j = c.j,
			stand = c.stand,
			stand_draw = Vector(sx, sy, sz + 10),
			fx = fx,
			fy = fy,
			camp_a = c.camp_a,
			camp_b = c.camp_b,
			camp_a_box = c.camp_a_box,
			camp_b_box = c.camp_b_box,
			pair_dist = c.d,
			wall_aggros_a = (not c.bounty_side) and (not is_dtri_s) and (not is_dmrock_s) and (a_al_s <= 615 and a_pe_s <= 112),
			wall_aggros_b = (not c.bounty_side) and (not is_dtri_s) and (not is_dmrock_s) and (b_al_s <= 615 and b_pe_s <= 112),
			hits_both = c.hits_both,
			bounty_side = c.bounty_side,
			is_dire_tri = is_dtri_s,
			is_dire_mid_rock = is_dmrock_s,
			is_rad_bot_right = is_rbr_s,
			wall_stand = wall_stand,
			camp_a_draw = Vector(c.camp_a.x, c.camp_a.y, c.camp_a.z + 12),
			camp_b_draw = Vector(c.camp_b.x, c.camp_b.y, c.camp_b.z + 12),
			wall_center = wpos,
			w_x0 = p0x,
			w_y0 = p0y,
			w_x1 = p1x,
			w_y1 = p1y,
			strip_near = strip_near,
			strip_far = strip_far,
			strip_mid = strip_mid,
			ring_pts = ring_pts,
			arrow_start = Vector(ax0, ay0, H.ground_z(ax0, ay0, sz) + 12),
			arrow_tip = Vector(ax1, ay1, H.ground_z(ax1, ay1, sz) + 12),
			arrow_left = Vector(alx, aly, H.ground_z(alx, aly, sz) + 12),
			arrow_right = Vector(arx, ary, H.ground_z(arx, ary, sz) + 12),
			turn_dot = Vector(tdx, tdy, H.ground_z(tdx, tdy, sz) + 12),
		}
		used_cnt[c.i] = (used_cnt[c.i] or 0) + 1
		used_cnt[c.j] = (used_cnt[c.j] or 0) + 1
		return true
	end

	for _, c in ipairs(candidates) do
		if (used_cnt[c.i] or 0) == 0 and (used_cnt[c.j] or 0) == 0 then
			add_candidate(c)
		end
	end
	for _, c in ipairs(candidates) do
		local ui_c = used_cnt[c.i] or 0
		local uj_c = used_cnt[c.j] or 0
		if (ui_c == 0 or uj_c == 0) and ui_c < 2 and uj_c < 2 and c.d <= 1550 then
			local mx_c = (c.camp_a.x + c.camp_b.x) * 0.5
			local my_c = (c.camp_a.y + c.camp_b.y) * 0.5
			local in_dire_tri = (mx_c >= 2000 and mx_c <= 4800 and my_c >= -1600 and my_c <= 800)
			local in_dire_mrock = (mx_c >= 200 and mx_c <= 2600 and my_c >= 1800 and my_c <= 4000)
			add_candidate(c, (not in_dire_tri) and (not in_dire_mrock) and c.hits_both == true)
		end
	end
	local rad_bounty_added, dir_bounty_added = false, false
	for _, ex in ipairs(selected) do
		if ex.bounty_side == "rad" then rad_bounty_added = true end
		if ex.bounty_side == "dir" then dir_bounty_added = true end
	end
	local rad_best_c, rad_best_d = nil, math.huge
	local dir_best_c, dir_best_d = nil, math.huge
	for _, c in ipairs(candidates) do
		if not rad_bounty_added and c.bounty_side == "rad" and c.d < rad_best_d then
			rad_best_d = c.d
			rad_best_c = c
		elseif not dir_bounty_added and c.bounty_side == "dir" and c.d < dir_best_d then
			dir_best_d = c.d
			dir_best_c = c
		end
	end
	if not rad_bounty_added then
		if rad_best_c and add_candidate(rad_best_c, true, true) then
			rad_bounty_added = true
		else
			for _, c in ipairs(candidates) do
				if c.bounty_side == "rad" and add_candidate(c, true, true) then
					rad_bounty_added = true
					break
				end
			end
		end
	end
	if not dir_bounty_added then
		if dir_best_c and add_candidate(dir_best_c, true, true) then
			dir_bounty_added = true
		else
			for _, c in ipairs(candidates) do
				if c.bounty_side == "dir" and add_candidate(c, true, true) then
					dir_bounty_added = true
					break
				end
			end
		end
	end
	if ui.debug:Get() and (not rad_bounty_added or not dir_bounty_added) then
		for idx_c, cp in ipairs(camps) do
			if (cp.pos.x >= -1000 and cp.pos.x <= 5500 and cp.pos.y >= -6500 and cp.pos.y <= -1500)
				or (cp.pos.x >= -5500 and cp.pos.x <= 1000 and cp.pos.y >= 1500 and cp.pos.y <= 6500)
			then
				H.log(string.format("bounty debug camp #%d x=%.0f y=%.0f z=%.0f", idx_c, cp.pos.x, cp.pos.y, cp.pos.z))
			end
		end
	end

	state.farm_spots = selected
	H.log("farm spots built: " .. tostring(#selected) .. " from " .. tostring(#camps) .. " camps (bounty rad=" .. tostring(rad_bounty_added) .. " dir=" .. tostring(dir_bounty_added) .. ")")
end

function H.farm_camp_signature()
	local jc = (JungleCampsManager and type(JungleCampsManager.camps) == "table") and JungleCampsManager.camps or nil
	local raw = (Camps and Camps.GetAll) and Camps.GetAll() or nil
	local jc_cnt = jc and #jc or 0
	local raw_cnt = type(raw) == "table" and #raw or 0
	local fx, fy, lx, ly = 0, 0, 0, 0
	if jc_cnt > 0 then
		local p1 = jc[1] and jc[1].position_ or nil
		local p2 = jc[jc_cnt] and jc[jc_cnt].position_ or nil
		if p1 then fx, fy = math.floor(p1.x / 64), math.floor(p1.y / 64) end
		if p2 then lx, ly = math.floor(p2.x / 64), math.floor(p2.y / 64) end
	elseif raw_cnt > 0 then
		local p1 = raw[1] and Entity.GetAbsOrigin(raw[1]) or nil
		local p2 = raw[raw_cnt] and Entity.GetAbsOrigin(raw[raw_cnt]) or nil
		if p1 then fx, fy = math.floor(p1.x / 64), math.floor(p1.y / 64) end
		if p2 then lx, ly = math.floor(p2.x / 64), math.floor(p2.y / 64) end
	end
	return string.format("%d:%d:%d:%d:%d:%d", jc_cnt, raw_cnt, fx, fy, lx, ly), math.max(jc_cnt, raw_cnt)
end

function H.ensure_farm_spots(now)
	local has_spots = state.farm_spots ~= nil and #state.farm_spots > 0
	local sig_ttl = has_spots and 5.0 or 0.50
	if state.farm_sig_at and now >= state.farm_sig_at and (now - state.farm_sig_at) < sig_ttl then return end
	state.farm_sig_at = now
	local sig, max_cnt = H.farm_camp_signature()
	if state.farm_spots ~= nil and state.farm_camp_sig == sig and max_cnt <= (state.farm_camp_count or 0) then return end
	if now - (state.farm_build_at or 0) < 1.5 then return end
	H.build_farm_spots(now)
	state.farm_camp_sig = sig
end

function H.farm_spot_has_alive_creeps(me, spot, now)
	local cache = state.farm_creeps_cache
	if cache[spot.id] and (now - cache[spot.id].at < 0.25) then
		return cache[spot.id].alive
	end
	if not cache._units_at or (now - cache._units_at >= 0.25) then
		local rad = math.max(1800, (ui.iw_farm_range and ui.iw_farm_range:Get() or 1400) + 700)
		local list = {}
		for _, u in ipairs(Entity.GetUnitsInRadius(me, rad, Enum.TeamType.TEAM_ENEMY, false, true) or {}) do
			if Entity.IsAlive(u) and NPC.IsNeutral(u) then
				local p = Entity.GetAbsOrigin(u)
				if p then list[#list + 1] = p end
			end
		end
		cache._units = list
		cache._units_at = now
	end
	local alive = false
	for _, p in ipairs(cache._units or {}) do
		if H.dist2d(p, spot.camp_a) <= 580
			or H.dist2d(p, spot.camp_b) <= 580
			or H.farm_point_in_box(p, spot.camp_a_box, 180)
			or H.farm_point_in_box(p, spot.camp_b_box, 180)
			or H.dist2d(p, spot.wall_center) <= 720
		then
			alive = true
			break
		end
	end
	cache[spot.id] = { at = now, alive = alive }
	return alive
end

function H.draw_ice_wall_farm(me, scr, now)
	if not ui.iw_farm_enable:Get() or not Entity.IsAlive(me) then return end
	if ui.hide_under_menu:Get() and Menu.Opened() then return end
	local spots = state.farm_spots
	if not spots or #spots == 0 then return end

	local mp = Entity.GetAbsOrigin(me)
	local show_r = ui.iw_farm_range:Get()
	local only_alive = ui.iw_farm_only_alive:Get()
	local c_pick = ui.iw_farm_color:Get()
	local br, bg, bb, ba = (c_pick and c_pick.r or 88), (c_pick and c_pick.g or 214), (c_pick and c_pick.b or 255), (c_pick and c_pick.a or 220)
	local alpha_mul = (ui.iw_farm_alpha:Get() or 75) / 100
	local hfx, hfy = H.hero_forward_2d(me)
	local quas_scep = H.has_quas_scepter(me)
	local active_fr = state.farm_run

	local function proj_ok(pt)
		local sp, vis = Render.WorldToScreen(pt)
		if not sp then return nil, false end
		if sp.x < -600 or sp.x > scr.x + 600 or sp.y < -600 or sp.y > scr.y + 600 then
			return nil, false
		end
		return sp, vis == true
	end

	for _, spot in ipairs(spots) do
		local is_active = active_fr and active_fr.spot and active_fr.spot.id == spot.id
		local d = H.dist2d(mp, spot.stand)
		if (d <= show_r and (not only_alive or H.farm_spot_has_alive_creeps(me, spot, now))) or is_active then
			local wc_sp = spot.wall_center and Render.WorldToScreen(spot.wall_center) or nil
			local st_sp = spot.stand_draw and Render.WorldToScreen(spot.stand_draw) or nil
			local wc_near = wc_sp ~= nil and wc_sp.x >= -750 and wc_sp.x <= scr.x + 750 and wc_sp.y >= -750 and wc_sp.y <= scr.y + 750
			local st_near = st_sp ~= nil and st_sp.x >= -750 and st_sp.x <= scr.x + 750 and st_sp.y >= -750 and st_sp.y <= scr.y + 750
			if wc_near or st_near then
			local fade = is_active and 1.0 or (H.clamp((show_r - d) / math.max(150, show_r * 0.35), 0.08, 1.0) * alpha_mul)
			local on_stand = d <= 24
			local aligned = on_stand and hfx ~= nil and ((hfx * spot.fx + hfy * spot.fy) >= 0.992)

			local fr, fg, fb = br, bg, bb
			if is_active then
				fr, fg, fb = 111, 214, 111
			elseif aligned then
				fr, fg, fb = 95, 235, 130
			end
			local line_a = math.floor(H.clamp(ba * fade, 0, 255))
			local fill_a = math.floor(H.clamp(((aligned or is_active) and 72 or 44) * fade, 0, 255))
			local wall_fill = Color(fr, fg, fb, fill_a)
			local wall_line = Color(fr, fg, fb, line_a)
			local wall_mid = Color(fr, fg, fb, math.floor(line_a * 0.45))

			local sn, sf, sm = {}, {}, {}
			local any_vis = false
			for k = 1, 4 do
				local idx = (k - 1) * 2 + 1
				local p1, v1 = proj_ok(spot.strip_near[idx])
				local p2, v2 = proj_ok(spot.strip_far[idx])
				local p3, v3 = proj_ok(spot.strip_mid[idx])
				sn[k], sf[k], sm[k] = p1, p2, p3
				if v1 or v2 or v3 then any_vis = true end
			end

			if any_vis then
				local lw = (aligned or is_active) and 2.5 or 1.8
				for i = 1, 3 do
					if sn[i] and sn[i + 1] and sf[i] and sf[i + 1] then
						Render.FilledTriangle({ sn[i], sn[i + 1], sf[i + 1] }, wall_fill)
						Render.FilledTriangle({ sn[i], sf[i + 1], sf[i] }, wall_fill)
					end
					if sn[i] and sn[i + 1] then Render.Line(sn[i], sn[i + 1], wall_line, lw) end
					if sf[i] and sf[i + 1] then Render.Line(sf[i], sf[i + 1], wall_line, lw) end
					if sm[i] and sm[i + 1] then Render.Line(sm[i], sm[i + 1], wall_mid, 1.0) end
				end
				if sn[1] and sf[1] then Render.Line(sn[1], sf[1], wall_line, lw) end
				if sn[4] and sf[4] then Render.Line(sn[4], sf[4], wall_line, lw) end
				local ca_sp, ca_v = proj_ok(spot.camp_a_draw)
				local cb_sp, cb_v = proj_ok(spot.camp_b_draw)
				if ca_sp and ca_v then
					Render.Circle(ca_sp, 7, wall_line, 1.5, 0, 1.0, false, 16)
					Render.FilledCircle(ca_sp, 2.5, wall_line, 0, 1.0, 12)
				end
				if cb_sp and cb_v then
					Render.Circle(cb_sp, 7, wall_line, 1.5, 0, 1.0, false, 16)
					Render.FilledCircle(cb_sp, 2.5, wall_line, 0, 1.0, 12)
				end

				if not quas_scep or is_active then
					local sc = proj_ok(spot.stand_draw)
					local sr, sg, sb = br, bg, bb
					if on_stand or is_active then sr, sg, sb = 95, 235, 130 end
					local stand_fill = Color(sr, sg, sb, math.floor(H.clamp((on_stand and 75 or 38) * fade, 0, 255)))
					local stand_line = Color(sr, sg, sb, line_a)
					local s_ring = {}
					local ring_ok = true
					for k = 1, 10 do
						local rp = proj_ok(spot.ring_pts[(k - 1) * 2 + 1])
						if not rp then ring_ok = false; break end
						s_ring[k] = rp
					end
					if sc and ring_ok then
						for i = 1, 9 do
							Render.FilledTriangle({ sc, s_ring[i], s_ring[i + 1] }, stand_fill)
						end
						Render.PolyLine(s_ring, stand_line, on_stand and 2.4 or 1.8)
						Render.FilledCircle(sc, 4, stand_line, 0, 1.0, 16)
					end

					local tr, tg, tb = br, bg, bb
					if aligned then
						tr, tg, tb = 95, 235, 130
					elseif on_stand then
						tr, tg, tb = 255, 208, 82
					end
					local turn_col = Color(tr, tg, tb, line_a)
					if not quas_scep then
						local as = proj_ok(spot.arrow_start)
						local at = proj_ok(spot.arrow_tip)
						local al = proj_ok(spot.arrow_left)
						local ar = proj_ok(spot.arrow_right)
						local td, td_vis = proj_ok(spot.turn_dot)
						if as and at then
							Render.Line(as, at, turn_col, 2.5)
							if al and ar then
								Render.FilledTriangle({ at, al, ar }, turn_col)
							end
						end
						if td and td_vis then
							Render.Circle(td, 8, turn_col, 2.0, 0, 1.0, false, 20)
							Render.FilledCircle(td, 3, Color(255, 255, 255, line_a), 0, 1.0, 16)
						end
					end

					if sc and fade > 0.30 then
						local lbl = aligned and L("ivp_farm_ready") or (on_stand and L("ivp_farm_turn") or L("ivp_farm_stand"))
						if is_active then
							local ph = active_fr.phase
							if ph == "aggro" then
								lbl = ((active_fr.aggro_idx or 1) == 1) and L("ivp_farm_aggro1") or L("ivp_farm_aggro2")
							elseif ph == "move_stand" or ph == "step_into_wall" then
								lbl = L("ivp_farm_move")
							elseif ph == "turn_wall" then
								lbl = L("ivp_farm_wall")
							elseif ph == "cast_hammer_first" or ph == "wait_hammer_first" or ph == "cast_hammer_after" or ph == "wait_hammer_after" then
								lbl = active_fr.waiting_stun and L("ivp_farm_bait") or L("ivp_farm_hammer")
							elseif ph == "finish" or ph == "done" then
								lbl = L("ivp_farm_ready")
							end
						end
						local lsz = H.text_size(R.font_b, 11, lbl)
						local pw = math.floor(lsz.x + 12)
						local ph = math.floor(lsz.y + 4)
						local px = math.floor(sc.x - pw * 0.5)
						local py = math.floor(sc.y + 16)
						local bg_a = math.floor(H.clamp(210 * fade, 0, 255))
						Render.FilledRect(Vec2(px, py), Vec2(px + pw, py + ph), Color(12, 15, 20, bg_a), 4, Enum.DrawFlags.RoundCornersAll)
						Render.Rect(Vec2(px, py), Vec2(px + pw, py + ph), turn_col, 4, Enum.DrawFlags.RoundCornersAll, 1)
						Render.Text(R.font_b, 11, lbl, Vec2(px + 6, py + 2), Color(tr, tg, tb, line_a))
					end
					if is_active and active_fr.hammer_pos and (active_fr.phase == "wait_hammer_first" or active_fr.phase == "wait_hammer_after" or (active_fr.phase == "finish" and H.is_hero_channelling(me))) then
						local hp_sp, hp_vis = proj_ok(active_fr.hammer_pos)
						if hp_sp and hp_vis then
							Render.Circle(hp_sp, 18, Color(255, 196, 82, line_a), 2.2, 0, 1.0, false, 24)
							Render.FilledCircle(hp_sp, 3.5, Color(255, 220, 120, line_a), 0, 1.0, 16)
						end
					end
				end
			end
			end
		end
	end
end

function H.farm_spot_creeps(me, spot)
	local all, a_list, b_list = {}, {}, {}
	local jc_get = JungleCampsManager and JungleCampsManager.get_camp_by_creep
	local mp = Entity.GetAbsOrigin(me)
	local seen = {}
	local function consider_creep(u)
		if not u or seen[u] then return end
		seen[u] = true
		if Entity.IsAlive(u) and NPC.IsNeutral(u) and not NPC.IsWaitingToSpawn(u) and (not Entity.IsDormant(u) or NPC.IsVisible(u)) then
			local p = Entity.GetAbsOrigin(u)
			if p and (not mp or H.dist2d(p, mp) <= 2200) then
				local da = H.dist2d(p, spot.camp_a)
				local db = H.dist2d(p, spot.camp_b)
				local dw = H.dist2d(p, spot.wall_center)
				local in_ba = H.farm_point_in_box(p, spot.camp_a_box, 240)
				local in_bb = H.farm_point_in_box(p, spot.camp_b_box, 240)
				if dw <= 1120 or da <= 660 or db <= 660 or in_ba or in_bb then
					local side = nil
					if jc_get then
						local jc = jc_get(JungleCampsManager, u)
						if jc and jc.position_ then
							local dca = H.dist2d(jc.position_, spot.camp_a)
							local dcb = H.dist2d(jc.position_, spot.camp_b)
							if dca <= 380 and dca <= dcb then
								side = "a"
							elseif dcb <= 380 then
								side = "b"
							end
						end
					end
					if not side then
						if (in_ba or da <= 660) and (not in_bb or da <= db + 40) and da <= db + 40 then
							side = "a"
						elseif in_bb or db <= 660 then
							side = "b"
						end
					end
					local active_near = (dw <= 560) and (NPC.HasModifier(u, "modifier_invoker_ice_wall_slow_debuff") or NPC.IsAttacking(u) or NPC.IsRunning(u))
					if side == "a" or side == "b" or active_near then
						all[#all + 1] = u
					end
					if side == "a" then
						a_list[#a_list + 1] = u
					elseif side == "b" then
						b_list[#b_list + 1] = u
					end
				end
			end
		end
	end
	for _, u in ipairs(Entity.GetUnitsInRadius(me, 2200, Enum.TeamType.TEAM_ENEMY, false, true) or {}) do
		consider_creep(u)
	end
	for _, u in ipairs(NPCs.GetAll() or {}) do
		consider_creep(u)
	end
	if JungleCreepsManager and type(JungleCreepsManager.list) == "table" then
		for _, rec in ipairs(JungleCreepsManager.list) do
			if rec and rec.ref and not rec.marked_dead and rec.visible_ then
				consider_creep(rec.ref)
			end
		end
	end
	return { all = all, a = a_list, b = b_list }
end

function H.farm_wall_hits_creeps(spot, camp_creeps)
	if not spot or not camp_creeps or #camp_creeps == 0 then return false end
	local wcx, wcy = spot.wall_center.x, spot.wall_center.y
	local fx, fy = spot.fx, spot.fy
	local wrx, wry = -fy, fx
	for _, u in ipairs(camp_creeps) do
		if Entity.IsAlive(u) then
			local up = Entity.GetAbsOrigin(u)
			if up then
				local dx, dy = up.x - wcx, up.y - wcy
				local al = math.abs(dx * wrx + dy * wry)
				local pe = math.abs(dx * fx + dy * fy)
				local ranged = NPC.IsRanged(u) and ((NPC.GetAttackRange(u) or 0) >= 350)
				if (ranged and al <= 565 and pe <= 96) or ((not ranged) and al <= 595 and pe <= 108) then
					return true
				end
			end
		end
	end
	return false
end

function H.farm_ranged_pull_pos(me, spot, info)
	local mp = Entity.GetAbsOrigin(me)
	if not mp or not spot or not info or not info.all then return nil end
	local wcx, wcy = spot.wall_center.x, spot.wall_center.y
	local fx, fy = spot.fx, spot.fy
	local wrx, wry = -fy, fx
	local need = {}
	local cx, cy = 0, 0
	for _, u in ipairs(info.all) do
		if Entity.IsAlive(u) and NPC.IsRanged(u) then
			local creep_r = NPC.GetAttackRange(u) or 0
			if creep_r >= 300 and not NPC.HasModifier(u, "modifier_invoker_ice_wall_slow_debuff") then
				local up = Entity.GetAbsOrigin(u)
				if up then
					local d_u = H.dist2d(up, mp)
					local aggroed = (d_u <= creep_r + 220) or NPC.IsAttacking(u) or NPC.IsRunning(u)
					if aggroed then
						local dx_m, dy_m, dl_m = H.norm2d(mp.x - up.x, mp.y - up.y)
						local step = math.max(0, dl_m - creep_r)
						local sx = up.x + dx_m * step
						local sy = up.y + dy_m * step
						local al = math.abs((sx - wcx) * wrx + (sy - wcy) * wry)
						local pe = math.abs((sx - wcx) * fx + (sy - wcy) * fy)
						if al > 545 or pe > 82 then
							need[#need + 1] = { up = up, r = creep_r }
							cx = cx + up.x
							cy = cy + up.y
						end
					end
				end
			end
		end
	end
	if #need == 0 then return nil end
	cx = cx / #need
	cy = cy / #need
	local adx, ady, adl = H.norm2d(mp.x - cx, mp.y - cy)
	if adl <= 1 then adx, ady = -fx, -fy end
	local away_ang = math.atan(ady, adx)
	local best_pt, best_sc, best_hits = nil, -1e9, 0
	for _, dist_back in ipairs({ 215, 180, 250, 145 }) do
		for _, da in ipairs({ 0, 0.35, -0.35, 0.70, -0.70, 1.05, -1.05 }) do
			local ang = away_ang + da
			local px = mp.x + math.cos(ang) * dist_back
			local py = mp.y + math.sin(ang) * dist_back
			local pz = H.ground_z(px, py, mp.z)
			local pt = Vector(px, py, pz)
			if math.abs(pz - mp.z) <= 84 and H.dist2d(pt, spot.wall_center) <= 520 and H.farm_stand_clear(pt) then
				if not Trees or not Trees.InRadius or #Trees.InRadius(pt, 34, true) == 0 then
					local path_ok = true
					for _, t in ipairs({ 0.33, 0.67 }) do
						local mx = mp.x + (px - mp.x) * t
						local my = mp.y + (py - mp.y) * t
						local mz = H.ground_z(mx, my, mp.z)
						local mpt = Vector(mx, my, mz)
						if math.abs(mz - mp.z) > 84 or not H.farm_point_traversable(mpt) or (Trees and Trees.InRadius and #Trees.InRadius(mpt, 30, true) > 0) then
							path_ok = false
							break
						end
					end
					if path_ok then
						local hits = 0
						for _, rec in ipairs(need) do
							local dx2, dy2, dl2 = H.norm2d(px - rec.up.x, py - rec.up.y)
							local step2 = math.max(0, dl2 - rec.r)
							local sx2 = rec.up.x + dx2 * step2
							local sy2 = rec.up.y + dy2 * step2
							local al2 = math.abs((sx2 - wcx) * wrx + (sy2 - wcy) * wry)
							local pe2 = math.abs((sx2 - wcx) * fx + (sy2 - wcy) * fy)
							if al2 <= 575 and pe2 <= 98 then
								hits = hits + 1
							end
						end
						if hits > 0 then
							local sc = hits * 500 + H.dist2d(pt, Vector(cx, cy, mp.z)) * 0.40 - dist_back * 0.35 - math.abs(da) * 25
							if sc > best_sc then
								best_sc = sc
								best_pt = pt
								best_hits = hits
							end
						end
					end
				end
			end
		end
	end
	if best_hits > 0 then
		return best_pt
	end
	return nil
end

function H.farm_interrupt_threat(me, creeps, ref_pos)
	if not creeps or #creeps == 0 or not ref_pos then return nil end
	local defs = {
		{ name = "mud_golem_hurl_big_boulder", kind = "boulder", def_r = 820, prio = 5 },
		{ name = "mud_golem_hurl_boulder", kind = "boulder", def_r = 820, prio = 4 },
		{ name = "enraged_wildkin_hurricane", kind = "push", def_r = 460, prio = 2 },
		{ name = "centaur_khan_war_stomp", kind = "stomp", def_r = 275, prio = 1 },
		{ name = "ogre_bruiser_ogre_smash", kind = "stomp", def_r = 260, prio = 1 },
	}
	local best = nil
	for _, u in ipairs(creeps) do
		if Entity.IsAlive(u) and not NPC.IsStunned(u) and not NPC.IsSilenced(u) then
			local up = Entity.GetAbsOrigin(u)
			if up then
				local in_combat = NPC.HasModifier(u, "modifier_invoker_ice_wall_slow_debuff") or NPC.IsAttacking(u) or NPC.IsRunning(u)
				local d = H.dist2d(up, ref_pos)
				for _, td in ipairs(defs) do
					local ab = NPC.GetAbility(u, td.name)
					if ab and Ability.GetCooldown(ab) <= 1.8 then
						local mc = Ability.GetManaCost(ab) or 0
						if (NPC.GetMana(u) or 0) >= mc then
							local ar = (Ability.GetCastRange(ab) or 0)
							local rng = td.def_r
							if td.kind == "net" or td.kind == "push" then
								rng = math.max(td.def_r, ar + 40)
							end
							if d <= rng + 45 then
								local casting = Ability.IsInAbilityPhase(ab) == true
								if (in_combat or casting) and (not best or td.prio > best.prio or (td.prio == best.prio and d < best.dist)) then
									best = { unit = u, kind = td.kind, range = rng, dist = d, prio = td.prio, casting = casting }
								end
							end
						end
					end
				end
			end
		end
	end
	return best
end

function H.farm_camp_already_pulled(me, camp_creeps, camp_pos, camp_box, spot)
	if not camp_creeps or #camp_creeps == 0 then return false end
	local mp = Entity.GetAbsOrigin(me)
	local d_camp_st = H.dist2d(camp_pos, spot.stand)
	local d_camp_me = mp and H.dist2d(camp_pos, mp) or 9999
	for _, u in ipairs(camp_creeps) do
		if Entity.IsAlive(u) then
			if NPC.HasModifier(u, "modifier_invoker_ice_wall_slow_debuff") then
				return true
			end
			local up = Entity.GetAbsOrigin(u)
			if up then
				if mp and NPC.IsAttacking(u) and H.dist2d(up, mp) <= 620 then
					return true
				end
				if NPC.IsRunning(u) and not H.farm_point_in_box(up, camp_box, 95) and H.dist2d(up, camp_pos) > 260 then
					if H.dist2d(up, spot.stand) < d_camp_st - 90 or (mp and H.dist2d(up, mp) < d_camp_me - 90) then
						return true
					end
				end
			end
		end
	end
	return false
end

function H.farm_best_hammer_pos(me, spot, creeps_info, cast_r, mh_first)
	local mp = Entity.GetAbsOrigin(me)
	local max_r = math.max(200, (cast_r or 600) - 15)
	local ax = spot.stand.x + spot.fx * 115
	local ay = spot.stand.y + spot.fy * 115
	local d_anc = math.sqrt((ax - mp.x) ^ 2 + (ay - mp.y) ^ 2)
	if d_anc > max_r then
		local nx, ny, dl = H.norm2d(ax - mp.x, ay - mp.y)
		if dl > 1 then
			ax = mp.x + nx * max_r
			ay = mp.y + ny * max_r
		end
	end
	local anchor = Vector(ax, ay, H.ground_z(ax, ay, spot.stand.z))
	local both_vis = (#(creeps_info.a or {}) > 0) and (#(creeps_info.b or {}) > 0)
	if not both_vis then
		return anchor, #(creeps_info.all or {})
	end

	local focus_pt = mh_first and spot.stand or mp
	local lead = mh_first and 1.85 or 1.15
	local preds = {}
	for _, u in ipairs(creeps_info.all or {}) do
		local up = Entity.GetAbsOrigin(u)
		if up and Entity.IsAlive(u) then
			local slowed = NPC.HasModifier(u, "modifier_invoker_ice_wall_slow_debuff")
			local ms = slowed and 90 or (NPC.GetMoveSpeed(u) or 290)
			local is_r = NPC.IsRanged(u)
			local stop_d = is_r and math.min(480, (NPC.GetAttackRange(u) or 340)) or 110
			local dx, dy, dl = H.norm2d(focus_pt.x - up.x, focus_pt.y - up.y)
			local px, py = up.x, up.y
			if dl > stop_d + 15 then
				local step = math.min(dl - stop_d, ms * lead)
				px = up.x + dx * step
				py = up.y + dy * step
			end
			local is_a = false
			for _, au in ipairs(creeps_info.a or {}) do
				if au == u then is_a = true break end
			end
			preds[#preds + 1] = {
				x = px,
				y = py,
				z = up.z,
				w = (Entity.GetMaxHealth(u) or 0) >= 900 and 1.6 or 1.0,
				side = is_a and 1 or 2,
			}
		end
	end

	local rad2 = 385 * 385
	local function eval_cand(cand)
		local w_sum, cnt, ha, hb = 0, 0, 0, 0
		for _, p in ipairs(preds) do
			local ddx, ddy = p.x - cand.x, p.y - cand.y
			if ddx * ddx + ddy * ddy <= rad2 then
				w_sum = w_sum + p.w
				cnt = cnt + 1
				if p.side == 1 then ha = ha + 1 else hb = hb + 1 end
			end
		end
		return w_sum, cnt, ha, hb
	end

	local anc_w, anc_cnt, anc_ha, anc_hb = eval_cand(anchor)
	local cands = {}
	local function push_cand(cx, cy, cz)
		local dax, day = cx - anchor.x, cy - anchor.y
		local da_len = math.sqrt(dax * dax + day * day)
		if da_len > 220 then
			cx = anchor.x + (dax / da_len) * 220
			cy = anchor.y + (day / da_len) * 220
		end
		local d_me = math.sqrt((cx - mp.x) ^ 2 + (cy - mp.y) ^ 2)
		if d_me > max_r then
			local nx, ny, dl = H.norm2d(cx - mp.x, cy - mp.y)
			if dl <= 1 then return end
			cx = mp.x + nx * max_r
			cy = mp.y + ny * max_r
		end
		cands[#cands + 1] = Vector(cx, cy, H.ground_z(cx, cy, cz or anchor.z))
	end

	if spot.wall_stand then
		push_cand(spot.wall_stand.x, spot.wall_stand.y, spot.wall_stand.z)
	end
	push_cand(spot.stand.x, spot.stand.y, spot.stand.z)
	push_cand(spot.wall_center.x, spot.wall_center.y, spot.wall_center.z)
	if #preds >= 2 then
		for i = 1, #preds - 1 do
			for j = i + 1, #preds do
				if preds[i].side ~= preds[j].side then
					push_cand((preds[i].x + preds[j].x) * 0.5, (preds[i].y + preds[j].y) * 0.5, preds[i].z)
				end
			end
		end
	end

	local best_pos = anchor
	local best_sc = anc_w
	local best_cnt = anc_cnt
	if anc_ha == 0 or anc_hb == 0 then
		for _, cand in ipairs(cands) do
			local w_sum, cnt, ha, hb = eval_cand(cand)
			if ha > 0 and hb > 0 and w_sum >= anc_w - 0.2 then
				local sc = w_sum - H.dist2d(cand, anchor) / 600
				if sc > best_sc then
					best_sc = sc
					best_pos = cand
					best_cnt = cnt
				end
			end
		end
		if best_cnt == 0 and #preds > 0 then
			local r_best_w = 0
			for i = 1, #preds do
				local pr = preds[i]
				local px, py = pr.x, pr.y
				local d_me = math.sqrt((px - mp.x) ^ 2 + (py - mp.y) ^ 2)
				if d_me > max_r then
					local nx, ny, dl = H.norm2d(px - mp.x, py - mp.y)
					if dl > 1 then
						px = mp.x + nx * max_r
						py = mp.y + ny * max_r
					end
				end
				local cand = Vector(px, py, H.ground_z(px, py, pr.z or anchor.z))
				local w_sum, cnt = eval_cand(cand)
				if w_sum > r_best_w then
					r_best_w = w_sum
					best_pos = cand
					best_cnt = cnt
				end
			end
		end
	end
	return best_pos, best_cnt
end

function H.farm_los_clear(from_pt, to_pt)
	if not from_pt or not to_pt then return false end
	local fz = from_pt.z or 128
	local tz = to_pt.z or fz
	if fz < tz - 48 or (fz - tz) > 180 then return false end
	local seg_len = H.dist2d(from_pt, to_pt)
	if seg_len <= 95 then return true end
	local max_t = math.max(0.45, (seg_len - 105) / seg_len)
	local steps = math.max(3, math.min(8, math.floor((seg_len - 95) / 60)))
	for i = 1, steps do
		local t = (i / (steps + 1)) * max_t
		local sx = from_pt.x + (to_pt.x - from_pt.x) * t
		local sy = from_pt.y + (to_pt.y - from_pt.y) * t
		local sz = H.ground_z(sx, sy, tz)
		if sz > fz + 48 then
			return false
		end
		if Trees and Trees.InRadius then
			local trs = Trees.InRadius(Vector(sx, sy, sz), 34, true)
			if type(trs) == "table" and #trs > 0 then
				return false
			end
		end
	end
	return true
end

function H.farm_best_aggro_point(camp_pos, camp_box, stand_pos, hero_pos, atk_r)
	if not camp_pos then return nil end
	local h_ref = hero_pos or stand_pos or camp_pos
	local s_ref = stand_pos or camp_pos
	local dx, dy, d_cs = H.norm2d(s_ref.x - camp_pos.x, s_ref.y - camp_pos.y)
	if d_cs <= 1 then dx, dy = 1, 0 end
	local base_ang = math.atan(dy, dx)
	local cz = camp_pos.z or H.ground_z(camp_pos.x, camp_pos.y, 128)
	local c_pts = {}
	if camp_box and camp_box.min and camp_box.max then
		local x0, x1 = camp_box.min.x, camp_box.max.x
		local y0, y1 = camp_box.min.y, camp_box.max.y
		local ix0 = x0 + (x1 - x0) * 0.25
		local ix1 = x0 + (x1 - x0) * 0.75
		local iy0 = y0 + (y1 - y0) * 0.25
		local iy1 = y0 + (y1 - y0) * 0.75
		c_pts[1] = Vector(ix0, iy0, H.ground_z(ix0, iy0, cz))
		c_pts[2] = Vector(ix1, iy0, H.ground_z(ix1, iy0, cz))
		c_pts[3] = Vector(ix0, iy1, H.ground_z(ix0, iy1, cz))
		c_pts[4] = Vector(ix1, iy1, H.ground_z(ix1, iy1, cz))
	end
	local max_r = math.min(math.max(380, (atk_r or 600) - 45), 555)
	for _, r in ipairs({ max_r, 500, 440, 380, 320 }) do
		local best_pt, best_sc = nil, math.huge
		for k = 0, 23 do
			local ang = base_ang + k * 0.26179939
			local px = camp_pos.x + math.cos(ang) * r
			local py = camp_pos.y + math.sin(ang) * r
			local pz = H.ground_z(px, py, cz)
			if pz >= cz - 48 and pz <= cz + 165 then
				local pt = Vector(px, py, pz)
				if not H.farm_point_in_box(pt, camp_box, 35)
					and H.farm_stand_clear(pt)
					and (not Trees or not Trees.InRadius or #Trees.InRadius(pt, 38, true) == 0)
					and H.farm_los_clear(pt, camp_pos)
				then
					local box_clear = 0
					for _, cp in ipairs(c_pts) do
						if H.farm_los_clear(pt, cp) then
							box_clear = box_clear + 1
						end
					end
					local sc = H.dist2d(pt, h_ref) * 0.35 + H.dist2d(pt, s_ref) * 0.65 - box_clear * 55
					if sc < best_sc then
						best_sc = sc
						best_pt = pt
					end
				end
			end
		end
		if best_pt then
			return best_pt
		end
	end
	local fb_pt, fb_sc = nil, math.huge
	for _, r in ipairs({ 480, 420, 360, 310 }) do
		for k = 0, 23 do
			local ang = base_ang + k * 0.26179939
			local px = camp_pos.x + math.cos(ang) * r
			local py = camp_pos.y + math.sin(ang) * r
			local pz = H.ground_z(px, py, cz)
			if pz >= cz - 48 and pz <= cz + 165 then
				local pt = Vector(px, py, pz)
				if not H.farm_point_in_box(pt, camp_box, 25)
					and H.farm_stand_clear(pt)
					and (not Trees or not Trees.InRadius or #Trees.InRadius(pt, 34, true) == 0)
				then
					local t_cnt = 0
					for _, t in ipairs({ 0.25, 0.50, 0.72 }) do
						local sx = px + (camp_pos.x - px) * t
						local sy = py + (camp_pos.y - py) * t
						local sz = H.ground_z(sx, sy, cz)
						if sz > pz + 48 then
							t_cnt = t_cnt + 10
						elseif Trees and Trees.InRadius and #Trees.InRadius(Vector(sx, sy, sz), 40, true) > 0 then
							t_cnt = t_cnt + 1
						end
					end
					local sc = t_cnt * 1000 + H.dist2d(pt, h_ref) * 0.35 + H.dist2d(pt, s_ref) * 0.65
					if sc < fb_sc then
						fb_sc = sc
						fb_pt = pt
					end
				end
			end
		end
	end
	if fb_pt then
		return fb_pt
	end
	return H.copy_vec(camp_pos)
end

function H.farm_camp_visibility(camp_pos, camp_box)
	if not FogOfWar or type(FogOfWar.IsPointVisible) ~= "function" or not camp_pos then
		return nil, false, nil
	end
	local cz = (camp_pos.z or 128) + 24
	local center_vis = FogOfWar.IsPointVisible(Vector(camp_pos.x, camp_pos.y, cz)) == true
	if not center_vis then
		return false, false, camp_pos
	end
	local pts = {}
	if camp_box and camp_box.min and camp_box.max then
		local x0, x1 = camp_box.min.x, camp_box.max.x
		local y0, y1 = camp_box.min.y, camp_box.max.y
		local ix0 = x0 + (x1 - x0) * 0.25
		local ix1 = x0 + (x1 - x0) * 0.75
		local iy0 = y0 + (y1 - y0) * 0.25
		local iy1 = y0 + (y1 - y0) * 0.75
		pts[1] = Vector(ix0, iy0, H.ground_z(ix0, iy0, camp_pos.z) + 24)
		pts[2] = Vector(ix1, iy0, H.ground_z(ix1, iy0, camp_pos.z) + 24)
		pts[3] = Vector(ix0, iy1, H.ground_z(ix0, iy1, camp_pos.z) + 24)
		pts[4] = Vector(ix1, iy1, H.ground_z(ix1, iy1, camp_pos.z) + 24)
	else
		pts[1] = Vector(camp_pos.x - 85, camp_pos.y, cz)
		pts[2] = Vector(camp_pos.x + 85, camp_pos.y, cz)
		pts[3] = Vector(camp_pos.x, camp_pos.y - 85, cz)
		pts[4] = Vector(camp_pos.x, camp_pos.y + 85, cz)
	end
	for _, pt in ipairs(pts) do
		if FogOfWar.IsPointVisible(pt) ~= true then
			return true, false, pt
		end
	end
	return true, true, nil
end

function H.farm_set_orbs(me, desired, now)
	if not desired then return end
	if state.invoke_q or H.is_hero_channelling(me) then return end
	if now < (state.manual_pause_until or 0) or now < (state.orb_manual_pause_until or 0) then return end
	if H.queue_len() >= 3 then return end
	local lv = state.orb_lv or H.orb_levels(me)
	if (lv[desired] or 0) <= 0 then return end
	if now - (state.last_orb_press_at or 0) < 0.03 then return end
	local cur = H.active_orbs(me)
	local same = 0
	for _, o in ipairs(cur) do
		if o == desired then same = same + 1 end
	end
	if same >= 3 then return end
	local orb_ab = NPC.GetAbility(me, K.ORBS[desired])
	if orb_ab and Ability.GetLevel(orb_ab) > 0 then
		Ability.CastNoTarget(orb_ab, false, false, false, "ivp_farm_orb")
		if state.last_orb_kind ~= desired then
			state.last_orb_kind = desired
			state.last_orb_kind_at = now
		end
		state.last_orb_press_at = now
	end
end

function H.tick_ice_wall_farm(me, in_combo, now)
	local key_mode = ui.iw_farm_key_mode:Get()
	if in_combo then
		state.farm_run = nil
		state.farm_toggle_on = false
		return
	end
	if key_mode == 0 then
		state.farm_toggle_on = false
		if Input.IsInputCaptured() or not ui.iw_farm_key:IsDown() then
			state.farm_run = nil
			return
		end
	else
		if not Input.IsInputCaptured() and ui.iw_farm_key:IsPressed() then
			if state.farm_toggle_on then
				state.farm_toggle_on = false
				state.farm_run = nil
				return
			else
				state.farm_toggle_on = true
			end
		end
		if not state.farm_toggle_on then
			state.farm_run = nil
			return
		end
	end
	if NPC.IsStunned(me) or NPC.IsSilenced(me) then return end
	if H.is_ss_priority_active(now) then return end

	H.ensure_farm_spots(now)
	local spots = state.farm_spots
	if not spots or #spots == 0 then
		if key_mode == 1 then state.farm_toggle_on = false end
		return
	end

	local mp = Entity.GetAbsOrigin(me)
	local atk_r = (NPC.GetAttackRange(me) or 600) + (NPC.GetAttackRangeBonus(me) or 0)
	local fr = state.farm_run
	if fr and key_mode == 1 and ((now - (fr.started_at or now)) >= 24.0 or (fr.spot and fr.spot.stand and H.dist2d(mp, fr.spot.stand) > 1500)) then
		state.farm_toggle_on = false
		state.farm_run = nil
		return
	end
	if not fr then
		local best_spot, best_d = nil, math.huge
		local max_pick = math.max(1200, ui.iw_farm_range:Get())
		for _, spot in ipairs(spots) do
			local d = H.dist2d(mp, spot.stand)
			if d <= max_pick then
				local has_cr = H.farm_spot_has_alive_creeps(me, spot, now)
				local sc = d - (has_cr and 350 or 0)
				if sc < best_d then
					best_d = sc
					best_spot = spot
				end
			end
		end
		if not best_spot then
			if key_mode == 1 then state.farm_toggle_on = false end
			return
		end

		local info = H.farm_spot_creeps(me, best_spot)
		local hammer_ready = false
		if ui.iw_farm_hammer:Get() then
			for _, hid in ipairs({ "starforge", "meteor_hammer" }) do
				if H.can_cast_action(me, hid, false) then
					hammer_ready = true
					break
				end
			end
		end
		local skip_a_wall = best_spot.wall_aggros_a == true and (#info.a == 0 or H.farm_wall_hits_creeps(best_spot, info.a))
		local skip_b_for_wall = best_spot.wall_aggros_b == true and (#info.b == 0 or H.farm_wall_hits_creeps(best_spot, info.b))
		local aggro_queue = {}
		if ui.iw_farm_auto_aggro:Get() then
			local pull_a = (not skip_a_wall) and (not H.farm_camp_already_pulled(me, info.a, best_spot.camp_a, best_spot.camp_a_box, best_spot))
			local pull_b = (not skip_b_for_wall) and (not H.farm_camp_already_pulled(me, info.b, best_spot.camp_b, best_spot.camp_b_box, best_spot))
			if pull_a and pull_b then
				local ta = H.farm_interrupt_threat(me, info.a, best_spot.stand)
				local tb = H.farm_interrupt_threat(me, info.b, best_spot.stand)
				local a_boulder = ta and ta.kind == "boulder"
				local b_boulder = tb and tb.kind == "boulder"
				local a_first = true
				if best_spot.is_dire_tri or best_spot.is_dire_mid_rock then
					a_first = (best_spot.camp_a.y < best_spot.camp_b.y)
				elseif a_boulder ~= b_boulder then
					a_first = not a_boulder
				else
					a_first = H.dist2d(best_spot.camp_a, best_spot.stand) >= H.dist2d(best_spot.camp_b, best_spot.stand)
				end
				if a_first then
					aggro_queue = {
						{ side = "a", pos = best_spot.camp_a, box = best_spot.camp_a_box },
						{ side = "b", pos = best_spot.camp_b, box = best_spot.camp_b_box },
					}
				else
					aggro_queue = {
						{ side = "b", pos = best_spot.camp_b, box = best_spot.camp_b_box },
						{ side = "a", pos = best_spot.camp_a, box = best_spot.camp_a_box },
					}
				end
			elseif pull_a then
				aggro_queue = { { side = "a", pos = best_spot.camp_a, box = best_spot.camp_a_box } }
			elseif pull_b then
				aggro_queue = { { side = "b", pos = best_spot.camp_b, box = best_spot.camp_b_box } }
			end
		end
		local ord = ui.iw_farm_hammer_order:Get()
		local uses_wall_aggro = skip_a_wall or skip_b_for_wall
		local threat_now = H.farm_interrupt_threat(me, info.all, best_spot.stand)
		local mh_first = hammer_ready and (not uses_wall_aggro) and (ord == 1 or (ord == 0 and best_spot.is_dire_mid_rock == true and (not threat_now or (threat_now.kind ~= "boulder" and not threat_now.casting))))
		local init_phase = (#aggro_queue > 0) and "aggro" or "move_stand"
		local init_dst = best_spot.stand
		if init_phase == "move_stand" and H.dist2d(mp, init_dst) <= 22 then
			init_phase = mh_first and "cast_hammer_first" or "turn_wall"
		end
		fr = {
			spot = best_spot,
			phase = init_phase,
			aggro_queue = aggro_queue,
			aggro_idx = 1,
			aggro_started_at = now,
			aggro_cmd_at = nil,
			aggro_target = nil,
			aggro_empty_since = nil,
			aggro_vantage = nil,
			vantage_reached = false,
			pull_pos = nil,
			camp_vis_since = nil,
			box_vis_since = nil,
			vis_hold_sent = false,
			move_stand_started_at = (init_phase == "move_stand") and now or nil,
			mh_first = mh_first,
			hammer_done = false,
			hammer_pos = nil,
			hammer_cast_at = nil,
			hammer_max_wait = nil,
			hammer_ent = nil,
			hammer_cd_before = 0,
			hammer_saw_channel = false,
			hammer_retried = false,
			wait_creeps_until = nil,
			wall_held_at = nil,
			wall_cast_sent_at = nil,
			wall_first_sent_at = nil,
			wall_cd_before = 0,
			step_wall_until = nil,
			step_wall_after = nil,
			step_wall_wait_mh = nil,
			finish_entered_at = (init_phase == "finish") and now or nil,
			finish_empty_since = nil,
			waiting_stun = false,
			bait_until = nil,
			bait_started_at = nil,
			started_at = now,
			last_order_at = 0,
			held = false,
		}
		state.farm_run = fr
	end

	local spot = fr.spot
	local allow_inv = ui.iw_farm_auto_invoke:Get()
	if (fr.phase == "aggro" or fr.phase == "move_stand" or fr.phase == "turn_wall") and allow_inv then
		if not state.invoke_q and not H.is_invoked(me, K.SPELLS.ice_wall.ability) and not H.is_hero_channelling(me) then
			H.queue_invoke(me, "ice_wall", false)
		end
	end

	if not state.invoke_q
		and not (fr.phase == "turn_wall" and fr.wall_held_at ~= nil)
		and fr.phase ~= "wait_hammer_first"
		and fr.phase ~= "wait_hammer_after"
		and (H.is_invoked(me, K.SPELLS.ice_wall.ability) or not allow_inv or fr.phase == "finish")
	then
		local orb_target = spot.stand
		local d_st_orb = H.dist2d(mp, orb_target)
		local desired_orb = ((fr.phase == "aggro") or (fr.phase == "move_stand" and not fr.hammer_done and d_st_orb > 55)) and "W" or "E"
		H.farm_set_orbs(me, desired_orb, now)
	end

	if fr.phase == "aggro" then
		local item = fr.aggro_queue and fr.aggro_queue[fr.aggro_idx] or nil
		if not item then
			fr.phase = "move_stand"
			fr.move_stand_started_at = now
			fr.last_order_at = 0
		else
			local info = H.farm_spot_creeps(me, spot)
			local cur_creeps = (item.side == "a") and info.a or info.b
			local d_camp = H.dist2d(mp, item.pos)
			local center_vis, box_vis, hidden_pt = nil, false, nil
			if #cur_creeps > 0 then
				fr.aggro_empty_since = nil
				fr.camp_vis_since = nil
				fr.box_vis_since = nil
				fr.vis_hold_sent = false
			else
				center_vis, box_vis, hidden_pt = H.farm_camp_visibility(item.pos, item.box)
				if center_vis == true then
					fr.camp_vis_since = fr.camp_vis_since or now
					if box_vis == true then
						fr.box_vis_since = fr.box_vis_since or now
					else
						fr.box_vis_since = nil
					end
				else
					fr.camp_vis_since = nil
					fr.box_vis_since = nil
					fr.vis_hold_sent = false
				end
				if (d_camp <= 285 and math.abs(mp.z - item.pos.z) <= 80)
					or (center_vis == true and d_camp <= 380 and math.abs(mp.z - item.pos.z) <= 80)
				then
					fr.aggro_empty_since = fr.aggro_empty_since or now
				else
					fr.aggro_empty_since = nil
				end
			end
			local confirmed_empty = (fr.box_vis_since ~= nil and (now - fr.box_vis_since) >= 0.22 and d_camp <= atk_r + 220)
				or (fr.aggro_empty_since ~= nil and (now - fr.aggro_empty_since) >= 0.24)
			local launched = fr.aggro_cmd_at and (state.last_atk_launch_at or 0) >= fr.aggro_cmd_at
			local pulled = H.farm_camp_already_pulled(me, cur_creeps, item.pos, item.box, spot)
			local done_cur = launched or pulled or confirmed_empty or ((now - (fr.aggro_started_at or now)) >= 6.8)
			if done_cur then
				fr.aggro_idx = fr.aggro_idx + 1
				fr.aggro_cmd_at = nil
				fr.aggro_target = nil
				fr.aggro_empty_since = nil
				fr.aggro_vantage = nil
				fr.vantage_reached = false
				fr.camp_vis_since = nil
				fr.box_vis_since = nil
				fr.vis_hold_sent = false
				fr.aggro_started_at = now
				if fr.aggro_idx > #fr.aggro_queue then
					fr.phase = "move_stand"
					fr.move_stand_started_at = now
					fr.last_order_at = 0
				end
				return
			end
			if #cur_creeps > 0 then
				local best_u, best_sc = nil, math.huge
				for _, u in ipairs(cur_creeps) do
					local up = Entity.GetAbsOrigin(u)
					if up then
						local d_u = H.dist2d(mp, up)
						local stun_pen = (NPC.GetAbility(u, "mud_golem_hurl_big_boulder")
							or NPC.GetAbility(u, "mud_golem_hurl_boulder")
							or NPC.GetAbility(u, "dark_troll_warlord_ensnare")) and 120 or 0
						if d_u + stun_pen < best_sc then
							best_sc = d_u + stun_pen
							best_u = u
						end
					end
				end
				if best_u then
					local d_u = H.dist2d(mp, Entity.GetAbsOrigin(best_u))
					if d_u <= atk_r + 350 then
						local same_t = (fr.aggro_target == best_u)
						local atk_cd = (same_t and NPC.IsAttacking(me)) and 0.45 or (same_t and 0.22 or 0.02)
						if H.queue_len() < 3 and now - (fr.last_order_at or 0) >= atk_cd then
							local player = Players.GetLocal()
							if player then
								Player.AttackTarget(player, me, best_u, false, false, false, "ivp_farm", false)
								fr.aggro_target = best_u
								fr.last_order_at = now
								if not fr.aggro_cmd_at then
									fr.aggro_cmd_at = now
								end
							end
						end
					elseif H.queue_len() < 3 and now - (fr.last_order_at or 0) >= 0.14 then
						fr.aggro_target = nil
						NPC.MoveTo(me, Entity.GetAbsOrigin(best_u), false, false, false, false, "ivp_farm")
						fr.last_order_at = now
					end
				end
			else
				if not fr.aggro_vantage then
					fr.aggro_vantage = H.farm_best_aggro_point(item.pos, item.box, spot.stand, mp, atk_r)
				end
				if not fr.vantage_reached then
					if (not fr.aggro_vantage)
						or H.dist2d(mp, fr.aggro_vantage) <= 75
						or (center_vis == true and d_camp <= atk_r + 60)
						or (now - (fr.aggro_started_at or now)) >= 2.8
					then
						fr.vantage_reached = true
					end
				end
				if center_vis == true and d_camp <= atk_r + 60 and fr.camp_vis_since and (now - fr.camp_vis_since) < 0.22 then
					if not fr.vis_hold_sent and H.queue_len() < 3 then
						local player = Players.GetLocal()
						if player then
							Player.HoldPosition(player, me, false, false, false, "ivp_farm")
							fr.last_order_at = now
						end
						fr.vis_hold_sent = true
					end
				elseif center_vis == true and box_vis == true and d_camp <= atk_r + 220 then
					if not fr.vis_hold_sent and H.queue_len() < 3 then
						local player = Players.GetLocal()
						if player then
							Player.HoldPosition(player, me, false, false, false, "ivp_farm")
							fr.last_order_at = now
						end
						fr.vis_hold_sent = true
					end
				elseif H.queue_len() < 3 and now - (fr.last_order_at or 0) >= 0.14 then
					fr.aggro_target = nil
					local move_dst
					local min_stop
					if not fr.vantage_reached and fr.aggro_vantage then
						move_dst = fr.aggro_vantage
						min_stop = 60
					else
						move_dst = (center_vis == true and hidden_pt) or item.pos
						min_stop = (center_vis == true) and 340 or 260
					end
					local adx, ady, adl = H.norm2d(mp.x - move_dst.x, mp.y - move_dst.y)
					if adl > min_stop then
						local dst_mv = move_dst
						if min_stop >= 200 and adl > 1 then
							dst_mv = H.clamp_traversable(move_dst, Vector(move_dst.x + adx * min_stop, move_dst.y + ady * min_stop, move_dst.z))
						end
						NPC.MoveTo(me, dst_mv, false, false, false, false, "ivp_farm")
						fr.last_order_at = now
					end
				end
			end
			return
		end
	end

	if fr.phase == "move_stand" then
		fr.held = false
		fr.move_stand_started_at = fr.move_stand_started_at or now
		local move_dst = spot.stand
		local d_st = H.dist2d(mp, move_dst)
		if fr.mh_first and not fr.hammer_done and d_st <= 26 then
			local info = H.farm_spot_creeps(me, spot)
			local th = H.farm_interrupt_threat(me, info.all, mp)
			if th and (th.kind == "boulder" or th.casting) then
				fr.mh_first = false
			else
				fr.phase = "cast_hammer_first"
				fr.wait_creeps_until = now + 0.70
				return
			end
		end
		local arrived = (d_st <= 18) or ((now - fr.move_stand_started_at) >= 0.85 and d_st <= (fr.hammer_done and 105 or 95))
		if arrived then
			local player = Players.GetLocal()
			if player and H.queue_len() < 3 then
				Player.HoldPosition(player, me, false, false, false, "ivp_farm")
				fr.held = true
				fr.last_order_at = now
			end
			fr.phase = fr.mh_first and not fr.hammer_done and "cast_hammer_first" or "turn_wall"
			if fr.phase == "cast_hammer_first" then
				fr.wait_creeps_until = now + 0.70
			else
				fr.turn_started_at = nil
				fr.wall_held_at = nil
				fr.wall_cast_sent_at = nil
				fr.wall_first_sent_at = nil
			end
		elseif now - fr.last_order_at >= 0.14 and H.queue_len() < 3 then
			NPC.MoveTo(me, move_dst, false, false, false, false, "ivp_farm")
			fr.last_order_at = now
		end
		return
	end

	if fr.phase == "cast_hammer_first" then
		if H.is_hero_channelling(me) then
			fr.phase = "wait_hammer_first"
			return
		end
		local info = H.farm_spot_creeps(me, spot)
		local th = H.farm_interrupt_threat(me, info.all, mp)
		if th and (th.kind == "boulder" or th.casting) then
			fr.mh_first = false
			fr.phase = "turn_wall"
			fr.turn_started_at = nil
			fr.wall_held_at = nil
			fr.wall_cast_sent_at = nil
			fr.wall_first_sent_at = nil
			return
		end
		local min_dc = 9999
		local ref_c = spot.wall_stand or spot.wall_center
		for _, u in ipairs(info.all) do
			local up = Entity.GetAbsOrigin(u)
			if up then
				local dc = H.dist2d(up, ref_c)
				if dc < min_dc then min_dc = dc end
			end
		end
		if #info.all > 0 and min_dc > 640 and fr.wait_creeps_until and now < fr.wait_creeps_until then
			return
		end
		for _, hid in ipairs({ "starforge", "meteor_hammer" }) do
			local ok_h, ent_h, def_h = H.can_cast_action(me, hid, false)
			if ok_h and ent_h and def_h then
				local r_h = H.spell_cast_range(me, ent_h, def_h, hid)
				local h_pos = H.farm_best_hammer_pos(me, spot, info, r_h, true)
				fr.hammer_ent = ent_h
				fr.hammer_cd_before = Ability.GetCooldown(ent_h) or 0
				fr.hammer_saw_channel = false
				fr.hammer_retried = false
				Ability.CastPosition(ent_h, h_pos, false, false, false, "ivp_farm", false)
				state.last_cast_at = now
				fr.hammer_pos = h_pos
				fr.hammer_cast_at = now
				fr.phase = "wait_hammer_first"
				return
			end
		end
		fr.mh_first = false
		fr.phase = "turn_wall"
		fr.turn_started_at = nil
		fr.wall_held_at = nil
		fr.wall_cast_sent_at = nil
		fr.wall_first_sent_at = nil
		return
	end

	if fr.phase == "wait_hammer_first" then
		if H.is_hero_channelling(me) then
			fr.hammer_saw_channel = true
			return
		end
		local cd_started = fr.hammer_ent ~= nil and (Ability.GetCooldown(fr.hammer_ent) or 0) > (fr.hammer_cd_before or 0) + 0.5
		if not fr.hammer_saw_channel and not cd_started and fr.hammer_cast_at and (now - fr.hammer_cast_at) < 0.55 then
			return
		end
		if fr.hammer_saw_channel or cd_started then
			fr.hammer_done = true
		else
			fr.hammer_done = false
			fr.mh_first = false
		end
		fr.phase = "turn_wall"
		fr.turn_started_at = nil
		fr.wall_held_at = nil
		fr.wall_cast_sent_at = nil
		fr.wall_first_sent_at = nil
		fr.wall_cd_before = 0
	end

	if H.is_hero_channelling(me) then return end

	if fr.phase == "turn_wall" then
		local function advance_after_wall(wait_before_mh)
			local next_ph = (ui.iw_farm_hammer:Get() and not fr.hammer_done) and "cast_hammer_after" or "finish"
			local info_w = H.farm_spot_creeps(me, spot)
			local pull_pt = H.farm_ranged_pull_pos(me, spot, info_w)
			if pull_pt then
				fr.phase = "step_into_wall"
				fr.pull_pos = pull_pt
				fr.step_wall_until = now + 0.95
				fr.step_wall_after = next_ph
				fr.step_wall_wait_mh = wait_before_mh or 0.08
				fr.last_order_at = 0
			elseif next_ph == "cast_hammer_after" then
				fr.phase = "cast_hammer_after"
				fr.hammer_at = now + (wait_before_mh or 0.06)
				fr.hammer_max_wait = now + 1.35
			else
				fr.phase = "finish"
				fr.finish_entered_at = now
				fr.finish_empty_since = nil
			end
		end
		local iw_ab = NPC.GetAbility(me, K.SPELLS.ice_wall.ability)
		if not fr.wall_first_sent_at and iw_ab then
			fr.wall_cd_before = Ability.GetCooldown(iw_ab) or 0
		end
		if iw_ab and Ability.GetCooldown(iw_ab) > math.max(0.5, (fr.wall_cd_before or 0) + 0.5) then
			advance_after_wall(0.08)
			return
		end

		if H.has_quas_scepter(me) then
			local ok, ent = H.can_cast_action(me, "ice_wall", allow_inv)
			if ok and ent then
				if H.is_invoked(me, K.SPELLS.ice_wall.ability) then
					if not fr.wall_cast_sent_at or (now - fr.wall_cast_sent_at) >= 0.35 then
						local aim_v = (spot.strip_mid and spot.strip_mid[4] and spot.strip_mid[7])
							and { start_pos = spot.strip_mid[4], end_pos = spot.strip_mid[7] }
							or nil
						H.cast_order(me, "ice_wall", nil, spot.wall_center, aim_v)
						state.last_cast_at = now
						fr.wall_cast_sent_at = now
						fr.wall_first_sent_at = fr.wall_first_sent_at or now
					end
					if fr.wall_first_sent_at and (now - fr.wall_first_sent_at) >= 1.25 then
						advance_after_wall(0.08)
					end
				elseif allow_inv and not state.invoke_q then
					H.queue_invoke(me, "ice_wall", false)
				end
			else
				advance_after_wall(0.15)
			end
			return
		end

		local d_st = H.dist2d(mp, spot.stand)
		local max_st_d = fr.hammer_done and 135 or 110
		if not fr.wall_cast_sent_at and not fr.wall_held_at and d_st > max_st_d then
			fr.phase = "move_stand"
			fr.move_stand_started_at = now
			fr.held = false
			fr.turn_started_at = nil
			fr.wall_held_at = nil
			fr.wall_cast_sent_at = nil
			fr.wall_first_sent_at = nil
			return
		end
		if state.invoke_q or not H.is_invoked(me, K.SPELLS.ice_wall.ability) then
			if not fr.held and NPC.IsRunning(me) and H.queue_len() < 2 then
				local player = Players.GetLocal()
				if player then
					Player.HoldPosition(player, me, false, false, false, "ivp_farm")
					fr.held = true
				end
			end
			if allow_inv and not state.invoke_q then
				H.queue_invoke(me, "ice_wall", false)
			end
			return
		end
		local ok, ent = H.can_cast_action(me, "ice_wall", false)
		if not ok or not ent then
			advance_after_wall(0.15)
			return
		end
		if not fr.turn_started_at then
			fr.turn_started_at = now
		end
		local hfx, hfy = H.hero_forward_2d(me)
		local dot = (hfx and hfy) and (hfx * spot.fx + hfy * spot.fy) or -1
		local turn_el = now - fr.turn_started_at
		if not fr.wall_cast_sent_at and dot < 0.985 and not (turn_el >= 0.35 and dot >= 0.960) and not (turn_el >= 0.75 and dot >= 0.920) and turn_el < 1.05 then
			fr.held = false
			fr.wall_held_at = nil
			if now - fr.last_order_at >= 0.08 and H.queue_len() < 4 then
				local creep_close = false
				for _, u in ipairs(Entity.GetUnitsInRadius(me, 140, Enum.TeamType.TEAM_ENEMY, false, true) or {}) do
					if Entity.IsAlive(u) and NPC.IsNeutral(u) then
						creep_close = true
						break
					end
				end
				H.turn_hero_to(me, spot.fx, spot.fy, now, "ivp_farm", 28, (not creep_close) and turn_el >= 0.36 and dot < 0.90)
				fr.last_order_at = now
			end
			return
		end
		local player = Players.GetLocal()
		if not fr.wall_held_at then
			if player then
				Player.HoldPosition(player, me, false, false, true, "ivp_farm")
				fr.last_order_at = now
			end
			fr.wall_held_at = now
			return
		end
		local held_el = now - fr.wall_held_at
		if held_el < 0.04 or (H.queue_len() > 0 and held_el < 0.12) then
			return
		end
		if not fr.wall_cast_sent_at or (now - fr.wall_cast_sent_at) >= 0.28 then
			Ability.CastNoTarget(ent, false, false, true, "ivp_farm")
			state.last_cast_at = now
			fr.wall_cast_sent_at = now
			fr.wall_first_sent_at = fr.wall_first_sent_at or now
		end
		if fr.wall_first_sent_at and (now - fr.wall_first_sent_at) >= 1.25 then
			advance_after_wall(0.08)
		end
		return
	end

	if fr.phase == "step_into_wall" then
		local dst = fr.pull_pos
		local info_p = H.farm_spot_creeps(me, spot)
		local still_need = dst and H.farm_ranged_pull_pos(me, spot, info_p) ~= nil
		local next_ph = fr.step_wall_after or "finish"
		if not dst or not still_need or H.dist2d(mp, dst) <= 28 or now >= (fr.step_wall_until or 0) then
			fr.pull_pos = nil
			if next_ph == "cast_hammer_after" then
				local player = Players.GetLocal()
				if player and NPC.IsRunning(me) and H.queue_len() < 3 then
					Player.HoldPosition(player, me, false, false, false, "ivp_farm")
					fr.last_order_at = now
				end
				fr.phase = "cast_hammer_after"
				fr.hammer_at = now + (fr.step_wall_wait_mh or 0.08)
				fr.hammer_max_wait = now + 1.35
			else
				fr.phase = "finish"
				fr.finish_entered_at = now
				fr.finish_empty_since = nil
			end
			return
		end
		if H.queue_len() < 3 and now - (fr.last_order_at or 0) >= 0.12 then
			NPC.MoveTo(me, dst, false, false, false, false, "ivp_farm")
			fr.last_order_at = now
		end
		return
	end

	if fr.phase == "cast_hammer_after" then
		if now < (fr.hammer_at or 0) then return end
		if H.queue_len() >= 3 then return end
		local info = H.farm_spot_creeps(me, spot)
		if fr.hammer_max_wait and now < fr.hammer_max_wait and #info.all > 0 then
			local ax = spot.stand.x + spot.fx * 115
			local ay = spot.stand.y + spot.fy * 115
			local function side_min_dist(list)
				local md, any_run = 9999, false
				for _, u in ipairs(list or {}) do
					local up = Entity.GetAbsOrigin(u)
					if up and Entity.IsAlive(u) then
						local dd = math.sqrt((up.x - ax) ^ 2 + (up.y - ay) ^ 2)
						if dd < md then md = dd end
						if dd <= 780 and (NPC.IsRunning(u) or NPC.HasModifier(u, "modifier_invoker_ice_wall_slow_debuff")) then
							any_run = true
						end
					end
				end
				return md, any_run
			end
			if #(info.a or {}) > 0 and #(info.b or {}) > 0 then
				local da_m, run_a = side_min_dist(info.a)
				local db_m, run_b = side_min_dist(info.b)
				if (da_m > 420 and run_a) or (db_m > 420 and run_b) then
					return
				end
			else
				local min_da = side_min_dist(info.all)
				if min_da > 480 then return end
			end
		end
		for _, hid in ipairs({ "starforge", "meteor_hammer" }) do
			local ok_h, ent_h, def_h = H.can_cast_action(me, hid, false)
			if ok_h and ent_h and def_h then
				local r_h = H.spell_cast_range(me, ent_h, def_h, hid)
				local th = H.farm_interrupt_threat(me, info.all, mp)
				if th and th.casting then
					fr.bait_started_at = fr.bait_started_at or now
					fr.bait_until = math.min(fr.bait_started_at + 0.55, now + 0.35)
					if now < fr.bait_until then
						fr.waiting_stun = true
						return
					end
				end
				fr.waiting_stun = false
				local h_pos = H.farm_best_hammer_pos(me, spot, info, r_h, false)
				fr.hammer_ent = ent_h
				fr.hammer_cd_before = Ability.GetCooldown(ent_h) or 0
				fr.hammer_saw_channel = false
				fr.hammer_retried = false
				Ability.CastPosition(ent_h, h_pos, false, false, false, "ivp_farm", false)
				state.last_cast_at = now
				fr.hammer_pos = h_pos
				fr.hammer_cast_at = now
				fr.phase = "wait_hammer_after"
				return
			end
		end
		fr.waiting_stun = false
		fr.phase = "finish"
		fr.finish_entered_at = now
		fr.finish_empty_since = nil
		return
	end

	if fr.phase == "wait_hammer_after" then
		if H.is_hero_channelling(me) then
			fr.hammer_saw_channel = true
			return
		end
		local cd_started = fr.hammer_ent ~= nil and (Ability.GetCooldown(fr.hammer_ent) or 0) > (fr.hammer_cd_before or 0) + 0.5
		if not fr.hammer_saw_channel and not cd_started and fr.hammer_cast_at then
			local el = now - fr.hammer_cast_at
			if el < 0.32 then return end
			if not fr.hammer_retried and el < 0.55 and fr.hammer_pos and fr.hammer_ent and Ability.GetCooldown(fr.hammer_ent) <= 0.05 and H.queue_len() < 3 then
				fr.hammer_retried = true
				Ability.CastPosition(fr.hammer_ent, fr.hammer_pos, false, false, false, "ivp_farm", false)
				fr.hammer_cast_at = now
				return
			end
			if el < 0.55 then return end
		end
		fr.hammer_done = true
		fr.phase = "finish"
		fr.finish_entered_at = now
		fr.finish_empty_since = nil
		return
	end

	if fr.phase == "finish" or fr.phase == "done" then
		fr.finish_entered_at = fr.finish_entered_at or now
		if not ui.iw_farm_finish_atk:Get() then
			if key_mode == 1 and (now - fr.finish_entered_at) >= 0.30 then
				state.farm_toggle_on = false
				state.farm_run = nil
			end
			return
		end
		if H.queue_len() >= 2 then return end
		local info = H.farm_spot_creeps(me, spot)
		local best_u, best_sc = nil, -1e9
		for _, u in ipairs(info.all) do
			local up = Entity.GetAbsOrigin(u)
			if up then
				local d_u = H.dist2d(mp, up)
				if d_u <= atk_r + 180 then
					local slowed = NPC.HasModifier(u, "modifier_invoker_ice_wall_slow_debuff")
					local hp = Entity.GetHealth(u) or 0
					local sc = (slowed and 0 or 500) + hp - d_u * 0.25
					if sc > best_sc then
						best_sc = sc
						best_u = u
					end
				end
			end
		end
		if not best_u then
			if key_mode == 1 and (now - fr.finish_entered_at) >= 1.25 then
				fr.finish_empty_since = fr.finish_empty_since or now
				if now - fr.finish_empty_since >= 0.55 then
					state.farm_toggle_on = false
					state.farm_run = nil
				end
			end
			return
		end
		fr.finish_empty_since = nil
		if best_u and (not NPC.IsAttacking(me) or (now - (fr.last_order_at or 0) >= 0.28)) then
			local player = Players.GetLocal()
			if player then
				Player.AttackTarget(player, me, best_u, false, false, false, "ivp_farm", false)
				fr.last_order_at = now
			end
		end
	end
end

function H.ss_raw_damage(me, target)
	local elv = (state.orb_lv and state.orb_lv.E) or 0
	if elv <= 0 then return 0 end
	local dmg = 135 + 40 * H.clamp(elv, 1, 9)
	local spell_amp = (NPC.GetModifierProperty(me, Enum.ModifierFunction.MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE) or 0)
		+ (NPC.GetModifierPropertyHighest(me, Enum.ModifierFunction.MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE_UNIQUE) or 0)
	local out_amp = NPC.GetModifierProperty(me, Enum.ModifierFunction.MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE) or 0
	local mult = H.clamp(1 + spell_amp / 100, 0, 4.0) * H.clamp(1 + out_amp / 100, 0, 4.0)
	if target and Entity.IsNPC(target) and not Entity.IsDormant(target) then
		local inc = NPC.GetModifierProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE) or 0
		mult = mult * H.clamp(1 + inc / 100, 0.1, 3.0)
	end
	return dmg * mult
end

function H.ss_split_count(me, pos, target)
	if not pos then return 1 end
	local my_team = Entity.GetTeamNum(me)
	local cnt = 0
	for _, u in ipairs(NPCs.InRadius(pos, 240, my_team, Enum.TeamType.TEAM_ENEMY, false, true) or {}) do
		if u and Entity.IsAlive(u) and not Entity.IsDormant(u)
			and not NPC.IsWaitingToSpawn(u) and not NPC.IsStructure(u)
			and (Entity.IsHero(u) or NPC.IsCreep(u))
			and not NPC.HasState(u, Enum.ModifierState.MODIFIER_STATE_INVULNERABLE)
		then
			local up = Entity.GetAbsOrigin(u)
			if up and H.dist2d(pos, up) <= 185 then
				cnt = cnt + 1
			end
		end
	end
	return math.max(1, cnt)
end

function H.medusa_shield_params(target)
	if not target or not Entity.IsNPC(target) or NPC.GetUnitName(target) ~= "npc_dota_hero_medusa" then
		return nil, nil
	end
	local ms_ab = NPC.GetAbility(target, "medusa_mana_shield")
	local absorb_pct = ms_ab and Ability.GetLevelSpecialValueFor(ms_ab, "absorption_pct") or 98
	if not absorb_pct or absorb_pct <= 0 then absorb_pct = 98 end
	local absorb = H.clamp(absorb_pct / 100, 0.5, 0.99)
	local lvl = math.max(1, (NPC.GetCurrentLevel and NPC.GetCurrentLevel(target)) or 1)
	local dpm_base = 2.0 + 0.1 * (lvl - 1)
	local dpm_api = ms_ab and Ability.GetLevelSpecialValueFor(ms_ab, "damage_per_mana") or 0
	local dpm = math.max(dpm_base, dpm_api or 0)
	return absorb, dpm
end

function H.apply_medusa_mana_shield(target, hp_eff, delay_s, mana_override, regen_override)
	local absorb, dpm = H.medusa_shield_params(target)
	if not absorb then
		return hp_eff
	end
	local d_s = math.max(0, delay_s or 0)
	local cur_m = mana_override
	if cur_m == nil then
		cur_m = math.max(0, NPC.GetMana(target) or 0)
	end
	local m_reg = regen_override
	if m_reg == nil then
		m_reg = math.max(0, (NPC.GetManaRegen and NPC.GetManaRegen(target)) or 0)
	end
	local max_m = math.max(cur_m, NPC.GetMaxMana(target) or cur_m)
	local est_m = math.min(max_m, cur_m + m_reg * d_s)
	local max_absorb = est_m * dpm
	local bleed_lethal = hp_eff / math.max(0.01, 1 - absorb)
	return math.min(bleed_lethal, hp_eff + max_absorb)
end

function H.ss_eff_hp(target, delay_s)
	local hp = Entity.GetHealth(target)
	local d_s = delay_s or 1.7
	local regen = NPC.GetHealthRegen and NPC.GetHealthRegen(target) or 0
	local bar = NPC.GetBarriers and NPC.GetBarriers(target) or nil
	local b_all = (bar and bar.all and bar.all.current) or 0
	local tr = state.enemies and state.enemies[target] or nil
	local now = GameRules.GetGameTime()
	if tr and (tr.ice_blast_end or 0) > now then
		local ib_rem = tr.ice_blast_end - now
		local overlap = math.min(d_s, ib_rem)
		local reg_part = math.max(0, d_s - overlap) * math.max(0, regen)
		local dot_ticks = math.max(0, math.floor(overlap) - 0.5)
		local mr = NPC.GetMagicalArmorValue and (NPC.GetMagicalArmorValue(target) or 0.25) or 0.25
		local dot_dmg = dot_ticks * (tr.ice_blast_dps or 0) * math.max(0, 1 - mr)
		local shatter = 0
		if ib_rem >= d_s - 0.05 and (tr.ice_blast_kill_pct or 0) > 0 then
			local mhp = Entity.GetMaxHealth(target) or 0
			shatter = mhp * (tr.ice_blast_kill_pct / 100)
		end
		return H.apply_medusa_mana_shield(target, math.max(1, hp + reg_part + math.max(0, b_all) - dot_dmg - shatter), d_s)
	end
	return H.apply_medusa_mana_shield(target, hp + math.max(0, regen) * d_s + math.max(0, b_all), d_s)
end

function H.find_fountain_pos(me, want_enemy)
	if not me then return nil end
	local my_team = Entity.GetTeamNum(me)
	local fc = state.fountain_cache
	if fc and fc.team == my_team then
		local cached = want_enemy and fc.en or fc.my
		if cached then return cached end
		local now = GameRules.GetGameTime()
		if fc.at and now >= fc.at and (now - fc.at) < 2.0 then
			return nil
		end
	end
	local now = GameRules.GetGameTime()
	local my_pos = fc and fc.team == my_team and fc.my or nil
	local en_pos = fc and fc.team == my_team and fc.en or nil
	for _, u in ipairs(NPCs.GetAll() or {}) do
		if u and Entity.IsAlive(u) then
			local un = NPC.GetUnitName(u)
			if un and (un == "dota_fountain" or un:find("fountain")) then
				local up = Entity.GetAbsOrigin(u)
				if up then
					if Entity.GetTeamNum(u) == my_team then
						my_pos = H.copy_vec(up)
					else
						en_pos = H.copy_vec(up)
					end
					if my_pos and en_pos then break end
				end
			end
		end
	end
	state.fountain_cache = { team = my_team, my = my_pos, en = en_pos, at = now }
	return want_enemy and en_pos or my_pos
end

function H.ss_fog_eff_hp(hero, rem, now)
	if not hero or not Entity.IsNPC(hero) or not Entity.IsAlive(hero) then return nil, true end
	if not Entity.IsDormant(hero) then
		return H.ss_eff_hp(hero, rem), false
	end
	local mem = state.enemy_hp_mem[hero]
	if not mem or mem.in_fountain or (now - (mem.at or 0)) > 35.0 then
		return nil, true
	end
	local elapsed = math.max(0, now - mem.at) + math.max(0, rem or 1.7)
	local est_hp = math.min(mem.max_hp, mem.hp + (mem.regen + 1.5) * elapsed) + mem.barrier + 15
	est_hp = H.apply_medusa_mana_shield(hero, est_hp, elapsed, mem.mana or 0, (mem.mana_regen or 0) + 0.5)
	return est_hp, true
end

function H.pos_has_vision(pos)
	if not pos or not FogOfWar or type(FogOfWar.IsPointVisible) ~= "function" then
		return false
	end
	local z = H.ground_z(pos.x, pos.y, pos.z) + 32
	return FogOfWar.IsPointVisible(Vector(pos.x, pos.y, z)) == true
end

function H.resolve_tp_hero(me, tp_s, base_dmg, now)
	local my_f = H.find_fountain_pos(me, false)
	if my_f and tp_s.pos and H.dist2d(my_f, tp_s.pos) <= 1500 then
		return nil, true
	end
	local en_f = H.find_fountain_pos(me, true)
	for _, tp_st in pairs(state.tp_starts) do
		if math.abs((tp_st.created_at or 0) - (tp_s.created_at or 0)) <= 0.45 then
			if en_f and tp_st.pos and H.dist2d(en_f, tp_st.pos) <= 2400 then
				tp_s.from_fountain = true
				if tp_st.hero and state.enemy_hp_mem[tp_st.hero] then
					state.enemy_hp_mem[tp_st.hero].in_fountain = true
				end
			end
		end
	end
	if tp_s.hero and Entity.IsNPC(tp_s.hero) and Entity.IsHero(tp_s.hero) then
		if Entity.IsSameTeam(tp_s.hero, me) then
			return nil, true
		end
		local mem_f = state.enemy_hp_mem[tp_s.hero]
		if mem_f and mem_f.in_fountain then
			tp_s.from_fountain = true
		end
		if not Entity.IsDormant(tp_s.hero) then
			local htr = state.enemies[tp_s.hero]
			if htr and htr.channel_tp and (htr.tp_end or 0) > now then
				tp_s.end_at = htr.tp_end
			end
		end
		return tp_s.hero, false
	end
	for h, htr in pairs(state.enemies) do
		if htr.channel_tp and not htr.dormant and Entity.IsAlive(h) and math.abs((htr.tp_end or 0) - tp_s.end_at) <= 0.95 then
			tp_s.hero = h
			if (htr.tp_end or 0) > now then
				tp_s.end_at = htr.tp_end
			end
			return h, false
		end
	end
	for _, tp_st in pairs(state.tp_starts) do
		if math.abs((tp_st.created_at or 0) - (tp_s.created_at or 0)) <= 0.45 then
			if tp_st.hero and Entity.IsNPC(tp_st.hero) and Entity.IsHero(tp_st.hero) then
				if Entity.IsSameTeam(tp_st.hero, me) then
					return nil, true
				end
				tp_s.hero = tp_st.hero
				return tp_st.hero, false
			elseif tp_st.pos then
				local best_h, best_d, second_d = nil, math.huge, math.huge
				for h, mem in pairs(state.enemy_hp_mem) do
					if Entity.IsNPC(h) and Entity.IsAlive(h) and Entity.IsDormant(h) and not mem.in_fountain and mem.pos then
						local age = now - (mem.at or 0)
						if age <= 30.0 then
							local d = H.dist2d(tp_st.pos, mem.pos)
							if d <= math.max(900, age * 480 + 400) then
								if d < best_d then
									second_d = best_d
									best_d = d
									best_h = h
								elseif d < second_d then
									second_d = d
								end
							end
						end
					end
				end
				if best_h and (second_d == math.huge or best_d < second_d * 0.55) then
					tp_s.hero = best_h
					return best_h, false
				end
			end
		end
	end
	if en_f and tp_s.pos and H.dist2d(en_f, tp_s.pos) <= 1500 then
		local single_h, cnt = nil, 0
		for h, mem in pairs(state.enemy_hp_mem) do
			if Entity.IsNPC(h) and Entity.IsAlive(h) and Entity.IsDormant(h) and not mem.in_fountain then
				if (now - (mem.at or 0)) <= 25.0 and H.apply_medusa_mana_shield(h, mem.hp, 0, mem.mana or 0, 0) <= base_dmg * 1.15 then
					single_h = h
					cnt = cnt + 1
				end
			end
		end
		if cnt == 1 and single_h then
			tp_s.hero = single_h
			return single_h, false
		end
	end
	return nil, false
end

function H.ss_mana_ok(me, min_pct)
	local max_m = math.max(1, NPC.GetMaxMana(me))
	local cur_m = NPC.GetMana(me)
	return cur_m >= 175 and (cur_m / max_m * 100) >= min_pct
end

function H.ss_target_blocked(h)
	local nm = NPC.GetUnitName(h)
	return state.ss_blocked[h] == true or (nm ~= nil and state.ss_blocked[nm] == true)
end

function H.winters_curse_release_time(me, h, tr, now)
	if not tr or (tr.curse_end or 0) <= now then return nil, false end
	local end_t = tr.curse_end
	local exact = tr.curse_exact == true
	if not tr.curse_is_primary then
		local hp = H.target_pos(h, tr)
		local best_d = 800
		if hp then
			for eh, etr in pairs(state.enemies) do
				if etr.curse_is_primary and (etr.curse_end or 0) > now and not etr.dormant and Entity.IsAlive(eh) then
					local ep = H.target_pos(eh, etr)
					if ep then
						local d = H.dist2d(hp, ep)
						if d < best_d then
							best_d = d
							end_t = etr.curse_end
							exact = etr.curse_exact == true
						end
					end
				end
			end
		end
	end
	return end_t, exact
end

function H.has_reincarnation_ready(h)
	if not h or not Entity.IsNPC(h) or not Entity.IsAlive(h) or Entity.IsDormant(h) then return false end
	if NPC.HasItem(h, "item_aegis", true) then
		return true
	end
	local reinc = NPC.GetAbility(h, "skeleton_king_reincarnation")
	if reinc and Ability.GetLevel(reinc) > 0 and Ability.GetCooldown(reinc) <= 0.15 then
		local mc = Ability.GetManaCost(reinc) or 0
		if NPC.GetMana(h) >= mc then
			return true
		end
	end
	return false
end

function H.ss_mode_allows(mode, eff_hp, dmg)
	if mode == 0 then return true end
	if mode == 1 then return dmg >= eff_hp end
	return dmg * 1.35 >= eff_hp
end

function H.short_stun_ss_safe(enemy, tr, short_end, t_lead, now)
	if not enemy or not tr or not short_end or short_end <= now then return false end
	local rem = short_end - now
	if rem < 0.85 then return false end
	local lead = t_lead or 1.75
	local free_t = math.max(0, lead - rem)
	if free_t <= 0.22 then return true end
	if tr.bkb_end and tr.bkb_end > short_end then return false end
	if free_t > 0.65 then return false end
	if H.enemy_has_ready_escape(enemy) then return false end
	local ms = NPC.GetMoveSpeed(enemy) or 320
	return (free_t * ms) <= 155
end

function H.ss_allies_overkilling(me, target, eff_dmg)
	if not ui.ss_anti_overkill:Get() or not target or not Entity.IsNPC(target) or Entity.IsDormant(target) then return false end
	local tp = Entity.GetAbsOrigin(target)
	if not tp then return false end
	local now = GameRules.GetGameTime()
	local tr = state.enemies[target]
	local cyclone_rem = tr and math.max(0, (tr.cyclone_end or 0) - now) or 0
	local hit_win = math.max(0, 1.55 - cyclone_rem)
	if hit_win < 0.35 then return false end

	local my_team = Entity.GetTeamNum(me)
	local hp = Entity.GetHealth(target)
	local bar = NPC.GetBarriers and NPC.GetBarriers(target) or nil
	local phys_bar = ((bar and bar.physical and bar.physical.current) or 0) + ((bar and bar.all and bar.all.current) or 0)
	local hp_phys = H.apply_medusa_mana_shield(target, hp + phys_bar, 0)
	local arm_mult = H.clamp((NPC.GetArmorDamageMultiplier and NPC.GetArmorDamageMultiplier(target)) or 0.72, 0.15, 1.35)
	local lock_rem = tr and math.max(0, math.max(tr.hard_disable_end or 0, tr.disable_end or 0) - now) or 0
	local is_locked = (lock_rem >= 0.45) or (tr ~= nil and (tr.stunned or tr.rooted or tr.is_hex or tr.ice_walled))
	local tgt_ms = (tr and tr.ms) or NPC.GetMoveSpeed(target) or 320
	local can_escape = (not is_locked) and (tr ~= nil) and (tr.ready_escape or tr.ready_dispel)

	local allies, hitting, ally_dmg = 0, 0, 0
	for _, h in ipairs(Heroes.GetAll()) do
		if h ~= me and Entity.GetTeamNum(h) == my_team and Entity.IsAlive(h) and not NPC.IsIllusion(h) then
			if not NPC.IsStunned(h) and not NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_HEXED) and not NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_DISARMED) and not NPC.HasState(h, Enum.ModifierState.MODIFIER_STATE_NIGHTMARED) then
				local ap = Entity.GetAbsOrigin(h)
				local d = ap and H.dist2d(ap, tp) or 9999
				local a_rng = (NPC.GetAttackRange(h) or 150) + (NPC.GetAttackRangeBonus(h) or 0)
				local reach = math.max(380, a_rng + 160)
				if d <= reach then
					local a_ms = math.max(150, NPC.GetMoveSpeed(h) or 300)
					local atk_time = hit_win
					if d > a_rng + 35 then
						if (not is_locked) and (not NPC.IsAttacking(h)) and a_ms < tgt_ms - 25 then
							atk_time = 0
						else
							atk_time = math.max(0, hit_win - (d - a_rng) / a_ms)
						end
					end
					if atk_time > 0.10 then
						allies = allies + 1
						if NPC.IsAttacking(h) then hitting = hitting + 1 end
						local hit_dmg = (NPC.GetTrueDamage(h) or 70) * arm_mult
						local aps = H.clamp((NPC.GetAttacksPerSecond and NPC.GetAttacksPerSecond(h)) or 1.0, 0.4, 4.5)
						local swings = NPC.IsAttacking(h) and (1 + math.floor(math.max(0, atk_time - 0.12) * aps)) or math.floor(atk_time * aps)
						ally_dmg = ally_dmg + hit_dmg * math.max(0, swings)
					end
				end
			end
		end
	end
	if allies == 0 then return false end

	local unit_dmg = 0
	local allies_u = NPCs.InRadius(tp, 750, my_team, Enum.TeamType.TEAM_FRIEND, false, true)
	for _, u in ipairs(allies_u or {}) do
		if u ~= me and not Entity.IsHero(u) and Entity.IsAlive(u) and NPC.IsAttacking(u) then
			local up = Entity.GetAbsOrigin(u)
			if up and (NPC.IsTower(u) or H.dist2d(up, tp) <= 420) then
				local udmg = (NPC.GetTrueDamage(u) or 25) * arm_mult
				unit_dmg = unit_dmg + udmg * math.max(1, math.floor(hit_win * 0.85))
			end
		end
	end

	local hist_dmg = 0
	if tr and tr.hp_hist and #tr.hp_hist >= 2 and (hitting >= 1 or is_locked) then
		local best_old = nil
		for _, smp in ipairs(tr.hp_hist) do
			local dt_h = now - smp.t
			if dt_h >= 0.30 and dt_h <= 1.15 then
				best_old = smp
				break
			end
		end
		if best_old and best_old.hp > hp then
			local recent_dps = (best_old.hp - hp) / (now - best_old.t)
			if recent_dps > 40 then
				hist_dmg = recent_dps * hit_win * 0.72
			end
		end
	end

	local safety = can_escape and 1.45 or ((allies >= 2 or is_locked or hitting >= 1) and 1.05 or 1.35)
	if math.max(ally_dmg + unit_dmg, hist_dmg) >= hp_phys * safety then
		return true
	end
	local dmg = eff_dmg or H.ss_raw_damage(me, target)
	if allies >= 2 and not can_escape and hp_phys <= math.max(160, dmg * 0.42) then
		return true
	end
	return allies >= 1 and hitting >= 1 and not can_escape and hp_phys <= math.max(130, dmg * 0.30)
end

function H.ss_safe_around_me(me, now)
	local r = ui.ss_safety_rad:Get()
	if r <= 0 then return true end
	local mp = Entity.GetAbsOrigin(me)
	for h, tr in pairs(state.enemies) do
		if H.is_target_eligible(h, me) and not tr.dormant then
			local hp = H.target_pos(h, tr)
			if hp and H.dist2d(mp, hp) <= r then
				return false
			end
		end
	end
	return true
end

function H.ss_in_camera(pos)
	if not pos then return false end
	if Humanizer and type(Humanizer.IsInServerCameraBounds) == "function" then
		return Humanizer.IsInServerCameraBounds(pos) == true
	end
	local _, vis = Render.WorldToScreen(pos)
	return vis == true
end

function H.ss_client_cam_pos()
	if Humanizer and type(Humanizer.GetClientCameraPos) == "function" then
		return Humanizer.GetClientCameraPos()
	end
	return nil
end

function H.ss_move_camera(pos)
	if not pos or not Engine or type(Engine.ExecuteCommand) ~= "function" then return false end
	Engine.ExecuteCommand(string.format("dota_camera_set_lookatpos %.0f %.0f", pos.x, pos.y))
	return true
end

function H.ss_target_still_valid(target, kind)
	if not target or kind == "manual" or kind == "boss" or kind == "cata" then
		return true
	end
	if not Entity.IsNPC(target) then
		return false
	end
	local tr = state.enemies[target]
	if kind == "tp" then
		if (tr and tr.dormant) or Entity.IsDormant(target) then
			return true
		end
		return Entity.IsAlive(target) == true
	end
	if kind == "landing" then
		if (tr and tr.dormant) or Entity.IsDormant(target) then
			return false
		end
		if not Entity.IsAlive(target) then
			return (tr ~= nil and tr.landing_kind == "aegis") or NPC.HasModifier(target, "modifier_aegis_reincarnation_debuff") == true
		end
		return true
	end
	if not Entity.IsAlive(target) then
		return false
	end
	if tr and (tr.dormant or tr.invuln or tr.out_of_game) then
		return false
	end
	if not tr and Entity.IsDormant(target) then
		return false
	end
	return true
end

function H.tick_ss_camera(me, now)
	local pend = state.ss_cam_pending_cast
	local sess = state.ss_cam_session
	local function abort_cam_session()
		if ui.ss_cam_return:Get() and sess and sess.return_pos then
			H.ss_move_camera(sess.return_pos)
		end
		state.ss_cam_session = nil
		state.ss_cam_pending_cast = nil
	end
	if pend then
		state.ss_priority_until = math.max(state.ss_priority_until or 0, now + 0.25)
		if (pend.kind ~= "manual" and not ui.ss_enable:Get())
			or H.is_hero_channelling(me)
			or NPC.IsStunned(me)
			or NPC.IsSilenced(me)
			or (H.is_invis_or_fading(me, now) and not ui.ss_in_invis:Get())
			or not H.ss_target_still_valid(pend.target, pend.kind)
		then
			abort_cam_session()
			return
		end
		local cam_ok = H.ss_in_camera(pend.pos)
		local soft_ready = cam_ok or (not ui.ss_cam_only:Get() and now >= (pend.cam_wait_until or (pend.moved_at + 0.32)))
		local timed_out = now >= (pend.moved_at + 0.75)
		local ready_fire = (now >= pend.fire_at) and soft_ready and H.can_issue_auto_order(now)
		if ready_fire then
			state.ss_cam_pending_cast = nil
			local ok_fire = H.cast_ss_or_cata(pend.me, pend.is_cata, pend.pos, pend.target, pend.kind, now, pend.allow_invoke, true)
			if ok_fire and sess then
				sess.return_at = now + 1.75 + ui.ss_cam_return_delay:Get()
			elseif not ok_fire then
				abort_cam_session()
				return
			end
		elseif timed_out then
			abort_cam_session()
			return
		end
	end
	sess = state.ss_cam_session
	if not sess then return end
	if not ui.ss_cam_move:Get() then
		abort_cam_session()
		return
	end
	local cam = H.ss_client_cam_pos()
	if cam and sess.target_pos then
		local d = H.dist2d(cam, sess.target_pos)
		if d <= 450 or H.ss_in_camera(sess.target_pos) then
			sess.settled = true
		elseif sess.settled and d > 700 and (not sess.return_at or now < sess.return_at) then
			state.ss_cam_session = nil
			state.ss_cam_pending_cast = nil
			return
		end
	elseif H.ss_in_camera(sess.target_pos) then
		sess.settled = true
	end
	if sess.return_at then
		if now >= sess.return_at then
			if ui.ss_cam_return:Get() and sess.return_pos then
				H.ss_move_camera(sess.return_pos)
			end
			state.ss_cam_session = nil
			state.ss_cam_pending_cast = nil
		end
	elseif now >= (sess.fail_at or (now + 4.5)) then
		abort_cam_session()
	end
end

function H.cast_ss_or_cata(me, is_cata, pos, target, kind, now, allow_invoke, bypass_cam)
	local ss_ent = NPC.GetAbility(me, "invoker_sun_strike")
	if not ss_ent or Ability.GetCooldown(ss_ent) > 0.05 then
		return false
	end
	local cur_mana = NPC.GetMana(me)
	local inv, _ = H.is_invoked(me, "invoker_sun_strike")
	local inv_ab = NPC.GetAbility(me, "invoker_invoke")
	if inv then
		if not Ability.IsCastable(ss_ent, cur_mana) then
			return false
		end
	else
		if not allow_invoke or not inv_ab or Ability.GetCooldown(inv_ab) > 0.05 or not Ability.IsCastable(inv_ab, cur_mana) then
			return false
		end
		local ss_cost = (Ability.GetManaCost and Ability.GetManaCost(ss_ent)) or 175
		local inv_cost = (Ability.GetManaCost and Ability.GetManaCost(inv_ab)) or 0
		if cur_mana < (ss_cost + inv_cost) then
			return false
		end
	end
	local cam_moved = false
	if not bypass_cam and not is_cata and kind ~= "manual" and pos and not H.ss_in_camera(pos) then
		if not ui.ss_cam_move:Get() then
			if ui.ss_cam_only:Get() then return false end
		elseif state.ss_cam_pending_cast or (now - (state.ss_cam_last_at or -99) < ui.ss_cam_cd:Get()) then
			if ui.ss_cam_only:Get() then return false end
		else
			local before = H.ss_client_cam_pos()
			if H.ss_move_camera(pos) then
				cam_moved = true
				state.ss_cam_last_at = now
				state.ss_cam_session = {
					return_pos = before and H.copy_vec(before) or nil,
					target_pos = H.copy_vec(pos),
					moved_at = now,
					return_at = nil,
					fail_at = now + 4.5,
					settled = false,
				}
				if inv then
					state.ss_cam_pending_cast = {
						me = me,
						is_cata = false,
						pos = H.copy_vec(pos),
						target = target,
						kind = kind,
						allow_invoke = allow_invoke,
						moved_at = now,
						fire_at = now + 0.06,
						cam_wait_until = now + 0.32,
					}
					state.ss_priority_until = math.max(state.ss_priority_until or 0, now + 0.65)
					return true
				end
			elseif ui.ss_cam_only:Get() then
				return false
			end
		end
	end
	state.ss_priority_until = math.max(state.ss_priority_until or 0, now + (inv and 0.55 or 0.85))
	local function cancel_cam()
		if not cam_moved then
			return
		end
		local sess = state.ss_cam_session
		if ui.ss_cam_return:Get() and sess and sess.return_pos then
			H.ss_move_camera(sess.return_pos)
		end
		state.ss_cam_session = nil
		state.ss_cam_pending_cast = nil
	end
	local function do_fire()
		local ent = NPC.GetAbility(me, "invoker_sun_strike")
		if not ent or Ability.GetCooldown(ent) > 0.05 or not Ability.IsCastable(ent, NPC.GetMana(me)) then
			return false
		end
		if H.is_hero_channelling(me) or NPC.IsStunned(me) or NPC.IsSilenced(me) then
			return false
		end
		local t_now = GameRules.GetGameTime()
		if is_cata then
			Ability.CastTarget(ent, me, false, false, true, "ivp_ss")
			H.mark_auto_order_tick()
			state.ss_last_cast_at = t_now
			state.last_cast_at = t_now
			if ui.cata_refresher:Get() then
				state.pending_cata_refresh = { at = t_now + 0.24, expire_at = t_now + 0.90 }
			end
			return true
		end
		if kind ~= "manual" then
			if (t_now - now) > 0.85 then
				return false
			end
			if not H.ss_target_still_valid(target, kind) then
				return false
			end
		end
		local aim = pos
		if target and state.enemies[target] and (kind == "moving" or kind == "manual" or kind == "lasso") then
			local tr = state.enemies[target]
			if not tr.dormant then
				aim = H.sun_strike_aim(me, target, tr, t_now) or aim
			end
		end
		if not aim then return false end
		Ability.CastPosition(ent, aim, false, false, false, "ivp_ss", false)
		H.mark_auto_order_tick()
		if target then
			H.watch_cast_guard("sun_strike", ent, K.SPELLS.sun_strike, target, aim, false, t_now)
		end
		state.ss_last_cast_at = t_now
		state.last_cast_at = t_now
		if state.ss_cam_session and not state.ss_cam_session.return_at then
			state.ss_cam_session.return_at = t_now + 1.75 + ui.ss_cam_return_delay:Get()
		end
		state.active_ss = {
			target = target,
			pos = H.copy_vec(aim),
			cast_at = t_now,
			land_at = t_now + 1.70,
			end_at = t_now + 1.85,
			expire_at = t_now + 1.85,
		}
		if target and kind == "moving" then
			state.ss_shots[#state.ss_shots + 1] = { target = target, fire_at = t_now, check_at = t_now + 2.25, hit = false }
		end
		return true
	end
	if inv then
		local ok_fire = do_fire() == true
		if not ok_fire and cam_moved then
			cancel_cam()
		end
		return ok_fire
	end
	return H.queue_invoke(me, "sun_strike", false, function()
		local t_now = GameRules.GetGameTime()
		if cam_moved and not is_cata and kind ~= "manual" and pos then
			local cam_ready = H.ss_in_camera(pos) or (not ui.ss_cam_only:Get() and t_now >= (now + 0.35))
			if not cam_ready or (t_now - now) < 0.06 or not H.can_issue_auto_order(t_now) then
				state.ss_cam_pending_cast = {
					me = me,
					is_cata = false,
					pos = H.copy_vec(pos),
					target = target,
					kind = kind,
					allow_invoke = false,
					moved_at = now,
					fire_at = math.max(t_now, now + 0.06),
					cam_wait_until = now + 0.35,
				}
				state.ss_priority_until = math.max(state.ss_priority_until or 0, t_now + 0.45)
				return true
			end
		end
		local ok_fire = do_fire() == true
		if not ok_fire and cam_moved then
			cancel_cam()
		end
		return ok_fire
	end, true, cancel_cam)
end

function H.ss_impact_delay(me)
	local ss_ab = me and NPC.GetAbility(me, "invoker_sun_strike") or nil
	local d = ss_ab and Ability.GetLevelSpecialValueFor(ss_ab, "delay") or 0
	return (d and d > 0) and d or 1.70
end

function H.tick_auto_ss(me, in_combo, now)
	for i = #state.ss_shots, 1, -1 do
		local sh = state.ss_shots[i]
		if now >= sh.check_at then
			if not sh.hit and sh.target and state.enemies[sh.target] then
				local tr = state.enemies[sh.target]
				tr.ss_misses = (tr.ss_misses or 0) + 1
				if ui.ss_dodge_pause:Get() and tr.ss_misses >= 2 then
					tr.ss_paused_until = now + 35
				end
			end
			table.remove(state.ss_shots, i)
		end
	end
	for idx, tp_s in pairs(state.tp_spots) do
		if now > tp_s.end_at + 1.0 then
			state.tp_spots[idx] = nil
		end
	end
	for idx, tp_st in pairs(state.tp_starts) do
		if now > tp_st.end_at + 1.0 then
			state.tp_starts[idx] = nil
		end
	end

	if state.pending_cata_refresh then
		local pr = state.pending_cata_refresh
		if now >= pr.expire_at then
			state.pending_cata_refresh = nil
		elseif now >= pr.at and not in_combo and H.queue_len() < 3 and not H.is_hero_channelling(me) and not NPC.IsStunned(me) then
			local ss_ab = NPC.GetAbility(me, "invoker_sun_strike")
			if ss_ab and Ability.GetCooldown(ss_ab) > 2.0 then
				local ok_r, ref_ent = H.can_cast_action(me, "refresher", false, false)
				if ok_r and ref_ent then
					local min_h_r = ui.cata_min_heroes:Get()
					local need_inv_r = not H.is_invoked(me, "invoker_sun_strike")
					local one_way_r = H.clamp(NetChannel.GetAvgLatency() * 0.5, 0.01, 0.08)
					local ss_d_r = H.ss_impact_delay(me)
					local r_lead = ss_d_r + 0.05 + one_way_r + (need_inv_r and 0.14 or 0.0) - (ui.cata_time_offset:Get() or 0)
					local live_cata = H.eval_cata_targets(me, now, r_lead, ui.cata_mode:Get(), false)
					state.pending_cata_refresh = nil
					if live_cata >= min_h_r then
						Ability.CastNoTarget(ref_ent, false, false, false, "ivp_ss")
						state.ss_last_cast_at = now - 0.55
						return
					end
				else
					state.pending_cata_refresh = nil
				end
			elseif ss_ab and Ability.GetCooldown(ss_ab) <= 0.1 then
				state.pending_cata_refresh = nil
			end
		end
	end

	if in_combo or state.farm_run or state.invoke_q or state.pending_cast or state.ss_cam_pending_cast then return end
	if not H.can_issue_auto_order(now) then return end
	local manual_blocked = now < state.manual_pause_until
	local own_torn_active = (now - (state.own_tornado_cast_at or -99)) <= 4.5
	if (manual_blocked and not own_torn_active) or now - (state.ss_last_cast_at or 0) < 0.75 or H.queue_len() >= 3 then return end
	if H.is_hero_channelling(me) or NPC.IsStunned(me) or NPC.IsSilenced(me) then return end
	if H.is_invis_or_fading(me, now) and not ui.ss_in_invis:Get() then return end
	if (state.orb_lv and state.orb_lv.E or 0) <= 0 then return end
	local ss_ab = NPC.GetAbility(me, "invoker_sun_strike")
	if not ss_ab or Ability.GetCooldown(ss_ab) > 0.08 then return end

	local base_dmg = H.ss_raw_damage(me, nil)
	local scep = H.has_scepter(me)
	local ss_delay = H.ss_impact_delay(me)

	if scep and ui.cata_enable:Get() and H.ss_mana_ok(me, ui.cata_min_mana:Get()) and (not manual_blocked or ui.cata_tornado:Get()) then
		local cata_mode = ui.cata_mode:Get()
		local min_h = ui.cata_min_heroes:Get()
		local need_inv_c = not H.is_invoked(me, "invoker_sun_strike")
		local inv_ab_c = NPC.GetAbility(me, "invoker_invoke")
		local can_inv_c = (not need_inv_c) or (ui.cata_self_invoke:Get() and inv_ab_c ~= nil and Ability.GetCooldown(inv_ab_c) <= 0.05)
		local one_way_c = H.clamp(NetChannel.GetAvgLatency() * 0.5, 0.01, 0.08)
		local c_lead = ss_delay + 0.05 + one_way_c + (need_inv_c and 0.14 or 0.0) - (ui.cata_time_offset:Get() or 0)
		local cata_now, cata_future = H.eval_cata_targets(me, now, c_lead, cata_mode, manual_blocked)
		if can_inv_c and cata_future >= min_h and cata_future > cata_now then
			return
		end
		if cata_now >= min_h then
			if H.cast_ss_or_cata(me, true, Entity.GetAbsOrigin(me), nil, "cata", now, ui.cata_self_invoke:Get()) then
				return
			end
		end
	end

	if not ui.ss_enable:Get() then return end
	if scep and not ui.ss_with_scepter:Get() then return end
	if not H.ss_mana_ok(me, ui.ss_min_mana:Get()) then return end
	if not H.ss_safe_around_me(me, now) then return end

	local allow_inv = ui.ss_self_invoke:Get()
	if not manual_blocked and ui.ss_landing:Get() and ui.ss_land_tp:Get() and (next(state.tp_starts) ~= nil or next(state.tp_spots) ~= nil) then
		local need_inv = not H.is_invoked(me, "invoker_sun_strike")
		local one_way = H.clamp(NetChannel.GetAvgLatency() * 0.5, 0.01, 0.08)
		local target_rem = ss_delay + 0.05 + one_way + (need_inv and 0.14 or 0.0) - (ui.ss_time_offset:Get() or 0)
		local my_f = H.find_fountain_pos(me, false)
		local en_f = H.find_fountain_pos(me, true)
		if ui.ss_tp_start:Get() then
			for idx_st, tp_st in pairs(state.tp_starts) do
				if not tp_st.fired and tp_st.pos then
					local near_f = (my_f and H.dist2d(my_f, tp_st.pos) <= 1650) or (en_f and H.dist2d(en_f, tp_st.pos) <= 1650)
					local el_st = now - (tp_st.created_at or now)
					if not near_f and el_st >= 0.10 and el_st <= 0.95 then
						local st_hero = nil
						if tp_st.hero and Entity.IsNPC(tp_st.hero) and Entity.IsHero(tp_st.hero) then
							if Entity.IsSameTeam(tp_st.hero, me) then
								state.tp_starts[idx_st] = nil
							else
								st_hero = tp_st.hero
							end
						else
							local best_h, best_d, second_d = nil, math.huge, math.huge
							for h, mem in pairs(state.enemy_hp_mem) do
								if Entity.IsNPC(h) and Entity.IsAlive(h) and Entity.IsDormant(h) and not mem.in_fountain and mem.pos then
									local age = now - (mem.at or 0)
									if age <= 18.0 then
										local d = H.dist2d(tp_st.pos, mem.pos)
										if d <= math.max(700, age * 460 + 300) then
											if d < best_d then
												second_d = best_d
												best_d = d
												best_h = h
											elseif d < second_d then
												second_d = d
											end
										end
									end
								end
							end
							if best_h and (second_d == math.huge or best_d < second_d * 0.55) then
								tp_st.hero = best_h
								st_hero = best_h
							end
						end
						if st_hero and Entity.IsNPC(st_hero) and Entity.IsAlive(st_hero) and not NPC.IsIllusion(st_hero) and not H.ss_target_blocked(st_hero) and not H.has_reincarnation_ready(st_hero) then
							local htr = state.enemies[st_hero]
							local ch_ok = Entity.IsDormant(st_hero) or (htr ~= nil and htr.channel_tp and (htr.tp_end or 0) > now and (htr.tp_end - now) >= target_rem)
							if ch_ok and not (htr and htr.unkillable) then
								local split = H.ss_split_count(me, tp_st.pos, st_hero)
								local dmg = H.ss_raw_damage(me, st_hero) / split
								local eff, is_fog = H.ss_fog_eff_hp(st_hero, 1.75, now)
								if eff and dmg >= eff and (is_fog or not H.ss_allies_overkilling(me, st_hero, dmg)) then
									if H.cast_ss_or_cata(me, false, tp_st.pos, st_hero, "tp", now, allow_inv) then
										tp_st.fired = true
										for _, tp_s2 in pairs(state.tp_spots) do
											if tp_s2.hero == st_hero or (tp_s2.hero == nil and math.abs((tp_s2.created_at or 0) - (tp_st.created_at or 0)) <= 0.25) then
												tp_s2.fired = true
											end
										end
										return
									end
								end
							end
						end
					end
				end
			end
		end
		for idx, tp_s in pairs(state.tp_spots) do
			if not tp_s.fired and tp_s.pos then
				local tp_hero, is_ally_tp = H.resolve_tp_hero(me, tp_s, base_dmg, now)
				if is_ally_tp then
					state.tp_spots[idx] = nil
				else
					local rem = tp_s.end_at - now
					if rem <= target_rem + 0.04 and rem >= target_rem - 0.18 and (now - tp_s.created_at) >= 0.70 then
						local to_en_fountain = (en_f ~= nil and H.dist2d(en_f, tp_s.pos) <= 1500)
						local tp_visible = H.pos_has_vision(tp_s.pos)
						local need_lethal = ui.ss_land_lethal:Get() or to_en_fountain or (not tp_visible)
						local allow_tp = false
						if tp_s.from_fountain then
							allow_tp = false
						elseif not to_en_fountain and not tp_visible and not ui.ss_tp_start:Get() then
							allow_tp = false
						elseif need_lethal then
							if tp_hero and Entity.IsNPC(tp_hero) and Entity.IsAlive(tp_hero) and not NPC.IsIllusion(tp_hero) and not H.ss_target_blocked(tp_hero) and not H.has_reincarnation_ready(tp_hero) then
								local htr = state.enemies[tp_hero]
								if not (htr and htr.unkillable) then
									local split = H.ss_split_count(me, tp_s.pos, tp_hero)
									local dmg = H.ss_raw_damage(me, tp_hero) / split
									local eff, is_fog = H.ss_fog_eff_hp(tp_hero, rem, now)
									local fog_lane_ok = true
									if (is_fog or not tp_visible) and not to_en_fountain then
										local mem = state.enemy_hp_mem[tp_hero]
										if not mem or (now - (mem.at or 0)) > 8.0 or (en_f and mem.pos and H.dist2d(mem.pos, en_f) <= 2400) then
											fog_lane_ok = false
										end
									end
									if fog_lane_ok and eff and dmg >= eff and (is_fog or not H.ss_allies_overkilling(me, tp_hero, dmg)) then
										allow_tp = true
									end
								end
							end
						else
							if not tp_hero then
								allow_tp = true
							elseif Entity.IsNPC(tp_hero) and Entity.IsAlive(tp_hero) and not NPC.IsIllusion(tp_hero) and not H.ss_target_blocked(tp_hero) and not H.has_reincarnation_ready(tp_hero) then
								local htr = state.enemies[tp_hero]
								if not (htr and htr.unkillable) then
									allow_tp = true
								end
							end
						end
						if allow_tp and H.cast_ss_or_cata(me, false, tp_s.pos, tp_hero, "tp", now, allow_inv) then
							tp_s.fired = true
							return
						end
					end
				end
			end
		end
	end

	local need_inv_s = not H.is_invoked(me, "invoker_sun_strike")
	local one_way_s = H.clamp(NetChannel.GetAvgLatency() * 0.5, 0.01, 0.08)
	local s_lead = ss_delay + 0.05 + one_way_s + (need_inv_s and 0.14 or 0.0) - (ui.ss_time_offset:Get() or 0)
	for h, tr in pairs(state.enemies) do
		if H.is_target_eligible(h, me) and not NPC.IsIllusion(h) and not tr.dormant and not tr.unkillable and not H.ss_target_blocked(h) and not H.has_reincarnation_ready(h) and not (ui.umbrella_synergy:Get() and now < (tr.ext_cast_until or 0)) then
			local pos = H.target_pos(h, tr)
			local raw_dmg = H.ss_raw_damage(me, h)
			local eff = H.ss_eff_hp(h, 1.75)
			local torn_in = H.is_tornado_incoming(h, tr, now)
			local int_pending = now < (tr.interrupt_sent_until or 0)
			local curse_t, curse_exact = H.winters_curse_release_time(me, h, tr, now)
			local curse_block = curse_t ~= nil
			if not manual_blocked and pos and curse_t and curse_exact and H.ss_ally_skill_allowed("winter_wyvern_winters_curse", nil, me) then
				local c_rem = curse_t - now
				if c_rem <= s_lead - 0.08 and c_rem >= 0.85 then
					if ui.ss_landing:Get() or ui.ss_controlled:Get() then
						local split = H.ss_split_count(me, pos, h)
						local dmg = raw_dmg / split
						if (ui.ss_hard_always:Get() or H.ss_mode_allows(ui.ss_ctrl_mode:Get(), eff, dmg)) and not H.ss_allies_overkilling(me, h, dmg) then
							if H.cast_ss_or_cata(me, false, pos, h, "landing", now, allow_inv) then
								return
							end
						end
					end
				end
			end
			if pos and not curse_block then
				if ui.ss_landing:Get() and ui.ss_land_cyclone:Get() and (tr.ss_landing_end or 0) > now and (not manual_blocked or (tr.ss_cyclone_end or 0) > now) then
					local rem = (tr.ss_landing_end or 0) - now
					if rem <= s_lead - 0.04 and rem >= s_lead - 0.26 then
						local land_lethal = ui.ss_land_lethal:Get()
						local int_cand = now < (tr.auto_int_tornado_until or 0) and ui.ss_controlled:Get() and ui.ss_channel:Get() and H.ss_mode_allows(ui.ss_ctrl_mode:Get(), eff, raw_dmg)
						if (not land_lethal) or raw_dmg >= eff or int_cand then
							local split = H.ss_split_count(me, pos, h)
							local dmg = raw_dmg / split
							local int_sync_ok = int_cand and H.ss_mode_allows(ui.ss_ctrl_mode:Get(), eff, dmg)
							if (not land_lethal or dmg >= eff or int_sync_ok) and not H.ss_allies_overkilling(me, h, dmg) then
								if H.cast_ss_or_cata(me, false, pos, h, "landing", now, allow_inv) then
									tr.auto_int_tornado_until = nil
									return
								end
							end
						end
					end
				end

				if not manual_blocked and ui.ss_controlled:Get() and not tr.invuln and not torn_in then
					if (tr.ss_lasso_end or 0) > now then
						local l_aim, l_ok, l_still = H.lasso_ss_aim(me, h, tr, now)
						if l_ok and l_aim then
							local split = H.ss_split_count(me, l_aim, h)
							local dmg = raw_dmg / split
							if not H.ss_allies_overkilling(me, h, dmg)
								and ((l_still and ui.ss_hard_always:Get()) or H.ss_mode_allows(ui.ss_ctrl_mode:Get(), eff, dmg))
							then
								if H.cast_ss_or_cata(me, false, l_aim, h, l_still and "ctrl" or "lasso", now, allow_inv) then
									return
								end
							end
						end
					elseif (tr.forced_move_end or 0) <= now then
						local short_end = math.max(tr.ss_aa_stun_end or 0, tr.ss_nyx_stun_end or 0)
						local cand_hard = ui.ss_hard_always:Get() and ((tr.ss_hard_lock_end or 0) - now) >= 1.55
						local cand_chan = ui.ss_channel:Get() and tr.ss_channel_spell and not tr.channel_tp and not int_pending
						local cand_dis = ((tr.ss_disable_end or 0) - now) >= 1.60
						local cand_short = short_end > now
						if cand_hard or cand_chan or cand_dis or cand_short then
							local ctrl_mode = ui.ss_ctrl_mode:Get()
							if cand_hard or H.ss_mode_allows(ctrl_mode, eff, raw_dmg) then
								local split = H.ss_split_count(me, pos, h)
								local dmg = raw_dmg / split
								local fire_ctrl = cand_hard
									or (cand_chan and H.ss_mode_allows(ctrl_mode, eff, dmg))
									or (cand_dis and H.ss_mode_allows(ctrl_mode, eff, dmg))
									or (cand_short and H.ss_mode_allows(ctrl_mode, eff, dmg) and H.short_stun_ss_safe(h, tr, short_end, s_lead, now))
								if fire_ctrl and not H.ss_allies_overkilling(me, h, dmg) then
									if H.cast_ss_or_cata(me, false, pos, h, "ctrl", now, allow_inv) then
										return
									end
								end
							end
						end
					end
				end

				if not manual_blocked and ui.ss_moving:Get() and raw_dmg >= eff and not tr.invuln and not torn_in and (tr.cyclone_end or 0) <= now and (tr.forced_move_end or 0) <= now then
					local dodge_ok = not ui.ss_dodge_pause:Get() or now >= (tr.ss_paused_until or 0)
					if dodge_ok and now >= (tr.zigzag_until or 0) then
						local steady_ok = (not ui.ss_steady_check:Get()) or H.enemy_motion_steady(tr, now)
						if steady_ok and tr.straight_since and (now - tr.straight_since) >= ui.ss_walk_time:Get() then
							local aim = H.sun_strike_aim(me, h, tr, now)
							if aim then
								local vx_s, vy_s, vlen_s = H.norm2d(tr.vx, tr.vy)
								local spd_s = math.min(vlen_s, (tr.ms and tr.ms > 40) and tr.ms or vlen_s)
								local raw_end = (vlen_s >= 25) and Vector(pos.x + vx_s * spd_s * 1.65, pos.y + vy_s * spd_s * 1.65, pos.z) or aim
								local struct_hit = H.segment_hits_structure(pos, raw_end, now, 28)
									or H.segment_hits_structure(pos, aim, now, 28)
									or H.pos_hits_structure(aim.x, aim.y, H.get_alive_structures(now), 22)
								if not struct_hit then
									local split = H.ss_split_count(me, aim, h)
									local dmg = raw_dmg / split
									if dmg >= eff and not H.ss_allies_overkilling(me, h, dmg) then
										if H.cast_ss_or_cata(me, false, aim, h, "moving", now, allow_inv) then
											return
										end
									end
								end
							end
						elseif tr.idle_since and (now - tr.idle_since) >= ui.ss_idle_time:Get() then
							local split = H.ss_split_count(me, pos, h)
							local dmg = raw_dmg / split
							if dmg >= eff and not H.ss_allies_overkilling(me, h, dmg) then
								if H.cast_ss_or_cata(me, false, pos, h, "moving", now, allow_inv) then
									return
								end
							end
						end
					end
				end
			end
		end
	end

	local want_rosh = ui.ss_roshan:Get()
	local want_torm = ui.ss_tormentor:Get()
	if want_rosh or want_torm then
		if not state._boss_scan_at or now - state._boss_scan_at >= 0.25 then
			state._boss_scan_at = now
			local bmask = (want_rosh and Enum.UnitTypeFlags.TYPE_ROSHAN or 0) | (want_torm and Enum.UnitTypeFlags.TYPE_TORMENTOR or 0)
			for _, u in ipairs(NPCs.GetAll(bmask) or {}) do
				if Entity.IsAlive(u) then
					local is_rosh = want_rosh and NPC.IsRoshan and NPC.IsRoshan(u)
					local is_torm = want_torm and NPC.IsTormentor and NPC.IsTormentor(u)
					if is_rosh or is_torm then
						if Entity.IsDormant(u) then
							state.boss_dps[u] = nil
						else
							local hp = Entity.GetHealth(u)
							local b = state.boss_dps[u]
							if not b then
								state.boss_dps[u] = { hp = hp, at = now, dps = 0 }
							else
								local dt = now - b.at
								if dt > 3.0 then
									state.boss_dps[u] = { hp = hp, at = now, dps = 0 }
								else
									if dt >= 0.20 then
										local inst_dps = math.max(0, (b.hp - hp) / dt)
										b.dps = b.dps * 0.55 + inst_dps * 0.45
										b.hp = hp
										b.at = now
									end
									if b.dps >= 45 and hp > 0 and (hp - b.dps * 1.72) <= base_dmg then
										local bp = Entity.GetAbsOrigin(u)
										if bp and H.cast_ss_or_cata(me, false, bp, nil, "boss", now, allow_inv) then
											return
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end
end

function H.refresh_topbar_rects(me, scr, now)
	local has_any = R.topbar_rects and R.topbar_rects[0] ~= nil
	local ttl = has_any and 3.0 or 0.50
	if (now >= (R.topbar_rects_at or 0)) and (now - (R.topbar_rects_at or 0) < ttl) and R.topbar_rects_w == scr.x then return end
	R.topbar_rects_at = now
	R.topbar_rects_w = scr.x
	R.topbar_rects = {}
	local is_rad = Entity.GetTeamNum(me) == Enum.TeamNum.TEAM_RADIANT
	local mid_x = scr.x * 0.50
	local found = {}
	local seen_x = {}
	local function add_hero_img(img)
		if not img or not img:IsValid() or not img:IsVisible() then return end
		local b = img:GetBounds()
		if not b or not b.w or not b.h or b.w <= 20 or b.h <= 15 or b.y < 0 or b.y >= 140 then return end
		local side_ok = is_rad and (b.x >= mid_x) or (not is_rad and (b.x + b.w) <= mid_x)
		if not side_ok or b.x < 0 or (b.x + b.w) > scr.x then return end
		local kx = math.floor(b.x / 6)
		if not seen_x[kx] then
			seen_x[kx] = true
			found[#found + 1] = { x = b.x, y = b.y, w = b.w, h = b.h }
		end
	end
	local function scan_node(node, depth)
		if not node or not node:IsValid() or depth > 3 then return end
		local n = node:GetChildCount() or 0
		for i = 0, n - 1 do
			local ch = node:GetChild(i)
			if ch and ch:IsValid() and ch:IsVisible() then
				if ch:GetID() == "HeroImage" then
					add_hero_img(ch)
				else
					local hi = ch:FindChildTraverse("HeroImage")
					if hi and hi:IsValid() then
						add_hero_img(hi)
					elseif depth < 3 then
						scan_node(ch, depth + 1)
					end
				end
			end
		end
	end
	local c_names = is_rad
		and { "TopBarDirePlayersContainer", "TopBarDirePlayers" }
		or { "TopBarRadiantPlayersContainer", "TopBarRadiantPlayers" }
	local tb_root = Panorama.GetPanelByPath({ "DotaHud", "Hud", "HUDElements", "topbar" })
	for _, cname in ipairs(c_names) do
		local c = Panorama.GetPanelByPath({ "DotaHud", "Hud", "HUDElements", "topbar", cname })
			or (tb_root and tb_root:FindChildTraverse(cname))
		if c and c:IsValid() then
			scan_node(c, 0)
			if #found >= 5 then break end
		end
	end
	if #found < 5 and tb_root and tb_root:IsValid() then
		local prefix = is_rad and "DirePlayer" or "RadiantPlayer"
		for k = 0, 9 do
			local p = tb_root:FindChildTraverse(prefix .. k)
			if p and p:IsValid() and p:IsVisible() then
				add_hero_img(p:FindChildTraverse("HeroImage") or p)
			end
		end
	end
	table.sort(found, function(a, b) return a.x < b.x end)
	for idx = 1, math.min(5, #found) do
		R.topbar_rects[idx - 1] = found[idx]
	end
end

function H.pretty_hero_name(unit_name)
	if type(unit_name) ~= "string" then return "Hero" end
	local raw = unit_name:gsub("^npc_dota_hero_", "")
	local words = {}
	for w in raw:gmatch("[^_]+") do
		words[#words + 1] = w:sub(1, 1):upper() .. w:sub(2)
	end
	if #words == 0 then return unit_name end
	return table.concat(words, " ")
end

function H.tick_ss_lethal_notif(me, now)
	if not ui.ss_visual:Get() or not ui.ss_notif_enable:Get() then return end
	if not ui.ss_notif_side:Get() and not ui.ss_notif_chat:Get() then return end
	if (state.orb_lv and state.orb_lv.E or 0) <= 0 then return end
	if now - (state.ss_notif_scan_at or 0) < 0.25 then return end
	state.ss_notif_scan_at = now
	local until_raw = ui.ss_notif_until_min:Get()
	if until_raw > 0 then
		local dota_t = (GameRules and GameRules.GetDOTATime and GameRules.GetDOTATime(false, false))
			or math.max(0, now - ((GameRules and GameRules.GetGameStartTime and GameRules.GetGameStartTime()) or 0))
		local turbo_mul = (GameRules and GameRules.GetGameMode and GameRules.GetGameMode() == Enum.GameMode.DOTA_GAMEMODE_TURBO) and 0.5 or 1.0
		if (math.max(0, dota_t) / 60) > (until_raw * turbo_mul) then
			return
		end
	end
	local ss_ab = NPC.GetAbility(me, "invoker_sun_strike")
	if not ss_ab or Ability.GetCooldown(ss_ab) > 0.10 or (NPC.GetMana(me) or 0) < 175 then
		return
	end
	local dur = ui.ss_notif_dur:Get()
	local notif_fn = _G and _G["Notification"]
	local ss_img = H.spell_icon("sun_strike")
	for h, tr in pairs(state.enemies) do
		if H.is_target_eligible(h, me) and not NPC.IsIllusion(h) and not tr.dormant and not tr.unkillable
			and not H.ss_target_blocked(h) and not H.has_reincarnation_ready(h)
			and now >= (state.ss_notif_cd[h] or 0)
		then
			local pos = H.target_pos(h, tr)
			if pos then
				local aim = H.sun_strike_aim(me, h, tr, now) or pos
				local split = H.ss_split_count(me, aim, h)
				local dmg = H.ss_raw_damage(me, h) / split
				local eff = H.ss_eff_hp(h, 1.75)
				if dmg >= eff and not H.ss_allies_overkilling(me, h, dmg) then
					state.ss_notif_cd[h] = now + dur + 6.0
					local un = NPC.GetUnitName(h)
					if ui.ss_notif_side:Get() and type(notif_fn) == "function" then
						notif_fn({
							duration = dur,
							timer = dur,
							hero = un,
							secondary_image = ss_img,
							secondary_text = L("ivp_ss_notif_tag"),
							position = aim,
						})
					end
					if ui.ss_notif_chat:Get() and Chat and type(Chat.Print) == "function" then
						Chat.Print("ConsoleChat", string.format(L("ivp_ss_notif_chat_fmt"), H.pretty_hero_name(un), math.floor(Entity.GetHealth(h) or 0)))
					end
				end
			end
		end
	end
end

function H.draw_ss_assist(me, scr, now)
	if not ui.ss_visual:Get() then return end
	if ui.hide_under_menu:Get() and Menu.Opened() then return end
	if (state.orb_lv and state.orb_lv.E or 0) <= 0 then return end
	local show_hp = ui.ss_lethal_hp:Get()
	local show_ring = ui.ss_predict_ring:Get()
	if not show_hp and not show_ring then return end

	if (not R.ss_assist_cache_at) or R.ss_assist_cache_at < 0 or (now - R.ss_assist_cache_at) >= 0.08 or now < R.ss_assist_cache_at then
		local ss_ab = NPC.GetAbility(me, "invoker_sun_strike")
		local ss_cd = ss_ab and Ability.GetCooldown(ss_ab) or 99
		R.ss_assist_cd = ss_cd
		R.ss_assist_ready = ss_cd <= 0.1 and (NPC.GetMana(me) or 0) >= 175
		local new_cache = {}
		for h, tr in pairs(state.enemies) do
			if H.is_target_eligible(h, me) and not NPC.IsIllusion(h) and not tr.dormant and not tr.unkillable then
				local pos = H.target_pos(h, tr)
				if pos then
					local aim = H.sun_strike_aim(me, h, tr, now, false) or pos
					local split = H.ss_split_count(me, aim, h)
					local dmg = H.ss_raw_damage(me, h) / split
					local eff = H.ss_eff_hp(h, 1.75)
					local hbo = (NPC.GetHealthBarOffset and NPC.GetHealthBarOffset(h, true)) or 210
					hbo = H.clamp(tonumber(hbo) or 210, 140, 360)
					new_cache[h] = {
						aim = aim,
						dmg = dmg,
						eff = eff,
						lethal = dmg >= eff,
						hbo = hbo,
					}
				end
			end
		end
		R.ss_assist_cache = new_cache
		R.ss_assist_cache_at = now
	end

	local ss_cd = R.ss_assist_cd or 99
	local ss_ready = R.ss_assist_ready == true
	local ss_img = H.img(H.spell_icon("sun_strike"))
	local sc = (ui.ss_hp_scale:Get() or 100) / 100
	local icon_sz = math.max(10, math.floor(14 * sc + 0.5))
	local fsz = math.max(9, math.floor(11 * sc + 0.5))
	local pad_x = math.max(4, math.floor(5 * sc + 0.5))
	local pad_y = math.max(2, math.floor(3 * sc + 0.5))
	local ring_style = ui.ss_predict_style:Get()
	local ring_col = ui.ss_predict_color:Get() or Color(255, 112, 68, 215)
	local only_hp_lethal = ui.ss_hp_only_lethal:Get()
	local only_ring_lethal = ui.ss_predict_only_lethal:Get()
	local y_off = ui.ss_hp_off_y:Get() or -38
	local r20 = R.ss_ring_20
	local r12 = R.ss_ring_12

	for h, tr in pairs(state.enemies) do
		if H.is_target_eligible(h, me) and not NPC.IsIllusion(h) and not tr.dormant and not tr.unkillable then
			local rec = R.ss_assist_cache[h]
			if rec then
				local aim = rec.aim
				local dmg = rec.dmg
				local eff = rec.eff
				local lethal = rec.lethal
				if show_ring and (not only_ring_lethal or lethal) then
					local csp, cvis = Render.WorldToScreen(Vector(aim.x, aim.y, aim.z + 10))
					if csp and csp.x >= -360 and csp.x <= scr.x + 360 and csp.y >= -360 and csp.y <= scr.y + 360 then
						if ring_style == 2 then
							for k = 0, 11 do
								local rk = r12 and r12[k]
								local c1, s1 = rk and rk.c1 or math.cos((k / 12) * (math.pi * 2)), rk and rk.s1 or math.sin((k / 12) * (math.pi * 2))
								local c2, s2 = rk and rk.c2 or math.cos(((k + 0.52) / 12) * (math.pi * 2)), rk and rk.s2 or math.sin(((k + 0.52) / 12) * (math.pi * 2))
								local sp1 = Render.WorldToScreen(Vector(aim.x + c1 * 175, aim.y + s1 * 175, aim.z + 10))
								local sp2 = Render.WorldToScreen(Vector(aim.x + c2 * 175, aim.y + s2 * 175, aim.z + 10))
								if sp1 and sp2 then
									Render.PolyLine({ sp1, sp2 }, ring_col, 2.0)
								end
							end
						else
							local pts = {}
							local pts_ok = true
							for k = 0, 20 do
								local rk = r20 and r20[k]
								local c, s = rk and rk.c or math.cos((k / 20) * (math.pi * 2)), rk and rk.s or math.sin((k / 20) * (math.pi * 2))
								local sp_r = Render.WorldToScreen(Vector(aim.x + c * 175, aim.y + s * 175, aim.z + 10))
								if not sp_r then pts_ok = false; break end
								pts[k + 1] = sp_r
							end
							if pts_ok then
								if ring_style == 1 then
									Render.PolyLine(pts, Color(ring_col.r, ring_col.g, ring_col.b, math.max(20, math.floor(ring_col.a * 0.30))), 4.5)
									Render.PolyLine(pts, ring_col, 1.8)
									if cvis then
										Render.FilledCircle(csp, 3.0, ring_col)
									end
								else
									Render.PolyLine(pts, ring_col, 2.0)
								end
							end
						end
					end
				end

				if show_hp and (not only_hp_lethal or lethal) then
					local pos = H.target_pos(h, tr)
					if pos then
						local sp, vis = Render.WorldToScreen(Vector(pos.x, pos.y, pos.z + rec.hbo))
						if vis and sp then
							local txt, bg_c, bd_c, fg_c
							if lethal and ss_ready then
								txt = "LETHAL"
								bg_c = Color(16, 48, 26, 228)
								bd_c = Color(95, 235, 130, 245)
								fg_c = Color(125, 250, 160, 255)
							elseif lethal then
								txt = ss_cd > 0.1 and string.format("LETHAL %.0fs", math.ceil(ss_cd)) or "LETHAL"
								bg_c = Color(42, 30, 14, 224)
								bd_c = Color(255, 195, 90, 225)
								fg_c = Color(255, 215, 130, 255)
							else
								txt = string.format("+%d", math.max(1, math.ceil(eff - dmg)))
								bg_c = Color(14, 16, 22, 215)
								bd_c = Color(255, 255, 255, 42)
								fg_c = Color(224, 228, 236, 240)
							end
							local tsz = H.text_size(R.font_b, fsz, txt)
							local gap = math.max(3, math.floor(4 * sc + 0.5))
							local bw = pad_x * 2 + (ss_img and (icon_sz + gap) or 0) + tsz.x
							local bh = math.max(icon_sz, tsz.y) + pad_y * 2
							local bx = math.floor(sp.x - bw * 0.5)
							local by = math.floor(sp.y + y_off)
							Render.FilledRect(Vec2(bx, by), Vec2(bx + bw, by + bh), bg_c, 4, Enum.DrawFlags.RoundCornersAll)
							Render.Rect(Vec2(bx, by), Vec2(bx + bw, by + bh), bd_c, 4, Enum.DrawFlags.RoundCornersAll, lethal and 1.4 or 1.0)
							local tx_x = bx + pad_x
							if ss_img then
								local iy = by + math.floor((bh - icon_sz) * 0.5)
								Render.Image(ss_img, Vec2(tx_x, iy), Vec2(icon_sz, icon_sz), Color(255, 255, 255, ss_ready and 255 or 160), 3, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), 0)
								tx_x = tx_x + icon_sz + gap
							end
							Render.Text(R.font_b, fsz, txt, Vec2(tx_x, by + math.floor((bh - tsz.y) * 0.5)), fg_c)
						end
					end
				end
			end
		end
	end
end

function H.draw_auto_ss(me, scr, now)
	local ss_exp = state.active_ss and (state.active_ss.end_at or state.active_ss.expire_at)
	if ui.ss_visual:Get() and ss_exp and state.active_ss.pos and now < ss_exp then
		local pos = state.active_ss.pos
		local c_sp, c_vis = Render.WorldToScreen(Vector(pos.x, pos.y, pos.z + 16))
		if c_sp and c_sp.x >= -360 and c_sp.x <= scr.x + 360 and c_sp.y >= -360 and c_sp.y <= scr.y + 360 then
			local ring = {}
			local ring_ok = true
			for k = 0, 16 do
				local ang = (k / 16) * (math.pi * 2)
				local px, py = pos.x + math.cos(ang) * 175, pos.y + math.sin(ang) * 175
				local sp = Render.WorldToScreen(Vector(px, py, pos.z + 10))
				if not sp then ring_ok = false; break end
				ring[k + 1] = sp
			end
			if ring_ok then
				Render.PolyLine(ring, Color(255, 168, 64, 220), 2.2)
			end
			if c_vis then
				local rem = math.max(0, ss_exp - now)
				local txt = string.format("%.1fs", rem)
				local tsz = H.text_size(R.font_b, 12, txt)
				Render.Text(R.font_b, 12, txt, Vec2(c_sp.x - tsz.x * 0.5, c_sp.y - tsz.y * 0.5), Color(255, 224, 150, 255))
			end
		end
	end

	H.draw_ss_assist(me, scr, now)

	if not ui.ss_quick_bar:Get() then return end
	if ui.hide_under_menu:Get() and Menu.Opened() then return end
	if (state.orb_lv and state.orb_lv.E or 0) <= 0 then return end

	H.refresh_topbar_rects(me, scr, now)
	local cache = R.ss_bar_cache
	if (not cache) or not R.ss_bar_cache_at or R.ss_bar_cache_at < 0 or (now - R.ss_bar_cache_at >= 0.14) or (now < R.ss_bar_cache_at) then
		local enemy_players = {}
		for _, player in ipairs(Players.GetAll()) do
			local ah = Player.GetAssignedHero(player)
			if ah and not Entity.IsSameTeam(me, ah) and Entity.IsHero(ah) and not NPC.IsIllusion(ah) then
				local ts = Player.GetPlayerTeamSlot(player)
				if type(ts) == "number" and ts >= 0 and ts <= 4 then
					enemy_players[#enemy_players + 1] = { hero = ah, slot = ts }
				end
			end
		end
		table.sort(enemy_players, function(a, b) return a.slot < b.slot end)

		local ss_ab = NPC.GetAbility(me, "invoker_sun_strike")
		local ss_cd = ss_ab and Ability.GetCooldown(ss_ab) or 99
		local ss_mana_ok = NPC.GetMana(me) >= 175
		local ss_ready = ss_cd <= 0.1 and ss_mana_ok
		local entries = {}
		for _, ep in ipairs(enemy_players) do
			local h = ep.hero
			local alive = Entity.IsAlive(h)
			local blocked = H.ss_target_blocked(h)
			local tr = state.enemies[h]
			local pos = tr and H.target_pos(h, tr) or (not Entity.IsDormant(h) and Entity.GetAbsOrigin(h) or nil)
			local split = pos and H.ss_split_count(me, pos, h) or 1
			local raw_dmg = H.ss_raw_damage(me, h)
			local dmg = raw_dmg / split
			local eff_hp = alive and H.ss_eff_hp(h, 1.70) or 99999
			local killable = alive and not blocked and ss_ready and dmg >= eff_hp
			local bd_col = Color(255, 255, 255, 38)
			local txt = "SS"
			local txt_col = Color(220, 224, 232, 235)
			if blocked then
				bd_col = Color(232, 82, 82, 220)
				txt = "OFF"
				txt_col = Color(232, 98, 90, 240)
			elseif not alive then
				txt = "--"
				txt_col = Color(130, 134, 142, 165)
			elseif killable then
				bd_col = Color(95, 235, 130, 245)
				txt = split > 1 and ("K/" .. split) or "KILL"
				txt_col = Color(115, 248, 150, 255)
			elseif ss_cd > 0.1 then
				txt = string.format("%ds", math.ceil(ss_cd))
				txt_col = Color(175, 180, 190, 210)
			elseif split > 1 then
				bd_col = Color(255, 196, 110, 175)
				txt = "x/" .. split
				txt_col = Color(255, 210, 130, 240)
			end
			entries[#entries + 1] = {
				hero = h,
				slot = ep.slot,
				alive = alive,
				blocked = blocked,
				killable = killable,
				bd_col = bd_col,
				txt = txt,
				txt_col = txt_col,
			}
		end
		cache = { entries = entries, ss_ready = ss_ready }
		R.ss_bar_cache = cache
		R.ss_bar_cache_at = now
	end
	if not cache.entries or #cache.entries == 0 then return end

	local sc = H.clamp(scr.y / 1080, 0.72, 1.35)
	local fb_pw = 58 * sc
	local fb_gap = 2 * sc
	local fb_cg = 136 * sc
	local fb_ph = 40 * sc
	local fb_tw = fb_pw * 5 + fb_gap * 4
	local on_right = Entity.GetTeamNum(me) == Enum.TeamNum.TEAM_RADIANT
	local fb_x0 = on_right and (scr.x * 0.5 + fb_cg * 0.5) or (scr.x * 0.5 - fb_cg * 0.5 - fb_tw)

	local ss_ready = cache.ss_ready
	local bsc = sc * (ui.ss_quick_scale:Get() / 100)
	local icon_sz = math.max(10, math.floor(14 * bsc))
	local pill_h = math.max(14, math.floor(18 * bsc))
	local pill_w = math.max(38, math.floor(54 * bsc))
	local font_sz = math.max(8, math.floor(10 * bsc))
	local y_off = math.floor(ui.ss_quick_y_off:Get() * sc)
	local ss_img = H.img(H.spell_icon("sun_strike"))

	for _, ep in ipairs(cache.entries) do
		local h = ep.hero
		local slot = ep.slot
		local rect = R.topbar_rects[slot]
		local px, py, pw, ph
		if rect then
			px, py, pw, ph = rect.x, rect.y, rect.w, rect.h
		else
			px = fb_x0 + slot * (fb_pw + fb_gap)
			py = 2 * sc
			pw = fb_pw
			ph = fb_ph
		end
		local x = math.floor(px + (pw - pill_w) * 0.5)
		local y = math.floor(py + ph + y_off)

		local alive = ep.alive
		local blocked = ep.blocked
		local killable = ep.killable
		local hovered = Input.IsCursorInRect(x, y, pill_w, pill_h)
		local bg_col = killable and Color(24, 62, 38, hovered and 245 or 224) or Color(12, 14, 18, hovered and 238 or 218)
		local bd_col = ep.bd_col
		local txt = ep.txt
		local txt_col = ep.txt_col
		if hovered and not blocked and alive and not killable and txt == "SS" then
			bd_col = Color(255, 196, 110, 240)
			txt_col = Color(255, 220, 150, 255)
		end

		Render.FilledRect(Vec2(x, y), Vec2(x + pill_w, y + pill_h), bg_col, 5, Enum.DrawFlags.RoundCornersAll)
		Render.Rect(Vec2(x, y), Vec2(x + pill_w, y + pill_h), bd_col, 5, Enum.DrawFlags.RoundCornersAll, killable and 1.6 or 1.0)
		if ss_img then
			local iy = y + math.floor((pill_h - icon_sz) * 0.5)
			Render.Image(ss_img, Vec2(x + 3, iy), Vec2(icon_sz, icon_sz), Color(255, 255, 255, (alive and not blocked and ss_ready) and 255 or 125), 3, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), (not alive or blocked) and 0.85 or 0)
		end
		local tx = x + 5 + icon_sz
		local tsz = H.text_size(R.font_b, font_sz, txt)
		local ty = y + math.floor((pill_h - tsz.y) * 0.5)
		Render.Text(R.font_b, font_sz, txt, Vec2(tx + math.floor((pill_w - icon_sz - 7 - tsz.x) * 0.5), ty), txt_col)
		H.register_hit(x, y, pill_w, pill_h, "ss_portrait", h)
	end
end

function H.draw_target_ring(me)
	local show_ring = ui.target_indicator:Get()
	local show_tracer = ui.target_tracer and ui.target_tracer:Get()
	if not show_ring and not show_tracer then return end
	local t = state.locked_target
	local now = GameRules.GetGameTime()
	if not H.is_target_fog_valid(t, me, now) then return end
	local tr = state.enemies[t]
	local pos = H.target_pos(t, tr)
	if not pos then return end
	local sp, vis = Render.WorldToScreen(pos)
	local r = ui.target_ind_size:Get() or 22
	local am = (ui.target_ind_alpha:Get() or 100) / 100
	local is_fow = (tr and tr.dormant) == true
	local cr, cg, cb, ca = 242, 178, 72, 220
	if not is_fow then
		local col = ui.target_ind_color:Get()
		cr = (col and col.r) or 232
		cg = (col and col.g) or 98
		cb = (col and col.b) or 90
		ca = (col and col.a) or 210
	end
	if show_tracer and vis and sp then
		local mpos = Entity.GetAbsOrigin(me)
		if mpos then
			local msp, mvis = Render.WorldToScreen(mpos)
			if mvis and msp then
				local dx, dy, len = H.norm2d(sp.x - msp.x, sp.y - msp.y)
				if len > r + 32 then
					local s_pt = Vec2(msp.x + dx * 22, msp.y + dy * 22)
					local e_pt = Vec2(sp.x - dx * (r + 3), sp.y - dy * (r + 3))
					Render.Line(s_pt, e_pt, Color(cr, cg, cb, math.floor(42 * am + 0.5)), 4.0)
					Render.Line(s_pt, e_pt, Color(cr, cg, cb, math.floor(145 * am + 0.5)), 1.5)
					Render.FilledCircle(e_pt, 3.0, Color(cr, cg, cb, math.floor(195 * am + 0.5)))
				end
			end
		end
	end
	if show_ring and vis and sp then
		if is_fow then
			Render.Circle(sp, r, Color(cr, cg, cb, math.floor(ca * am + 0.5)), 2.0, 0, 1.0, false, 32)
			Render.Text(R.font_n, 11, L("ivp_hud_fow"), Vec2(sp.x - 14, sp.y - r - 16), Color(cr, cg, cb, math.floor(240 * am + 0.5)))
		else
			Render.Circle(sp, r, Color(cr, cg, cb, math.floor(ca * am + 0.5)), 2.0, 0, 1.0, false, 32)
		end
	end
end

function H.sync_hero_binds(me)
	local is_invoker = me ~= nil and NPC.GetUnitName(me) == K.HERO_NAME
	local on = ui.enable:Get()
	local show_island = is_invoker and on
	local allow_bind = on and (me == nil or is_invoker)
	local sw_on = allow_bind and ui.switch_enable:Get()
	local sig = (show_island and 1 or 0) + (allow_bind and 2 or 0) + (sw_on and 4 or 0)
	if state.binds_hero_sig == sig then return end
	state.binds_hero_sig = sig
	local binds = {
		ui.combo_key, ui.cursor_key, ui.precast_key, ui.builder_key,
		ui.slot_bind_d, ui.bind_self_ghost, ui.bind_self_alacrity, ui.iw_farm_key,
	}
	for i = 1, K.MAX_SLOTS do
		binds[#binds + 1] = ui.slot_binds[i]
	end
	for _, id in ipairs(K.BIND_SPELLS) do
		binds[#binds + 1] = ui.spell_binds[id]
	end
	for _, b in ipairs(binds) do
		if b then
			b:ShowInBindIsland(show_island)
			b:Disabled(not allow_bind)
		end
	end
	if ui.switch_next then
		ui.switch_next:ShowInBindIsland(show_island and sw_on)
		ui.switch_next:Disabled(not sw_on)
	end
	if ui.switch_prev then
		ui.switch_prev:ShowInBindIsland(show_island and sw_on)
		ui.switch_prev:Disabled(not sw_on)
	end
end

local script = {}

function script.OnUpdate()
	local me = Heroes.GetLocal()
	H.sync_hero_binds(me)
	if not ui.enable:Get() then
		state.is_invoker_active = false
		if state.invoke_q then
			local q = state.invoke_q
			state.invoke_q = nil
			if q.on_fail then q.on_fail("disabled") end
		end
		state.pending_cast = nil
		state.wall_turn = nil
		state.quick_wall = nil
		state.farm_run = nil
		state.farm_toggle_on = false
		return
	end
	if not me or NPC.GetUnitName(me) ~= K.HERO_NAME then
		state.is_invoker_active = false
		return
	end
	state.is_invoker_active = true
	H.load_store()
	H.load_presets()
	H.load_ss_filter_prefs()
	H.load_full_presets()
	H.sync_ss_skill_filters(me, GameRules.GetGameTime())
	H.tick_ui_binds(GameRules.GetGameTime())
	if not Entity.IsAlive(me) then
		if state.invoke_q then
			local q = state.invoke_q
			state.invoke_q = nil
			if q.on_fail then q.on_fail("dead") end
		end
		state.pending_cast = nil
		state.wall_turn = nil
		state.quick_wall = nil
		state.farm_run = nil
		state.farm_toggle_on = false
		H.reset_combo_run()
		return
	end
	if GameRules.IsPaused() then return end

	local now = GameRules.GetGameTime()
	if state.last_game_time and (now + 5.0) < state.last_game_time then
		H.reset_match_state()
	end
	state.last_game_time = now
	local srv_tick = (GlobalVars and type(GlobalVars.GetServerTick) == "function") and GlobalVars.GetServerTick() or nil
	local new_sim_tick
	if srv_tick and srv_tick > 0 then
		new_sim_tick = (srv_tick ~= state.last_sim_tick) or (state.last_sim_now == nil) or (now < state.last_sim_now) or ((now - state.last_sim_now) >= 0.04)
	else
		new_sim_tick = (state.last_sim_now == nil) or (now ~= state.last_sim_now)
	end
	if new_sim_tick then
		state.last_sim_tick = srv_tick
		state.last_sim_now = now
		state.orb_lv = H.orb_levels(me)
		state.d_name, state.f_name = H.slot_names(me)
		H.update_enemies(me, now)
		H.sync_alacrity_targets(me, now)
	elseif state.invoke_q ~= nil then
		state.d_name, state.f_name = H.slot_names(me)
	end
	H.tick_cast_guard(me, now)
	H.tick_binds(me, now)
	H.tick_invoke(me, now)

	if state.quick_wall then
		if now >= state.quick_wall.expire_at then
			state.quick_wall = nil
			state.wall_turn = nil
		else
			local wr = H.align_ice_wall(me, nil, state.quick_wall.pos, nil, now, false)
			if wr == "cast" then
				H.cast_order(me, "ice_wall", nil, state.quick_wall.pos, nil)
				state.quick_wall = nil
			elseif wr == "skip" then
				state.quick_wall = nil
			end
		end
	end

	local captured = Input.IsInputCaptured()
	local combo_down = (not captured) and ui.combo_key:IsDown()
	local cursor_down = (not captured) and ui.cursor_key:IsDown()
	local in_combo = combo_down or cursor_down

	if in_combo and not state.was_in_combo then
		if state.invoke_q and not state.invoke_q.is_auto_ss then
			state.invoke_q = nil
		end
		state.quick_wall = nil
		state.farm_run = nil
		state.farm_toggle_on = false
		state.pending_cast = nil
		state.manual_cast_yield_until = 0
		state.wave = nil
		state.tornado_missed = nil
		state.combo_ghost_fired = false
	end

	if in_combo then
		if not new_sim_tick and state.invoke_q == nil then
			state.d_name, state.f_name = H.slot_names(me)
		end
		state.was_in_combo = true
		if cursor_down then
			if ui.cursor_follow:Get() or not state.locked_cursor then
				state.locked_cursor = H.copy_vec(Input.GetWorldCursorPos())
			end
			H.tick_combo(me, nil, true, now)
		else
			state.locked_cursor = nil
			local target = H.select_target(me)
			H.tick_combo(me, target, false, now)
		end
	else
		if state.was_in_combo then
			H.try_combo_end_ghost(me, "release", now)
			state.was_in_combo = false
		end
		H.reset_combo_run()
		state.locked_target = nil
		if state.invoke_q then
			state.status_key = "ivp_st_invoke"
			state.status_detail = H.action_display_name(state.invoke_q.spell_id)
		else
			state.status_key = "ivp_st_idle"
			state.status_detail = ""
		end
	end

	H.tick_ss_camera(me, now)
	H.tick_ice_wall_farm(me, in_combo, now)
	H.tick_precast(me, in_combo, now, new_sim_tick)
	if new_sim_tick then
		H.tick_automation(me, in_combo, now)
		H.tick_ss_lethal_notif(me, now)
		H.tick_auto_ss(me, in_combo, now)
		if ui.iw_farm_enable:Get() then
			H.ensure_farm_spots(now)
		end
		H.tick_auto_orbs(me, in_combo, now)
		H.tick_forged_utility(me, in_combo, now)
	elseif state.orb_burst ~= nil then
		H.tick_auto_orbs(me, in_combo, now)
	end
end

function script.OnDraw()
	if not ui.enable:Get() then return end
	local me = Heroes.GetLocal()
	if not me or NPC.GetUnitName(me) ~= K.HERO_NAME then return end
	H.load_store()
	H.load_presets()
	H.load_ss_filter_prefs()
	H.load_full_presets()
	local now = GameRules.GetGameTime()
	H.ensure_render()
	R.frame_id = (R.frame_id or 0) + 1
	local scr = Render.ScreenSize()
	local mx, my = Input.GetCursorPos()
	local lmb_down = Input.IsKeyDown(Enum.ButtonCode.KEY_MOUSE1, true) == true
	if lmb_down and not R.lmb_was_down and not R.drag and state.builder_open and R.builder_queue and R.builder_queue.slot == state.builder_slot and not Input.IsInputCaptured() then
		local bq = R.builder_queue
		local sl = state.slots[state.builder_slot]
		if sl and sl.actions and bq.count == #sl.actions and my >= bq.y0 and my <= bq.y0 + bq.qh then
			local step = bq.qsz + bq.gap
			for idx = 1, bq.count do
				local ax = bq.x0 + (idx - 1) * step
				if mx >= ax and mx <= ax + bq.qsz then
					R.drag = {
						kind = "reorder_queue",
						slot = state.builder_slot,
						from_idx = idx,
						aid = sl.actions[idx],
						sx = mx,
						sy = my,
						started_frame = R.frame_id,
					}
					break
				end
			end
		end
	end
	if R.drag and not lmb_down and (R.frame_id - (R.drag.started_frame or 0)) >= 2 then
		H.finish_drag(mx, my)
	end
	R.lmb_was_down = lmb_down
	if R.swallow and not lmb_down and not R.drag then
		R.swallow = false
	end
	R.hitboxes = {}
	if R.drag then
		local dx = mx - R.drag.sx
		local dy = my - R.drag.sy
		if R.drag.kind == "drag_cd" then
			state.cd_pos = { x = R.drag.ox + dx, y = R.drag.oy + dy }
		elseif R.drag.kind == "drag_bar" then
			state.bar_pos = { x = R.drag.ox + dx, y = R.drag.oy + dy }
		elseif R.drag.kind == "drag_builder" then
			state.builder_pos = { x = R.drag.ox + dx, y = R.drag.oy + dy }
		end
	end
	H.draw_ice_wall_farm(me, scr, now)
	H.draw_auto_ss(me, scr, now)
	H.draw_target_ring(me)
	H.draw_ability_indicator(me)
	H.draw_inventory_badges(me, scr, now)
	H.draw_spell_bar(me, scr, now)
	H.draw_combo_bar(me, scr)
	H.draw_builder(me, scr)
	H.draw_switch_toast(scr)
end

function script.OnKeyEvent(data)
	if H.upd_on_key(data) == false then return false end
	if not ui.enable:Get() then return true end
	local me = Heroes.GetLocal()
	if not me or NPC.GetUnitName(me) ~= K.HERO_NAME then return true end
	if data and (data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN or data.event == Enum.EKeyEvent.EKeyEvent_KEY_UP) then
		if not H.is_own_script_key(data.key) then
			state.last_user_input_at = GameRules.GetGameTime()
		end
	end
	local is_scroll_up = (data.event == Enum.EKeyEvent.EKeyEvent_SCROLL_UP) or (data.key == Enum.ButtonCode.KEY_MWHEELUP and data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN)
	local is_scroll_down = (data.event == Enum.EKeyEvent.EKeyEvent_SCROLL_DOWN) or (data.key == Enum.ButtonCode.KEY_MWHEELDOWN and data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN)
	if (is_scroll_up or is_scroll_down) and ui.switch_enable:Get() and not Input.IsInputCaptured() then
		local wm = ui.switch_wheel:Get()
		local wheel_ok = false
		if wm == 1 then
			wheel_ok = H.is_ctrl_down()
		elseif wm == 2 then
			wheel_ok = H.is_alt_down()
		elseif wm == 3 and R.bar_rect then
			local mx, my = Input.GetCursorPos()
			wheel_ok = mx >= R.bar_rect.x and mx <= R.bar_rect.x + R.bar_rect.w and my >= R.bar_rect.y and my <= R.bar_rect.y + R.bar_rect.h
		end
		if wheel_ok then
			local clk = os.clock()
			if clk - (R.last_wheel_at or 0) >= 0.04 then
				R.last_wheel_at = clk
				H.step_combo_slot(is_scroll_down and 1 or -1, GameRules.GetGameTime())
			end
			return false
		end
	end
	local is_lmb = data.key == Enum.ButtonCode.KEY_MOUSE1
	local is_rmb = data.key == Enum.ButtonCode.KEY_MOUSE2
	if is_lmb or is_rmb then
		if data.event == Enum.EKeyEvent.EKeyEvent_KEY_UP then
			if is_lmb and R.drag then
				local mx, my = Input.GetCursorPos()
				H.finish_drag(mx, my)
				R.swallow = false
				return false
			end
			if R.swallow then
				R.swallow = false
				return false
			end
		elseif data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN then
			if is_lmb and R.drag then
				R.swallow = true
				return false
			end
			if is_rmb and R.drag then
				R.drag = nil
				R.swallow = true
				return false
			end
			if is_lmb and R.swallow then
				return false
			end
			local mx, my = Input.GetCursorPos()
			local captured = Input.IsInputCaptured()
			local br = state.builder_open and R.builder_rect or nil
			local over_builder = br ~= nil and mx >= br.x and mx <= br.x + br.w and my >= br.y and my <= br.y + br.h
			if not captured or over_builder then
				for i = #R.hitboxes, 1, -1 do
					local hb = R.hitboxes[i]
					if mx >= hb.x and mx <= hb.x + hb.w and my >= hb.y and my <= hb.y + hb.h then
						if hb.kind == "toggle_inv_item" and is_lmb and ((not ui.inv_ctrl_toggle:Get()) or H.is_ctrl_down()) then
							local clk = os.clock()
							local same_id = (R.last_hud_toggle_id == hb.payload.id)
							local dt_t = clk - (R.last_hud_toggle_at or 0)
							if dt_t >= (same_id and 0.20 or 0.08) then
								H.toggle_hud_item(hb.payload.id, hb.payload.kind)
								R.last_hud_toggle_at = clk
								R.last_hud_toggle_id = hb.payload.id
							end
							R.swallow = true
							return false
						elseif hb.kind == "toggle_builder" and is_lmb then
							local clk = os.clock()
							if clk - (R.last_ui_toggle_at or 0) >= 0.14 then
								state.builder_open = hb.payload == true and (not state.builder_open) or false
								if state.builder_open then
									state.builder_slot = H.clamp(state.active_slot or 0, 0, ui.slot_count:Get())
								end
								R.last_ui_toggle_at = clk
							end
							R.swallow = true
							return false
						elseif hb.kind == "select_slot" and is_lmb then
							state.active_slot = hb.payload
							H.reset_combo_run()
							H.save_store()
							R.swallow = true
							return false
						elseif hb.kind == "builder_tab" and is_lmb then
							state.builder_slot = hb.payload
							state.active_slot = hb.payload
							H.reset_combo_run()
							H.save_store()
							R.swallow = true
							return false
						elseif hb.kind == "toggle_dyn_spell" and is_lmb then
							local clk = os.clock()
							local same_lbl = (R.last_dyn_toggle_lbl == hb.payload)
							local dt_d = clk - (R.last_dyn_toggle_at or 0)
							if dt_d >= (same_lbl and 0.16 or 0.06) then
								local cur = ui.dyn_spells:Get(hb.payload) == true
								ui.dyn_spells:Set(hb.payload, not cur)
								R.last_dyn_toggle_at = clk
								R.last_dyn_toggle_lbl = hb.payload
							end
							R.swallow = true
							return false
						elseif hb.kind == "dyn_enable_all" and is_lmb then
							local clk = os.clock()
							if clk - (R.last_ui_toggle_at or 0) >= 0.14 then
								for _, entry in ipairs(K.DYN_SPELLS) do
									ui.dyn_spells:Set(entry.label, true)
								end
								R.last_ui_toggle_at = clk
							end
							R.swallow = true
							return false
						elseif hb.kind == "toggle_dyn_crafted_disabled" and is_lmb then
							local clk = os.clock()
							if clk - (R.last_ui_toggle_at or 0) >= 0.14 then
								ui.cast_crafted_disabled:Set(not (ui.cast_crafted_disabled:Get() == true))
								R.last_ui_toggle_at = clk
							end
							R.swallow = true
							return false
						elseif hb.kind == "toggle_timed" and is_lmb then
							local clk = os.clock()
							if clk - (R.last_ui_toggle_at or 0) >= 0.14 then
								local sl = state.slots[hb.payload]
								if sl then
									sl.timed = not sl.timed
									state.slots_customized = true
									H.save_store()
								end
								R.last_ui_toggle_at = clk
							end
							R.swallow = true
							return false
						elseif hb.kind == "toggle_smart_items" and is_lmb then
							local clk = os.clock()
							if clk - (R.last_ui_toggle_at or 0) >= 0.14 then
								local sl = state.slots[hb.payload]
								if sl then
									sl.smart_items = sl.smart_items == false
									state.slots_customized = true
									H.save_store()
								end
								R.last_ui_toggle_at = clk
							end
							R.swallow = true
							return false
						elseif hb.kind == "toggle_slot_speed" and is_lmb then
							local clk = os.clock()
							if clk - (R.last_ui_toggle_at or 0) >= 0.14 then
								local sl = state.slots[hb.payload]
								if sl then
									sl.speed = ((tonumber(sl.speed) or 0) + 1) % 4
									state.slots_customized = true
									H.save_store()
								end
								R.last_ui_toggle_at = clk
							end
							R.swallow = true
							return false
						elseif hb.kind == "clear_slot" and is_lmb then
							local sl = state.slots[hb.payload]
							if sl then
								sl.actions = {}
								state.slots_customized = true
								H.save_store()
							end
							R.swallow = true
							return false
						elseif hb.kind == "add_action" and is_lmb then
							local sl = state.slots[state.builder_slot]
							if sl and H.can_add_action_to_slot(sl.actions, hb.payload) then
								sl.actions[#sl.actions + 1] = hb.payload
								state.slots_customized = true
								H.save_store()
							end
							R.swallow = true
							return false
						elseif hb.kind == "queue_action" then
							local sl = state.slots[state.builder_slot]
							if sl and sl.actions and hb.payload >= 1 and hb.payload <= #sl.actions then
								if is_lmb then
									R.drag = {
										kind = "reorder_queue",
										slot = state.builder_slot,
										from_idx = hb.payload,
										aid = sl.actions[hb.payload],
										sx = mx,
										sy = my,
										started_frame = R.frame_id,
									}
								elseif is_rmb then
									table.remove(sl.actions, hb.payload)
									sl.actions = H.sanitize_slot_actions(sl.actions)
									state.slots_customized = true
									H.save_store()
								end
							end
							R.swallow = true
							return false
						elseif hb.kind == "invoke_spell" and is_lmb then
							H.queue_invoke(me, hb.payload, ui.precast_d:Get())
							R.swallow = true
							return false
						elseif hb.kind == "ss_portrait" then
							if is_rmb and ui.ss_quick_ctrl_rmb:Get() and not H.is_ctrl_down() then
								return true
							end
							local th = hb.payload
							if th and Entity.IsNPC(th) then
								if is_rmb then
									local nm = NPC.GetUnitName(th)
									if nm then
										state.ss_blocked[nm] = not state.ss_blocked[nm]
										R.ss_bar_cache_at = -1
									end
								elseif is_lmb and Entity.IsAlive(th) then
									local now = GameRules.GetGameTime()
									local tr = state.enemies[th]
									local aim = tr and not tr.dormant and H.sun_strike_aim(me, th, tr, now) or (tr and tr.last_seen_pos) or Entity.GetAbsOrigin(th)
									if aim then
										H.cast_ss_or_cata(me, false, aim, th, "manual", now, true)
									end
								end
							end
							R.swallow = true
							return false
						elseif (hb.kind == "drag_cd" or hb.kind == "drag_bar" or hb.kind == "drag_builder") and is_lmb and ((not ui.panels_ctrl_drag:Get()) or H.is_ctrl_down()) then
							R.drag = { kind = hb.kind, sx = mx, sy = my, ox = hb.payload.ox, oy = hb.payload.oy, started_frame = R.frame_id }
							R.swallow = true
							return false
						end
					end
				end
				if over_builder then
					R.swallow = true
					return false
				end
			end
		end
	end
	return true
end

function script.OnPrepareUnitOrders(data)
	if not data or not ui.enable:Get() then return true end
	local me = Heroes.GetLocal()
	if not me or NPC.GetUnitName(me) ~= K.HERO_NAME then return true end
	local now = GameRules.GetGameTime()
	local id = data.identifier
	local is_ivp = id and tostring(id):sub(1, 4) == "ivp_"
	if not is_ivp then
		local ordered_forges = {}
		local seen_f = {}
		if H.is_my_forge(me, data.npc) then
			ordered_forges[#ordered_forges + 1] = data.npc
			seen_f[data.npc] = true
		end
		if data.orderIssuer == Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_SELECTED_UNITS or not data.npc then
			local pl = data.player or Players.GetLocal()
			local sel = pl and Player.GetSelectedUnits(pl) or nil
			if sel then
				for _, u in ipairs(sel) do
					if not seen_f[u] and H.is_my_forge(me, u) then
						ordered_forges[#ordered_forges + 1] = u
						seen_f[u] = true
					end
				end
			end
		end
		if Input.IsKeyDown(Enum.ButtonCode.KEY_LCONTROL) and data.orderIssuer ~= Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_HERO_ONLY then
			for _, u in ipairs(state.my_summons.forges) do
				if not seen_f[u] and H.is_my_forge(me, u) then
					ordered_forges[#ordered_forges + 1] = u
					seen_f[u] = true
				end
			end
		end
		if #ordered_forges > 0 then
			if data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_TARGET and data.target and Entity.IsNPC(data.target) and Entity.IsAlive(data.target) and not Entity.IsSameTeam(me, data.target) then
				for _, u in ipairs(ordered_forges) do
					state.forge_targets[u] = { target = data.target, at = now, last_pos = Entity.GetAbsOrigin(data.target) }
					state.forge_manual[u] = nil
				end
			elseif data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_MOVE then
				for _, u in ipairs(ordered_forges) do
					state.forge_targets[u] = nil
					state.forge_manual[u] = nil
				end
			elseif data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_POSITION or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_DIRECTION then
				local mpos = (data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_POSITION and data.position) and H.copy_vec(data.position) or nil
				for _, u in ipairs(ordered_forges) do
					state.forge_targets[u] = nil
					state.forge_spread_at[u] = nil
					state.forge_manual[u] = { kind = "move", pos = mpos, at = now, max_at = now + 8.0 }
				end
			elseif data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_TARGET then
				for _, u in ipairs(ordered_forges) do
					state.forge_targets[u] = nil
					state.forge_spread_at[u] = nil
					state.forge_manual[u] = { kind = "move", pos = nil, at = now, max_at = now + 6.0 }
				end
			elseif data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_STOP or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_HOLD_POSITION then
				for _, u in ipairs(ordered_forges) do
					state.forge_targets[u] = nil
					state.forge_spread_at[u] = nil
					state.forge_manual[u] = { kind = "hold", pos = nil, at = now, max_at = now + 3.0 }
				end
			end
		end
	end
	local is_me_order = (data.npc == me)
	if not is_me_order and not data.npc and not is_ivp then
		if data.orderIssuer == Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_HERO_ONLY then
			is_me_order = true
		elseif data.ability then
			local ab_nm = Ability.GetName(data.ability)
			if ab_nm and (NPC.GetAbility(me, ab_nm) == data.ability or NPC.GetItem(me, ab_nm, true) == data.ability) then
				is_me_order = true
			end
		end
	end
	local me_ord = is_me_order
	if not me_ord and not data.npc and data.orderIssuer == Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_SELECTED_UNITS then
		local pl_m = data.player or Players.GetLocal()
		local sel_m = pl_m and Player.GetSelectedUnits(pl_m) or nil
		if sel_m then
			for _, u in ipairs(sel_m) do
				if u == me then
					me_ord = true
					break
				end
			end
		end
	elseif not me_ord and not data.npc and data.orderIssuer == Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_HERO_ONLY then
		me_ord = true
	end
	if me_ord then
		if not state.atk_target_by_unit then state.atk_target_by_unit = {} end
		if data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_TARGET and data.target and Entity.IsNPC(data.target) then
			state.atk_target_by_unit[me] = { tgt = data.target, at = now }
		elseif data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_STOP
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_HOLD_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_MOVE
		then
			state.atk_target_by_unit[me] = nil
		end
	end
	if not is_ivp and state.farm_toggle_on then
		local cancels_farm = is_me_order
		if not cancels_farm and not data.npc and data.orderIssuer == Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_SELECTED_UNITS then
			local pl = data.player or Players.GetLocal()
			local sel = pl and Player.GetSelectedUnits(pl) or nil
			if sel then
				for _, u in ipairs(sel) do
					if u == me then
						cancels_farm = true
						break
					end
				end
			end
		end
		local is_farm_cancel_ord = (data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_MOVE
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_NO_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_TOGGLE
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_VECTOR_TARGET_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_HOLD_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_STOP)
		if cancels_farm and is_farm_cancel_ord then
			state.farm_toggle_on = false
			state.farm_run = nil
			if state.invoke_q and not state.invoke_q.is_auto_ss and state.invoke_q.spell_id == "ice_wall" then
				state.invoke_q = nil
			end
		end
	end
	if me_ord and not is_ivp then
		local is_cast_ord = (data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_NO_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_VECTOR_TARGET_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_TOGGLE)
		local is_move_ord = (data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_POSITION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_TARGET
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_STOP
			or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_HOLD_POSITION)
		local ab_name_pre = (is_cast_ord and data.ability) and Ability.GetName(data.ability) or ""
		local is_invoker_ab = (ab_name_pre:sub(1, 8) == "invoker_")
		local is_manual_in = is_invoker_ab or (not ui.umbrella_synergy:Get()) or ((now - (state.last_user_input_at or -99)) <= 0.32)
		if not is_manual_in then
			if is_cast_ord then
				state.pending_cast = nil
				if state.invoke_q and not state.invoke_q.is_auto_ss then
					state.invoke_q = nil
				end
				local cp_ext = (data.ability and Ability.GetCastPoint(data.ability)) or 0.05
				state.ext_cast_yield_until = math.max(state.ext_cast_yield_until or 0, now + math.max(0.18, cp_ext + 0.14))
				state.ext_move_yield_until = math.max(state.ext_move_yield_until or 0, now + 0.24)
				if data.target and state.enemies[data.target] then
					state.enemies[data.target].ext_cast_until = now + 0.45
				end
			elseif is_move_ord then
				state.ext_move_yield_until = math.max(state.ext_move_yield_until or 0, now + 0.36)
			end
		elseif is_cast_ord then
			local ab_name = ab_name_pre
			local captured_m = Input.IsInputCaptured()
			local combo_down = (not captured_m) and (ui.combo_key:IsDown() or ui.cursor_key:IsDown())
			if not combo_down and state.invoke_q and not state.invoke_q.is_auto_ss then
				state.invoke_q = nil
			end
			if not combo_down and ab_name ~= K.ORBS.Q and ab_name ~= K.ORBS.W and ab_name ~= K.ORBS.E and ab_name ~= "invoker_invoke" then
				state.precast_req_until = 0
			end
			local orb_u = ui.orb_user_delay:Get()
			local orb_p = math.max(ui.manual_pause:Get(), orb_u, ui.default_orb_delay:Get())
			if ab_name == K.ORBS.Q or ab_name == K.ORBS.W or ab_name == K.ORBS.E then
				state.last_cast_at = now
				state.orb_manual_pause_until = math.max(state.orb_manual_pause_until or 0, now + orb_u)
				state.precast_pause_until = math.max(state.precast_pause_until or 0, now + math.max(3.5, ui.manual_pause:Get() * 2.0))
				state.orb_burst = nil
				state.moving_since = nil
			elseif ab_name == "invoker_invoke" then
				state.last_cast_at = now
				state.orb_manual_pause_until = math.max(state.orb_manual_pause_until or 0, now + orb_u)
				state.precast_pause_until = math.max(state.precast_pause_until or 0, now + math.max(6.0, ui.manual_pause:Get() * 3.5))
				state.manual_cast_yield_until = math.max(state.manual_cast_yield_until or 0, now + 0.35)
				state.orb_burst = nil
			else
				state.last_cast_at = now
				state.manual_pause_until = now + ui.manual_pause:Get()
				state.orb_manual_pause_until = math.max(state.orb_manual_pause_until or 0, now + orb_p)
				state.precast_pause_until = math.max(state.precast_pause_until or 0, now + math.max(2.5, ui.manual_pause:Get() * 1.5))
				local cp_m = (data.ability and Ability.GetCastPoint(data.ability)) or 0.05
				state.manual_cast_yield_until = math.max(state.manual_cast_yield_until or 0, now + math.max(0.28, cp_m + 0.24))
				state.wall_turn = nil
				if ab_name == "invoker_ghost_walk" or ab_name == "item_invis_sword" or ab_name == "item_silver_edge" or ab_name == "item_glimmer_cape" or ab_name == "item_shadow_amulet" then
					state.ghost_cast_at = now
					if state.invoke_q and not state.invoke_q.is_auto_ss then
						state.invoke_q = nil
					end
				end
				if ab_name == "item_tpscroll" or ab_name == "item_travel_boots" or ab_name == "item_travel_boots_2" then
					state.ss_cam_pending_cast = nil
					state.ss_cam_session = nil
					if state.invoke_q and state.invoke_q.is_auto_ss then
						local q = state.invoke_q
						state.invoke_q = nil
						if q.on_fail then q.on_fail("tp") end
					end
				end
				if combo_down and state.invoke_q and not state.invoke_q.is_auto_ss then
					state.invoke_q = nil
				end
				if ab_name == "invoker_tornado" and data.position then
					local torn_tgt = nil
					local mp_t = Entity.GetAbsOrigin(me)
					if mp_t then
						local tdx, tdy, tdlen = H.norm2d(data.position.x - mp_t.x, data.position.y - mp_t.y)
						local max_tr = H.spell_cast_range(me, nil, K.SPELLS.tornado, "tornado") + 150
						local best_d = 240
						if tdlen > 1 then
							for eh, etr in pairs(state.enemies) do
								if eh and Entity.IsAlive(eh) and not Entity.IsDormant(eh) then
									local epos = H.target_pos(eh, etr)
									if epos then
										local rx, ry = epos.x - mp_t.x, epos.y - mp_t.y
										local proj = rx * tdx + ry * tdy
										if proj >= -40 and proj <= max_tr then
											local perp = math.abs(rx * tdy - ry * tdx)
											if perp < best_d then
												best_d = perp
												torn_tgt = eh
											end
										end
									end
								end
							end
						end
					end
					H.record_tornado_flight(me, torn_tgt, data.position, now, false)
				elseif ab_name == "invoker_sun_strike" and data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_POSITION and data.position then
					state.active_ss = {
						target = nil,
						pos = H.copy_vec(data.position),
						cast_at = now,
						land_at = now + 1.70,
						end_at = now + 1.85,
						expire_at = now + 1.85,
					}
				elseif data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_CAST_TARGET and data.target and data.ability and Entity.IsNPC(data.target) and not Entity.IsSameTeam(me, data.target) and ui.cast_guard:Get() and ui.cast_guard_manual:Get() then
					local m_id, m_def = ab_name, { target = "enemy", pierce = false }
					for sid, sdef in pairs(K.SPELLS) do
						if sdef.ability == ab_name then
							m_id, m_def = sid, sdef
							break
						end
					end
					if m_id == ab_name then
						for iid, idef in pairs(K.ITEMS) do
							for _, inm in ipairs(idef.names) do
								if inm == ab_name then
									m_id, m_def = iid, idef
									break
								end
							end
							if m_id ~= ab_name then break end
						end
					end
					H.watch_cast_guard(m_id, data.ability, m_def, data.target, nil, true, now)
				end
			end
		elseif is_move_ord then
			if state.quick_wall then
				state.quick_wall = nil
				state.wall_turn = nil
			end
		end
	end
	if me_ord and (data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_TARGET or data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_MOVE) then
		if ui.auto_orbs:Get() and ui.exort_attack:Get() and ui.orb_allowed:Get("Exort") and (state.orb_lv.E or 0) > 0 then
			if not state.invoke_q and not state.pending_cast and not state.wall_turn and not state.quick_wall and now >= state.manual_pause_until and now >= (state.orb_manual_pause_until or 0) then
				local captured = Input.IsInputCaptured()
				local in_combo = (not captured) and (ui.combo_key:IsDown() or ui.cursor_key:IsDown())
				local om = ui.orb_mode:Get()
				if (om == 1 or (om == 0 and not in_combo) or (om == 2 and in_combo)) and not (in_combo and (now - (state.last_combo_cast_at or 0)) < 0.80) then
					state.orb_burst = { orb = "E", until_at = now + 0.45 }
					local cur = H.active_orbs(me)
					local ec = 0
					for _, o in ipairs(cur) do
						if o == "E" then ec = ec + 1 end
					end
					if ec < 3 and now - state.last_orb_press_at >= 0.02 and H.queue_len() < 3 then
						local orb_ab = NPC.GetAbility(me, K.ORBS.E)
						if orb_ab and Ability.GetLevel(orb_ab) > 0 then
							Ability.CastNoTarget(orb_ab, false, false, false, "ivp_autoorb")
							state.last_orb_kind = "E"
							state.last_orb_kind_at = now
							state.last_orb_press_at = now
						end
					end
				end
			end
		end
	end
	return true
end

function script.OnProjectile(data)
	if not ui.enable:Get() or not data then return end
	local me = Heroes.GetLocal()
	if not me or NPC.GetUnitName(me) ~= K.HERO_NAME then return end
	if data.isAttack and data.source and data.target then
		local t_now = GameRules.GetGameTime()
		if data.source == me then
			state.last_atk_launch_at = t_now
		end
		if Entity.GetTeamNum(data.source) == Entity.GetTeamNum(me) then
			if not state.atk_target_by_unit then state.atk_target_by_unit = {} end
			state.atk_target_by_unit[data.source] = { tgt = data.target, at = t_now }
		end
	end
end

function script.OnUnitInventoryUpdated(npc)
	if not state.is_invoker_active then return end
	local me = Heroes.GetLocal()
	if me and npc == me then
		R.inv_rects_at = 0
		R.inv_badge_cache_at = -1
		state.owned_neu_def_at = -1
	end
end

function script.OnEntityHurt(data)
	if not ui.enable:Get() or not data then return end
	local me = Heroes.GetLocal()
	if not me or NPC.GetUnitName(me) ~= K.HERO_NAME then return end
	if data.source == me and data.target and (data.damage or 0) >= 80 then
		local ab_name = (data.ability and Ability.GetName) and Ability.GetName(data.ability) or nil
		if ab_name ~= nil and ab_name ~= "" and ab_name ~= "invoker_sun_strike" then
			return
		end
		local t_now = GameRules.GetGameTime()
		for _, sh in ipairs(state.ss_shots) do
			if not sh.hit and sh.target == data.target then
				local dt = t_now - (sh.fire_at or 0)
				if dt >= 1.40 and dt <= 2.15 then
					sh.hit = true
					local tr = state.enemies[sh.target]
					if tr then
						tr.ss_misses = 0
						tr.ss_paused_until = 0
					end
					break
				end
			end
		end
	end
end

function script.OnParticleCreate(data)
	if not state.is_invoker_active then return end
	local fn = data and (data.fullName or data.name) or nil
	if not fn or fn == "" then return end
	local lfn = tostring(fn):lower()
	local is_esc = H.is_escape_particle(lfn, true)
	local is_tp_end = lfn:find("teleport_end") ~= nil
	local is_tp_start = (not is_tp_end) and (lfn:find("teleport_start") ~= nil)
	if not is_esc and not is_tp_end and not is_tp_start then return end
	local me = Heroes.GetLocal()
	if not me then return end
	local now = GameRules.GetGameTime()
	if is_esc then
		local ent = data.entity or data.entityForModifiers
		if ent ~= me then
			state.fog_escapes[data.index] = { ent = ent, until_at = now + 2.5 }
			H.mark_fog_escape(nil, ent)
		end
	end
	if is_tp_end then
		local ent = data.entity or data.entityForModifiers
		if not ent or not Entity.IsSameTeam(ent, me) then
			local tp_e = {
				pos = nil,
				hero = (ent and Entity.IsHero(ent)) and ent or nil,
				created_at = now,
				end_at = now + 3.0,
				fired = false,
			}
			H.set_tp_pos(tp_e, data.position, true)
			state.tp_spots[data.index] = tp_e
		end
	elseif is_tp_start then
		local ent = data.entity or data.entityForModifiers
		if not ent or not Entity.IsSameTeam(ent, me) then
			local tp_b = {
				pos = nil,
				hero = (ent and Entity.IsHero(ent)) and ent or nil,
				created_at = now,
				end_at = now + 3.0,
			}
			H.set_tp_pos(tp_b, data.position, false)
			state.tp_starts[data.index] = tp_b
		end
	end
end

function script.OnParticleUpdate(data)
	if not state.is_invoker_active or not data or data.controlPoint ~= 0 or not data.position or not data.index then return end
	local idx = data.index
	local esc = state.fog_escapes[idx]
	local tp_s = state.tp_spots[idx]
	local tp_st = state.tp_starts[idx]
	if not esc and not tp_s and not tp_st then return end
	if esc and GameRules.GetGameTime() <= esc.until_at then
		H.mark_fog_escape(data.position, esc.ent)
	end
	if tp_s and not tp_s.pos then
		H.set_tp_pos(tp_s, data.position, true)
	end
	if tp_st and not tp_st.pos then
		H.set_tp_pos(tp_st, data.position, false)
	end
end

function script.OnParticleUpdateFallback(data)
	if not state.is_invoker_active or not data or data.controlPoint ~= 0 or not data.position or not data.index then return end
	local idx = data.index
	local tp_s = state.tp_spots[idx]
	local tp_st = state.tp_starts[idx]
	if tp_s and not tp_s.pos then
		H.set_tp_pos(tp_s, data.position, true)
	end
	if tp_st and not tp_st.pos then
		H.set_tp_pos(tp_st, data.position, false)
	end
end

function script.OnParticleUpdateEntity(data)
	if not state.is_invoker_active or not data or not data.index then return end
	local tp_s = state.tp_spots[data.index]
	local tp_st = state.tp_starts[data.index]
	if not tp_s and not tp_st then return end
	local me = Heroes.GetLocal()
	if not me then return end
	local ent = data.entity
	if ent and Entity.IsNPC(ent) then
		if Entity.IsSameTeam(ent, me) then
			state.tp_spots[data.index] = nil
			state.tp_starts[data.index] = nil
			return
		end
		if Entity.IsHero(ent) then
			if tp_s and not tp_s.hero then tp_s.hero = ent end
			if tp_st and not tp_st.hero then tp_st.hero = ent end
		end
	end
	if data.position then
		if tp_s and not tp_s.pos then H.set_tp_pos(tp_s, data.position, true) end
		if tp_st and not tp_st.pos then H.set_tp_pos(tp_st, data.position, false) end
	end
end

function script.OnParticleDestroy(data)
	if not state.is_invoker_active or not data or not data.index then return end
	state.fog_escapes[data.index] = nil
	state.tp_spots[data.index] = nil
	state.tp_starts[data.index] = nil
end

function H.reset_match_state()
	H.reset_combo_run()
	state.was_in_combo = false
	state.d_name = nil
	state.f_name = nil
	state.invoke_q = nil
	state.active_ss = nil
	state.orb_burst = nil
	state.bears_at = 0
	state.struct_cache = {}
	state.struct_cache_at = -1
	state.atk_target_by_unit = {}
	state._boss_scan_at = nil
	R.tsz_cache = {}
	R.tsz_count = 0
	R.bar_ab = {}
	R.bar_ab_me = nil
	R.ss_bar_cache = {}
	R.ss_bar_cache_at = -1
	R.ss_assist_cache = {}
	R.ss_assist_cache_at = -1
	R.ss_assist_ready = false
	R.ss_assist_cd = 99
	state.is_invoker_active = false
	state.fountain_cache = nil
	state.farm_sig_at = -1
	state.has_enemy_ld = false
	state.last_sim_tick = nil
	state.last_sim_now = nil
	state.owned_neu_def_at = -1
	state.owned_neu_def_list = nil
	R.me_hbo_ent = nil
	R.me_hbo = 210
	R.bar_cd_cache = {}
	R.bar_cd_cache_at = -1
	R.inv_badge_cache = {}
	R.inv_badge_cache_at = -1
	R.drag = nil
	R.swallow = false
	state.last_order_at = 0
	state.last_cast_at = 0
	state.last_attack_at = 0
	state.last_atk_launch_at = 0
	state.last_atk_target = nil
	state.last_move_at = 0
	state.last_turn_at = 0
	state.last_blink_at = 0
	state.last_self_item_at = 0
	state.last_neutral_save_at = 0
	state.last_orb_kind = nil
	state.last_orb_kind_at = 0
	state.last_orb_press_at = 0
	state.manual_pause_until = 0
	state.manual_cast_yield_until = 0
	state.precast_pause_until = 0
	state.precast_manual_lock_until = 0
	state.precast_target = nil
	state.precast_auto_target = nil
	state.precast_auto_at = 0
	state.ghost_cast_at = 0
	state.moving_since = nil
	state.last_unit_order_at = 0
	state.last_util_at = 0
	state.last_game_time = nil
	state.binds_hero_sig = nil
	state.tornado_missed = nil
	state.orb_manual_pause_until = 0
	state.precast_req_until = 0
	state.ss_cam_last_at = -99
	state.ss_cam_session = nil
	state.ss_cam_pending_cast = nil
	state.switch_hold_dir = 0
	state.switch_next_step_at = 0
	state.switch_save_at = 0
	state.switch_toast = nil
	H.sync_hero_binds(nil)
	state.enemies = {}
	state.fog_escapes = {}
	state.tp_spots = {}
	state.tp_starts = {}
	state.enemy_hp_mem = {}
	state.ss_shots = {}
	state.ss_blocked = {}
	state.boss_dps = {}
	state.wall_skip_until = 0
	state.ss_last_cast_at = 0
	state.ss_priority_until = 0
	state.ss_notif_scan_at = 0
	state.ss_notif_cd = {}
	state.alac_roster_sig = nil
	state.alac_roster_at = 0
	state.alac_id_to_unit = {}
	ui.alacrity_targets:Update({ { "Forged Spirit", K.SPELLS.forge_spirit.icon, false } }, true, false)
	state.ss_flt_sig = nil
	state.ss_flt_at = 0
	state.ss_ally_id_to_ab = {}
	state.ss_ally_ab_to_id = {}
	state.ss_enemy_id_to_ab = {}
	state.ss_enemy_ab_to_id = {}
	state.ss_flt_updating = true
	ui.ss_ally_skills:Update({}, true, false)
	ui.ss_ally_skills:Visible(false)
	ui.ss_flt_empty_ally:Visible(true)
	ui.ss_enemy_skills:Update({}, true, false)
	ui.ss_enemy_skills:Visible(false)
	ui.ss_flt_empty_enemy:Visible(true)
	state.ss_flt_updating = false
	state.pending_cata_refresh = nil
	state.farm_run = nil
	state.farm_toggle_on = false
	state.cached_bears = {}
	state.my_summons = { forges = {}, illus = {}, at = 0 }
	state.forge_targets = {}
	state.forge_spread_at = {}
	state.forge_manual = {}
	state.locked_target = nil
	state.farm_spots = nil
	state.farm_build_at = 0
	state.farm_camp_count = 0
	state.farm_camp_sig = nil
	state.farm_creeps_cache = {}
	state.last_combo_cast_at = 0
	state.atos_flight = nil
	state.recent_cold_snap = nil
	state.last_user_input_at = -99
	state.ext_cast_yield_until = 0
	state.ext_move_yield_until = 0
	state.last_auto_tick = -1
	state.cast_guard = nil
	state.cast_guard_cd = {}
	state.anti_init_cd = {}
	state.auto_tornado_corridor = nil
	state.own_tornado_cast_at = 0
	R.inv_rects = {}
	R.inv_rects_at = 0
	R.topbar_rects = {}
	R.topbar_rects_at = 0
end

function H.upd_script_path()
	local sdir = H.upd_scripts_dir()
	if debug and type(debug.getinfo) == "function" then
		local info = debug.getinfo(1, "S")
		local src = info and info.source
		if type(src) == "string" and src:sub(1, 1) == "@" then
			local cand = src:sub(2):gsub("\\", "/")
			local base = cand:match("([^/]+)$")
			if cand ~= "" and cand:find("%.lua$") and base and not H.upd_is_browser_dup_name(base) and H.upd_read_file(cand) ~= nil then
				return cand
			end
		end
	end
	local files = H.upd_scan_files(true)
	if #files == 1 and not H.upd_is_browser_dup_name(files[1].name) then
		return files[1].path
	end
	if sdir then
		return sdir .. "/" .. K.UPD_FILE
	end
	return nil
end

function H.upd_refresh_ui()
	if not ui.upd_status then
		return
	end
	local u = state.upd
	local st = u.st
	local cur = K.VERSION
	local lat = u.latest or cur
	local mode = ui.upd_mode and ui.upd_mode:Get() or 0
	local text = cur
	if (u.dup_warn or 0) > 0 then
		text = string.format(L("ivp_upd_st_dup"), cur, u.dup_warn)
	elseif u.checked_latest then
		text = string.format(L("ivp_upd_st_idle"), cur)
	elseif mode == 2 then
		text = string.format(L("ivp_upd_st_off"), cur)
	end
	if st == "checking" then
		text = string.format(L("ivp_upd_st_checking"), cur)
	elseif st == "downloading" then
		text = string.format(L("ivp_upd_st_downloading"), lat)
	elseif st == "avail" then
		text = string.format(L("ivp_upd_st_avail"), lat)
	elseif st == "ready" then
		text = string.format(L("ivp_upd_st_ready"), lat)
	elseif st == "err" then
		text = string.format(L("ivp_upd_st_err"), cur)
	elseif st == "nowrite" then
		text = string.format(L("ivp_upd_st_nowrite"), lat)
	end
	u.last_lang = localization.GetLanguage()
	u.last_mode = mode
	ui.upd_status:ForceLocalization(text)
	ui.upd_status:Name(text)
	if ui.upd_reload then
		ui.upd_reload:Visible(u.pending_reload == true or u.dup_reload_at ~= nil)
	end
end

function H.upd_mirror_url(mirror, ref, file)
	local url = mirror.base .. ref .. "/" .. file
	if mirror.bust and ref == "main" and os and type(os.time) == "function" then
		url = url .. "?t=" .. tostring(math.floor(os.time()))
	end
	return url
end

function H.upd_fetch(urls, idx, timeout_sec, validate_fn, on_done, is_stale_fn)
	if is_stale_fn and is_stale_fn() then
		return
	end
	if not HTTP or type(HTTP.Request) ~= "function" then
		on_done(false, "no_http")
		return
	end
	local url = urls[idx]
	if not url then
		on_done(false, "no_url")
		return
	end
	local sent = HTTP.Request("GET", url, { timeout = timeout_sec or 8, headers = { ["User-Agent"] = "Umbrella-BetterInvoker" } }, function(res)
		if is_stale_fn and is_stale_fn() then
			return
		end
		local body = res and res.response or nil
		local ok = res and tonumber(res.code) == 200 and type(body) == "string" and #body > 0
		if ok and validate_fn then
			ok = validate_fn(body) == true
		end
		if ok then
			on_done(true, body)
			return
		end
		if idx < #urls then
			H.upd_fetch(urls, idx + 1, timeout_sec, validate_fn, on_done, is_stale_fn)
		else
			local err = res and (res.error_message or tostring(res.code or "err")) or "err"
			on_done(false, err)
		end
	end, "ivp_upd_" .. tostring(idx))
	if sent == false then
		if idx < #urls then
			H.upd_fetch(urls, idx + 1, timeout_sec, validate_fn, on_done, is_stale_fn)
		else
			on_done(false, "send_fail")
		end
	end
end

function H.upd_parse_changelog(body, target_ver)
	if type(body) ~= "string" or #body == 0 then
		return nil
	end
	local ru_list, en_list = {}, {}
	local tgt_v = H.upd_parse_ver(target_ver)
	local in_target = false
	local matched_any = false
	local cur_lang = nil
	for raw in body:gmatch("[^\r\n]+") do
		local line = raw:gsub("^%s+", ""):gsub("%s+$", "")
		local hdr = line:match("^%[(.-)%]$")
		if hdr then
			local hv = H.upd_parse_ver(hdr)
			if tgt_v and hv and H.upd_ver_cmp(hv, tgt_v) == 0 then
				in_target = true
				matched_any = true
				cur_lang = nil
			elseif not tgt_v and not matched_any then
				in_target = true
				matched_any = true
				cur_lang = nil
			elseif in_target then
				break
			end
		elseif in_target or not matched_any then
			local low = line:lower()
			if low == "ru:" then
				cur_lang = "ru"
			elseif low == "en:" then
				cur_lang = "en"
			elseif cur_lang and (line:sub(1, 1) == "-" or line:sub(1, 1) == "*") then
				local item = line:sub(2):gsub("^%s+", ""):gsub("%s+$", "")
				if item ~= "" then
					local dst = (cur_lang == "ru") and ru_list or en_list
					if #dst < 6 then
						dst[#dst + 1] = item
					end
				end
			end
		end
	end
	if #ru_list == 0 and #en_list == 0 then
		return nil
	end
	if #ru_list == 0 then
		ru_list = en_list
	end
	if #en_list == 0 then
		en_list = ru_list
	end
	return { ru = ru_list, en = en_list }
end

function H.upd_fetch_changelog(target_ver, on_done)
	local urls = {}
	for _, m in ipairs(K.UPD_MIRRORS) do
		urls[#urls + 1] = H.upd_mirror_url(m, target_ver, "changelog.txt")
	end
	for _, m in ipairs(K.UPD_MIRRORS) do
		urls[#urls + 1] = H.upd_mirror_url(m, "main", "changelog.txt")
	end
	H.upd_fetch(urls, 1, 6, function(body)
		return type(body) == "string" and #body > 0 and not body:find("^%s*<")
	end, function(ok, body)
		if ok then
			on_done(H.upd_parse_changelog(body, target_ver))
		else
			on_done(nil)
		end
	end)
end

function H.upd_open_card(mode)
	local u = state.upd
	u.card_open = true
	u.card_mode = mode or "whatsnew"
	u.card_opened_at = os.clock()
	u.mouse_down = false
	u.scroll = 0
	u.max_scroll = 0
	u.sb_rect = nil
	u.sb_drag = nil
end

function H.upd_wrap_lines(font, fsz, text, max_w)
	local lines = {}
	local cur = ""
	for word in tostring(text or ""):gmatch("%S+") do
		local cand = (cur == "") and word or (cur .. " " .. word)
		if cur ~= "" and Render.TextSize(font, fsz, cand).x > max_w then
			lines[#lines + 1] = cur
			cur = word
		else
			cur = cand
		end
	end
	if cur ~= "" then
		lines[#lines + 1] = cur
	end
	if #lines == 0 then
		lines[1] = ""
	end
	return lines
end

function H.upd_notes_for_card()
	local u = state.upd
	local lang = localization.GetLanguage()
	local is_ru = (lang == "ru")
	if u.card_mode == "avail" or u.card_mode == "downloading" or u.card_mode == "ready" then
		if u.remote_notes then
			local list = is_ru and u.remote_notes.ru or u.remote_notes.en
			if list and #list > 0 then
				return list
			end
		end
		return { L("ivp_upd_card_fallback") }
	end
	local local_list = is_ru and K.CHANGELOG.ru or K.CHANGELOG.en
	if local_list and #local_list > 0 then
		return local_list
	end
	return K.CHANGELOG.en or { L("ivp_upd_card_fallback") }
end

function H.upd_sections_for_card()
	local u = state.upd
	if u.card_mode == "avail" or u.card_mode == "downloading" or u.card_mode == "ready" then
		return { { ver = tostring(u.latest or K.VERSION), items = H.upd_notes_for_card() } }
	end
	local is_ru = (localization.GetLanguage() == "ru")
	local hist = K.CHANGELOG_HISTORY
	if type(hist) == "table" and #hist > 0 then
		local out = {}
		for i = 1, #hist do
			local e = hist[i]
			local list = (is_ru and e.ru or e.en) or e.en
			if list and #list > 0 then
				out[#out + 1] = { ver = e.ver, items = list }
			end
		end
		if #out > 0 then
			return out
		end
	end
	return { { ver = K.VERSION, items = H.upd_notes_for_card() } }
end

function H.upd_get_layout(text_w)
	local u = state.upd
	local lang = localization.GetLanguage()
	local c = u.layout_cache
	if c
		and c.mode == u.card_mode
		and c.latest == u.latest
		and c.notes == u.remote_notes
		and c.lang == lang
		and c.text_w == text_w
		and c.font_n == R.font_n
		and c.font_b == R.font_b
	then
		return c
	end
	local sections = H.upd_sections_for_card()
	local multi_ver = (#sections > 1)
	local wrapped_secs = {}
	local y = 0
	for s_i = 1, #sections do
		local sec = sections[s_i]
		local s_items = sec.items or {}
		local sy0 = y
		local v_lbl = tostring(sec.ver or "")
		local vpw = 0
		if multi_ver then
			vpw = Render.TextSize(R.font_b, 11, v_lbl).x + 12
			y = y + 24
		end
		local w_bullets = {}
		for b_i = 1, #s_items do
			local lines = H.upd_wrap_lines(R.font_n, 13, s_items[b_i], text_w)
			local bh = #lines * 17
			local by0 = y
			w_bullets[#w_bullets + 1] = { lines = lines, bh = bh, y0 = by0, y1 = by0 + bh }
			y = y + bh + 6
		end
		if multi_ver and s_i < #sections then
			y = y + 8
		end
		wrapped_secs[#wrapped_secs + 1] = { ver = v_lbl, vpw = vpw, y0 = sy0, y1 = y, bullets = w_bullets }
	end
	c = {
		mode = u.card_mode,
		latest = u.latest,
		notes = u.remote_notes,
		lang = lang,
		text_w = text_w,
		font_n = R.font_n,
		font_b = R.font_b,
		multi_ver = multi_ver,
		content_h = y,
		sections = wrapped_secs,
	}
	u.layout_cache = c
	return c
end

function H.upd_install(target_ver, manual)
	local u = state.upd
	if u.st == "downloading" and (os.clock() - (u.busy_since or 0)) <= 125 then
		return
	end
	u.req_id = (u.req_id or 0) + 1
	local my_id = u.req_id
	u.st = "downloading"
	u.busy_since = os.clock()
	u.latest = target_ver
	H.upd_refresh_ui()
	local urls = {}
	for _, m in ipairs(K.UPD_MIRRORS) do
		urls[#urls + 1] = H.upd_mirror_url(m, target_ver, K.UPD_FILE)
	end
	H.upd_fetch(urls, 1, 15, function(body)
		return H.upd_validate_script(body, target_ver)
	end, function(ok, body)
		if u.req_id ~= my_id then
			return
		end
		if not ok then
			u.st = "err"
			u.err = tostring(body or "dl")
			H.upd_refresh_ui()
			return
		end
		if body:sub(1, 3) == "\239\187\191" then
			body = body:sub(4)
		end
		local path = H.upd_script_path()
		local wrote = path ~= nil and H.upd_write_file(path, body) and H.upd_read_file(path) == body
		if not wrote then
			local fname = (path and path:match("([^/]+)$")) or K.UPD_FILE
			local rel_path = "scripts/" .. fname
			if rel_path ~= path and H.upd_write_file(rel_path, body) and H.upd_read_file(rel_path) == body then
				path = rel_path
				wrote = true
			end
		end
		if not wrote then
			if Log and type(Log.Write) == "function" then
				Log.Write("[Better Invoker] Update write failed: " .. tostring(path or "nil"))
			end
			u.st = "nowrite"
			u.err = "write"
			H.upd_refresh_ui()
			return
		end
		local path_low = path:lower()
		local all_files = H.upd_scan_files(true)
		for i = 1, #all_files do
			local f = all_files[i]
			if f.path:lower() ~= path_low then
				if os and type(os.remove) == "function" then
					os.remove(f.path)
				end
				if H.upd_read_file(f.path) == nil and Log and type(Log.Write) == "function" then
					Log.Write("[Better Invoker] Cleaned duplicate after update: " .. f.name)
				end
			end
		end
		H.upd_kv_set("upd_post_ver", target_ver)
		u.st = "ready"
		u.pending_reload = true
		local in_game_now = Engine and type(Engine.IsInGame) == "function" and Engine.IsInGame()
		u.force_reload = (manual and not in_game_now) and true or false
		u.reload_at = os.clock() + 1.2
		if u.card_open then
			u.card_mode = "ready"
		end
		H.upd_refresh_ui()
		if Render and type(Render.CenteredNotification) == "function" then
			Render.CenteredNotification(string.format(L("ivp_upd_toast_ready"), target_ver), 5.0)
		end
	end, function()
		return u.req_id ~= my_id
	end)
end

function H.upd_check(manual)
	local u = state.upd
	local clk = os.clock()
	if u.st == "downloading" and (clk - (u.busy_since or 0)) <= 125 then
		return
	end
	if u.st == "checking" and (clk - (u.busy_since or 0)) <= 30 then
		return
	end
	local mode = ui.upd_mode and ui.upd_mode:Get() or 0
	if not manual and mode == 2 then
		return
	end
	u.req_id = (u.req_id or 0) + 1
	local my_id = u.req_id
	u.st = "checking"
	u.busy_since = clk
	H.upd_refresh_ui()
	local urls = {}
	for _, m in ipairs(K.UPD_MIRRORS) do
		urls[#urls + 1] = H.upd_mirror_url(m, "main", "version.txt")
	end
	H.upd_fetch(urls, 1, 6, function(body)
		return H.upd_parse_ver(body) ~= nil and not body:find("<")
	end, function(ok, body)
		if u.req_id ~= my_id then
			return
		end
		if not ok then
			u.st = "err"
			u.err = tostring(body or "ver")
			H.upd_refresh_ui()
			return
		end
		local rv_t = H.upd_parse_ver(body)
		local cv_t = H.upd_parse_ver(K.VERSION)
		if not rv_t or not cv_t then
			u.st = "err"
			H.upd_refresh_ui()
			return
		end
		local rv = string.format("v%d.%d.%d", rv_t[1], rv_t[2], rv_t[3])
		if H.upd_ver_cmp(rv_t, cv_t) <= 0 then
			u.checked_latest = true
			u.st = u.pending_reload and "ready" or "idle"
			H.upd_refresh_ui()
			if manual and not u.pending_reload and Render and type(Render.CenteredNotification) == "function" then
				Render.CenteredNotification(string.format(L("ivp_upd_toast_latest"), K.VERSION), 4.0)
			end
			return
		end
		u.latest = rv
		local cur_mode = ui.upd_mode and ui.upd_mode:Get() or 0
		if not manual and cur_mode == 1 then
			H.upd_install(rv, false)
			return
		end
		u.st = "avail"
		H.upd_refresh_ui()
		H.upd_fetch_changelog(rv, function(notes)
			if u.req_id ~= my_id then
				return
			end
			u.remote_notes = notes
			local skip_ver = tostring(H.upd_kv_get("upd_skip_ver", "") or "")
			local in_game = Engine and type(Engine.IsInGame) == "function" and Engine.IsInGame()
			if manual or ((not in_game) and rv ~= skip_ver and u.auto_shown ~= rv) then
				u.auto_shown = rv
				H.upd_open_card("avail")
			elseif u.notified ~= rv then
				u.notified = rv
				if Render and type(Render.CenteredNotification) == "function" then
					Render.CenteredNotification(string.format(L("ivp_upd_toast_avail"), rv), 6.0)
				end
			end
		end)
	end, function()
		return u.req_id ~= my_id
	end)
end

function H.upd_dedup_on_load()
	local inst = _G and _G["__ivp_inst"] or nil
	if type(inst) == "table" then
		inst.loaded = true
	end
	if _G then
		_G["__ivp_scan"] = nil
	end
	local u = state.upd
	local removed, locked, need_reload = H.upd_consolidate_files()
	u.dup_warn = (locked > 0) and locked or nil
	if locked > 0 and Render and type(Render.CenteredNotification) == "function" then
		Render.CenteredNotification(string.format(L("ivp_upd_toast_dedup_lock"), locked), 9.0)
	end
	if removed > 0 then
		if need_reload then
			H.upd_kv_set("dup_cleaned", tostring(removed))
			local now_ts = (os and type(os.time) == "function") and os.time() or 0
			local last_ts = tonumber(H.upd_kv_get("dup_reload_at", 0)) or 0
			if now_ts == 0 or (now_ts - last_ts) >= 60 then
				u.dup_reload_at = os.clock() + 1.0
				u.pending_reload = true
			elseif Render and type(Render.CenteredNotification) == "function" then
				Render.CenteredNotification(string.format(L("ivp_upd_toast_dedup"), removed), 7.0)
			end
		elseif Render and type(Render.CenteredNotification) == "function" then
			Render.CenteredNotification(string.format(L("ivp_upd_toast_dedup"), removed), 7.0)
		end
	end
	local prev_cleaned = tonumber(H.upd_kv_get("dup_cleaned", "")) or 0
	if prev_cleaned > 0 and not u.dup_reload_at then
		H.upd_kv_set("dup_cleaned", nil)
		if Render and type(Render.CenteredNotification) == "function" then
			Render.CenteredNotification(string.format(L("ivp_upd_toast_dedup"), prev_cleaned), 7.0)
		end
	end
end

function H.upd_tick()
	local u = state.upd
	local clk = os.clock()
	if clk - (u.last_tick or 0) < 0.05 then
		return
	end
	u.last_tick = clk
	local lang = localization.GetLanguage()
	local cur_mode_ui = ui.upd_mode and ui.upd_mode:Get() or 0
	if u.last_lang ~= lang or u.last_mode ~= cur_mode_ui then
		H.upd_refresh_ui()
	end
	local in_game = Engine and type(Engine.IsInGame) == "function" and Engine.IsInGame()
	if (not u.post_checked) and not in_game then
		u.post_checked = true
		local pv = tostring(H.upd_kv_get("upd_post_ver", "") or "")
		if pv == K.VERSION then
			H.upd_kv_set("upd_post_ver", nil)
			H.upd_open_card("done")
		end
	end
	if u.dup_reload_at and clk >= u.dup_reload_at and not in_game then
		u.dup_reload_at = nil
		local now_ts = (os and type(os.time) == "function") and os.time() or 0
		if now_ts > 0 then
			H.upd_kv_set("dup_reload_at", now_ts)
		end
		if Engine and type(Engine.ReloadScriptSystem) == "function" then
			Engine.ReloadScriptSystem()
		end
		return
	end
	if u.pending_reload and u.reload_at and clk >= u.reload_at then
		if (not in_game) or u.force_reload then
			u.reload_at = nil
			if Engine and type(Engine.ReloadScriptSystem) == "function" then
				Engine.ReloadScriptSystem()
			end
			return
		end
	end
	if cur_mode_ui == 2 then
		return
	end
	if u.first then
		if clk - u.start_clock >= 2.0 then
			u.first = false
			u.next_tick = clk + K.UPD_CHECK_SEC
			H.upd_check(false)
		end
	elseif clk >= u.next_tick then
		u.next_tick = clk + K.UPD_CHECK_SEC
		H.upd_check(false)
	end
end

function H.upd_draw_btn(id, bx, by, bw, bh, label, accent_fill, e, ac)
	local hov = Input.IsCursorInRect(bx, by, bw, bh)
	local u = state.upd
	u.btns[#u.btns + 1] = { id = id, x = bx, y = by, w = bw, h = bh }
	local bg, bdr, txt
	if accent_fill == "primary" then
		local boost = hov and 18 or 0
		bg = Color(math.min(255, ac.r + boost), math.min(255, ac.g + boost), math.min(255, ac.b + boost), math.floor((hov and 245 or 220) * e))
		bdr = Color(math.min(255, ac.r + 25), math.min(255, ac.g + 25), math.min(255, ac.b + 25), math.floor(235 * e))
		txt = Color(255, 255, 255, math.floor(255 * e))
	elseif accent_fill == "soft" then
		bg = Color(255, 255, 255, math.floor((hov and 26 or 14) * e))
		bdr = Color(255, 255, 255, math.floor((hov and 48 or 24) * e))
		txt = Color(230, 234, 242, math.floor(245 * e))
	else
		bg = Color(255, 255, 255, math.floor((hov and 16 or 6) * e))
		bdr = Color(255, 255, 255, math.floor((hov and 30 or 12) * e))
		txt = Color(175, 182, 196, math.floor((hov and 245 or 200) * e))
	end
	Render.FilledRect(Vec2(bx, by), Vec2(bx + bw, by + bh), bg, 6, Enum.DrawFlags.RoundCornersAll)
	Render.Rect(Vec2(bx, by), Vec2(bx + bw, by + bh), bdr, 6, Enum.DrawFlags.RoundCornersAll, 1)
	local tsz = H.text_size(R.font_b, 12, label)
	Render.Text(R.font_b, 12, label, Vec2(bx + math.floor((bw - tsz.x) * 0.5), by + math.floor((bh - tsz.y) * 0.5)), txt)
end

function H.upd_draw_card()
	local u = state.upd
	if not u.card_open then
		if u.card_rect ~= nil then
			u.card_rect = nil
			u.btns = {}
			u.sb_rect = nil
			u.sb_drag = nil
		end
		return
	end
	local in_game = Engine and type(Engine.IsInGame) == "function" and Engine.IsInGame()
	if in_game and u.card_mode == "done" then
		u.card_open = false
		u.card_rect = nil
		u.btns = {}
		u.sb_rect = nil
		u.sb_drag = nil
		return
	end
	H.ensure_render()
	local scr = Render.ScreenSize()
	local ac = H.primary_color()
	local clk = os.clock()
	local t = H.clamp((clk - (u.card_opened_at or clk)) / 0.18, 0, 1)
	local inv_t = 1 - t
	local e = 1 - inv_t * inv_t * inv_t

	local w = 368
	local pad = 16
	local text_w = w - pad * 2 - 26
	local layout = H.upd_get_layout(text_w)
	local wrapped_secs = layout.sections
	local multi_ver = layout.multi_ver
	local content_h = layout.content_h
	local max_view_h = math.max(150, math.min(310, math.floor(scr.y * 0.42)))
	local view_h = math.min(content_h, max_view_h)
	u.max_scroll = math.max(0, content_h - view_h)
	u.scroll = H.clamp(u.scroll or 0, 0, u.max_scroll)

	local is_dl = (u.st == "downloading")
	local is_ready = (u.pending_reload == true) or (u.card_mode == "ready")
	local is_avail = (u.card_mode == "avail") and (not is_ready)
	local extra_h = (is_dl or is_ready) and 28 or 0
	local header_h = 46
	local footer_h = 30
	local h = pad + header_h + 10 + view_h + extra_h + 10 + footer_h + pad

	local px = math.max(12, math.floor(scr.x - w - 20))
	local py = math.floor(64 + (1 - e) * 8)
	u.card_rect = { x = px, y = py, w = w, h = h }
	u.btns = {}

	Render.FilledRect(Vec2(px - 2, py + 3), Vec2(px + w + 2, py + h + 5), Color(0, 0, 0, math.floor(110 * e)), 12, Enum.DrawFlags.RoundCornersAll)
	Render.FilledRect(Vec2(px, py), Vec2(px + w, py + h), Color(15, 16, 20, math.floor(244 * e)), 10, Enum.DrawFlags.RoundCornersAll)
	Render.Rect(Vec2(px, py), Vec2(px + w, py + h), Color(255, 255, 255, math.floor(26 * e)), 10, Enum.DrawFlags.RoundCornersAll, 1)
	Render.FilledRect(Vec2(px + 12, py), Vec2(px + w - 12, py + 2), Color(ac.r, ac.g, ac.b, math.floor(220 * e)), 1, Enum.DrawFlags.RoundCornersAll)

	local ih = H.img("panorama/images/spellicons/invoker_invoke_png.vtex_c")
	local ix = px + pad
	local iy = py + pad + 2
	if ih then
		Render.Image(ih, Vec2(ix, iy), Vec2(24, 24), Color(255, 255, 255, math.floor(255 * e)), 5, Enum.DrawFlags.RoundCornersAll, Vec2(0, 0), Vec2(1, 1), 0)
	end

	local tx = ix + 34
	Render.Text(R.font_b, 14, L("ivp_upd_card_title"), Vec2(tx, py + pad - 1), Color(242, 244, 248, math.floor(255 * e)))
	local sub_key = "ivp_upd_card_sub_cur"
	if u.card_mode == "done" or is_ready then
		sub_key = "ivp_upd_card_sub_done"
	elseif is_avail then
		sub_key = "ivp_upd_card_sub_avail"
	end
	Render.Text(R.font_n, 12, L(sub_key), Vec2(tx, py + pad + 17), Color(158, 165, 178, math.floor(230 * e)))

	local pill_text = K.VERSION
	local pill_col = Color(ac.r, ac.g, ac.b, math.floor(225 * e))
	local pill_bg = Color(ac.r, ac.g, ac.b, math.floor(38 * e))
	if is_avail or is_dl then
		pill_text = K.VERSION .. " -> " .. tostring(u.latest or K.VERSION)
	elseif is_ready or u.card_mode == "done" then
		pill_text = tostring(u.latest or K.VERSION)
		pill_col = Color(94, 224, 140, math.floor(245 * e))
		pill_bg = Color(94, 224, 140, math.floor(36 * e))
	end
	local psz = H.text_size(R.font_b, 11, pill_text)
	local pw = psz.x + 14
	local ph = 20
	local cx = px + w - pad - 20
	local cy = py + pad + 1
	local pbx = cx - pw - 8
	local pby = cy + 1
	Render.FilledRect(Vec2(pbx, pby), Vec2(pbx + pw, pby + ph), pill_bg, 5, Enum.DrawFlags.RoundCornersAll)
	Render.Text(R.font_b, 11, pill_text, Vec2(pbx + 7, pby + 3), pill_col)

	local xhov = Input.IsCursorInRect(cx, cy, 20, 20)
	u.btns[#u.btns + 1] = { id = "close", x = cx, y = cy, w = 20, h = 20 }
	Render.FilledRect(Vec2(cx, cy), Vec2(cx + 20, cy + 20), Color(255, 255, 255, math.floor((xhov and 30 or 12) * e)), 5, Enum.DrawFlags.RoundCornersAll)
	Render.Text(R.font_b, 11, "X", Vec2(cx + 6, cy + 3), Color(210, 215, 224, math.floor((xhov and 255 or 200) * e)))

	local div_y = py + pad + header_h
	Render.FilledRect(Vec2(px + pad, div_y), Vec2(px + w - pad, div_y + 1), Color(255, 255, 255, math.floor(16 * e)))

	local body_top = div_y + 10
	local body_bot = body_top + view_h
	if (u.max_scroll or 0) > 0 and content_h > 0 then
		local trk_x = px + w - 12
		local trk_y0 = body_top + 2
		local trk_h = math.max(24, view_h - 4)
		local th_h = math.max(24, math.floor(trk_h * (view_h / content_h)))
		local travel = math.max(1, trk_h - th_h)
		if u.sb_drag then
			if Input.IsKeyDown(Enum.ButtonCode.KEY_MOUSE1, true) then
				local _, cur_my = Input.GetCursorPos()
				local new_ty = H.clamp(cur_my - (u.sb_drag.grab or 0), trk_y0, trk_y0 + travel)
				u.scroll = H.clamp(((new_ty - trk_y0) / travel) * u.max_scroll, 0, u.max_scroll)
			else
				u.sb_drag = nil
			end
		end
		local th_y = trk_y0 + math.floor(travel * ((u.scroll or 0) / u.max_scroll))
		u.sb_rect = {
			x = trk_x - 8,
			y = trk_y0 - 4,
			w = 20,
			h = trk_h + 8,
			trk_x = trk_x,
			trk_y0 = trk_y0,
			trk_h = trk_h,
			th_y = th_y,
			th_h = th_h,
			travel = travel,
		}
	else
		u.sb_rect = nil
		u.sb_drag = nil
	end
	local scroll_px = math.floor(u.scroll or 0)
	local base_y = body_top - scroll_px
	local vis_top = scroll_px - 24
	local vis_bot = scroll_px + view_h + 24
	local col_cur_bg = Color(ac.r, ac.g, ac.b, math.floor(38 * e))
	local col_cur_fg = Color(ac.r, ac.g, ac.b, math.floor(240 * e))
	local col_old_bg = Color(255, 255, 255, math.floor(16 * e))
	local col_old_fg = Color(175, 182, 196, math.floor(225 * e))
	local col_rule = Color(255, 255, 255, math.floor(14 * e))
	local col_dot = Color(ac.r, ac.g, ac.b, math.floor(235 * e))
	local col_txt = Color(224, 228, 236, math.floor(245 * e))
	Render.PushClip(Vec2(px + pad, body_top), Vec2(px + w - pad, body_bot), false)
	for s_i = 1, #wrapped_secs do
		local sec = wrapped_secs[s_i]
		if sec.y0 > vis_bot then
			break
		end
		if sec.y1 >= vis_top then
			if multi_ver then
				local sy = base_y + sec.y0
				if sy + 20 >= body_top and sy <= body_bot then
					local vpw = sec.vpw
					local is_cur_v = (s_i == 1)
					Render.FilledRect(Vec2(px + pad, sy), Vec2(px + pad + vpw, sy + 18), is_cur_v and col_cur_bg or col_old_bg, 4, Enum.DrawFlags.RoundCornersAll)
					Render.Text(R.font_b, 11, sec.ver, Vec2(px + pad + 6, sy + 2), is_cur_v and col_cur_fg or col_old_fg)
					Render.FilledRect(Vec2(px + pad + vpw + 8, sy + 9), Vec2(px + w - pad - 10, sy + 10), col_rule)
				end
			end
			local w_bullets = sec.bullets
			for b_i = 1, #w_bullets do
				local b = w_bullets[b_i]
				if b.y0 > vis_bot then
					break
				end
				if b.y1 >= vis_top then
					local by = base_y + b.y0
					Render.FilledCircle(Vec2(px + pad + 4, by + 8), 2.5, col_dot)
					local lines = b.lines
					for j = 1, #lines do
						local ly = by + (j - 1) * 17
						if ly + 17 >= body_top and ly <= body_bot then
							Render.Text(R.font_n, 13, lines[j], Vec2(px + pad + 14, ly), col_txt)
						end
					end
				end
			end
		end
	end
	Render.PopClip()

	if u.sb_rect then
		local sb = u.sb_rect
		local sb_hov = (u.sb_drag ~= nil) or Input.IsCursorInRect(sb.x, sb.y, sb.w, sb.h)
		Render.FilledRect(Vec2(sb.trk_x, sb.trk_y0), Vec2(sb.trk_x + 6, sb.trk_y0 + sb.trk_h), Color(255, 255, 255, math.floor((sb_hov and 28 or 18) * e)), 3, Enum.DrawFlags.RoundCornersAll)
		Render.FilledRect(Vec2(sb.trk_x, sb.th_y), Vec2(sb.trk_x + 6, sb.th_y + sb.th_h), Color(ac.r, ac.g, ac.b, math.floor((sb_hov and 245 or 185) * e)), 3, Enum.DrawFlags.RoundCornersAll)
	end

	y = body_bot
	if is_dl then
		Render.Text(R.font_n, 12, L("ivp_upd_card_dl"), Vec2(px + pad, y), Color(180, 186, 198, math.floor(240 * e)))
		local bar_y = y + 17
		local bar_w = w - pad * 2
		Render.FilledRect(Vec2(px + pad, bar_y), Vec2(px + pad + bar_w, bar_y + 4), Color(255, 255, 255, math.floor(20 * e)), 2, Enum.DrawFlags.RoundCornersAll)
		local seg_w = math.floor(bar_w * 0.35)
		local travel = bar_w - seg_w
		local phase = (clk * 1.4) % 1
		local sx = px + pad + math.floor(travel * phase)
		Render.FilledRect(Vec2(sx, bar_y), Vec2(sx + seg_w, bar_y + 4), Color(ac.r, ac.g, ac.b, math.floor(235 * e)), 2, Enum.DrawFlags.RoundCornersAll)
	elseif is_ready then
		Render.Text(R.font_n, 12, L("ivp_upd_card_ready"), Vec2(px + pad, y + 4), Color(94, 224, 140, math.floor(245 * e)))
	end

	local fy = py + h - pad - footer_h
	local inner_w = w - pad * 2
	if is_ready then
		local bw1 = math.floor((inner_w - 8) * 0.6)
		local bw2 = inner_w - 8 - bw1
		H.upd_draw_btn("reload", px + pad, fy, bw1, footer_h, L("ivp_upd_btn_reload"), "primary", e, ac)
		H.upd_draw_btn("later", px + pad + bw1 + 8, fy, bw2, footer_h, L("ivp_upd_btn_later"), "soft", e, ac)
	elseif is_avail then
		local gap = 6
		local bw3 = math.floor((inner_w - gap * 2) * 0.30)
		local bw2 = math.floor((inner_w - gap * 2) * 0.28)
		local bw1 = inner_w - gap * 2 - bw2 - bw3
		H.upd_draw_btn("update", px + pad, fy, bw1, footer_h, L("ivp_upd_btn_update"), "primary", e, ac)
		H.upd_draw_btn("later", px + pad + bw1 + gap, fy, bw2, footer_h, L("ivp_upd_btn_later"), "soft", e, ac)
		H.upd_draw_btn("skip", px + pad + bw1 + gap + bw2 + gap, fy, bw3, footer_h, L("ivp_upd_btn_skip"), "ghost", e, ac)
	else
		H.upd_draw_btn("ok", px + pad, fy, inner_w, footer_h, L("ivp_upd_btn_ok"), "soft", e, ac)
	end
end

function H.upd_on_key(data)
	local u = state.upd
	if not u.card_open or not data then
		return true
	end
	if data.key == Enum.ButtonCode.KEY_ESCAPE and data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN then
		u.card_open = false
		u.sb_drag = nil
		return false
	end
	local mx, my = Input.GetCursorPos()
	local r = u.card_rect
	local inside = r and mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h
	local is_scroll_up = (data.event == Enum.EKeyEvent.EKeyEvent_SCROLL_UP)
		or (data.key == Enum.ButtonCode.KEY_MWHEELUP and data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN)
	local is_scroll_down = (data.event == Enum.EKeyEvent.EKeyEvent_SCROLL_DOWN)
		or (data.key == Enum.ButtonCode.KEY_MWHEELDOWN and data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN)
	if (is_scroll_up or is_scroll_down) and inside then
		if (u.max_scroll or 0) > 0 then
			local step = is_scroll_up and -42 or 42
			u.scroll = H.clamp((u.scroll or 0) + step, 0, u.max_scroll)
		end
		return false
	end
	if data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN and (u.max_scroll or 0) > 0 and (inside or not Heroes.GetLocal()) then
		if data.key == Enum.ButtonCode.KEY_UP or data.key == Enum.ButtonCode.KEY_DOWN
			or data.key == Enum.ButtonCode.KEY_PAGEUP or data.key == Enum.ButtonCode.KEY_PAGEDOWN
		then
			local kstep = (data.key == Enum.ButtonCode.KEY_UP) and -34
				or (data.key == Enum.ButtonCode.KEY_DOWN) and 34
				or (data.key == Enum.ButtonCode.KEY_PAGEUP) and -140
				or 140
			u.scroll = H.clamp((u.scroll or 0) + kstep, 0, u.max_scroll)
			return false
		end
	end
	if data.key ~= Enum.ButtonCode.KEY_MOUSE1 then
		return true
	end
	if data.event == Enum.EKeyEvent.EKeyEvent_KEY_DOWN then
		local sb = u.sb_rect
		if sb and (u.max_scroll or 0) > 0 and mx >= sb.x and mx <= sb.x + sb.w and my >= sb.y and my <= sb.y + sb.h then
			if my >= sb.th_y and my <= sb.th_y + sb.th_h then
				u.sb_drag = { grab = my - sb.th_y }
			else
				local new_ty = H.clamp(my - sb.th_h * 0.5, sb.trk_y0, sb.trk_y0 + sb.travel)
				u.scroll = H.clamp(((new_ty - sb.trk_y0) / sb.travel) * u.max_scroll, 0, u.max_scroll)
				u.sb_drag = { grab = sb.th_h * 0.5 }
			end
			u.mouse_down = true
			return false
		end
		if inside then
			u.mouse_down = true
			return false
		end
		return true
	elseif data.event == Enum.EKeyEvent.EKeyEvent_KEY_UP then
		if u.sb_drag then
			u.sb_drag = nil
			u.mouse_down = false
			return false
		end
		if not u.mouse_down and not inside then
			return true
		end
		u.mouse_down = false
		if inside then
			for i = 1, #u.btns do
				local b = u.btns[i]
				if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
					if b.id == "close" or b.id == "later" or b.id == "ok" then
						u.card_open = false
					elseif b.id == "skip" then
						if u.latest then
							H.upd_kv_set("upd_skip_ver", u.latest)
						end
						u.card_open = false
					elseif b.id == "update" then
						if u.latest then
							H.upd_install(u.latest, true)
						end
					elseif b.id == "reload" then
						if Engine and type(Engine.ReloadScriptSystem) == "function" then
							Engine.ReloadScriptSystem()
						end
					end
					break
				end
			end
			return false
		end
	end
	return true
end

if ui.upd_check then
	ui.upd_check:SetCallback(function()
		H.upd_check(true)
	end)
end
if ui.upd_changelog then
	ui.upd_changelog:SetCallback(function()
		local u = state.upd
		if u.card_open then
			u.card_open = false
			return
		end
		local mode = u.pending_reload and "ready" or ((u.st == "avail") and "avail" or "whatsnew")
		H.upd_open_card(mode)
	end)
end
if ui.upd_reload then
	ui.upd_reload:SetCallback(function()
		if Engine and type(Engine.ReloadScriptSystem) == "function" then
			Engine.ReloadScriptSystem()
		end
	end)
end

function script.OnFrame()
	H.upd_draw_card()
end

function script.OnUpdateEx()
	H.upd_tick()
end

function script.OnGameEnd()
	H.reset_match_state()
end

function script.OnScriptsLoaded()
	H.load_store()
	H.load_presets()
	H.load_ss_filter_prefs()
	H.load_full_presets()
	H.upd_dedup_on_load()
	H.upd_refresh_ui()
end

return script