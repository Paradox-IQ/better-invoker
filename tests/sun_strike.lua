-- Run from the repository root with Lua 5.4 or newer. No game client required.
local file = assert(io.open("invoker_pro.lua", "r"))
local code = file:read("*a"):gsub("\r\n", "\n")
file:close()
assert(load(code, "@invoker_pro.lua"))

local function yes() return true end
local function no() return false end
local function zero() return 0 end
local function vec(x, y, z) return { x = x, y = y, z = z or 0 } end
local me, target = {}, { pos = vec(500, 300) }
local tr = {}
local state = { enemies = { [target] = tr }, ss_shots = {} }
local now, available, after_invoke, cast = 10, false, nil, nil
local H = {
	is_target_eligible = yes, should_skip_ss_after_tornado_miss = no, is_hero_channelling = no,
	is_invis_or_fading = no, ss_in_camera = yes, queue_len = zero, ss_allies_overkilling = no,
	get_alive_structures = function() return {} end, pos_hits_structure = no, segment_hits_structure = no,
	clamp_traversable = function(_, p) return p end, mark_auto_order_tick = no, watch_cast_guard = no,
	ss_raw_damage = function() return 400 end, ss_split_count = function() return 1 end,
	ss_eff_hp = function() return target.hp end,
	is_invoked = function() return available end,
	queue_invoke = function(_, _, _, done) after_invoke = done return true end,
}
local off = { Get = no }
local bkb_mods = assert(code:match("\n%s*BKB_MODS = (%b{})"))
local env = setmetatable({
	H = H, state = state, Vector = vec,
	K = { BKB_MODS = assert(load("return " .. bkb_mods, "@BKB_MODS", "t", {}))(), SPELLS = { sun_strike = {} } },
	ui = setmetatable({ ss_steady_check = { Get = yes }, ss_enable = { Get = yes },
		ss_walk_time = { Get = function() return 1.6 end }, ss_idle_time = { Get = function() return 1.2 end } },
		{ __index = function() return off end }),
	GameRules = { GetGameTime = function() return now end },
	NetChannel = { GetAvgLatency = function() return 0.04 end },
	Enum = { ModifierState = {} },
	Entity = { IsNPC = yes, IsAlive = yes, IsDormant = no, GetAbsOrigin = function(u) return u.pos end },
	NPC = {
		GetAbility = yes, GetMana = function() return 1000 end, HasState = no, IsStunned = no, IsSilenced = no,
		HasModifier = function(u, name) return u.modifier == name end,
		GetMoveSpeed = function() return tr.ms end, IsRunning = function() return target.running end,
		IsTurning = function() return target.turning end,
		IsAttacking = no, GetUnitName = function() return "dummy" end,
	},
	Ability = {
		IsCastable = yes, GetCooldown = zero, GetCastPoint = zero, GetManaCost = zero, GetLevelSpecialValueFor = zero,
		CastPosition = function(_, point) cast = point end,
	},
}, { __index = _G })

-- Load the production functions without running Umbrella's UI initialization.
for name in ([[
	clamp norm2d copy_vec is_zero_pos dist2d sample_velocity_between enemy_motion_steady
	ss_velocity_fit ss_motion_aim combo_lock_end ss_cast_aim ss_impact_delay target_debuff_immune
	ss_target_still_valid cast_ss_or_cata tick_ss_camera
	ss_cast_lead ss_landing_aim ss_idle_ready winters_curse_release_time
	ss_debug_start ss_debug_tick ss_debug_damage
]]):gmatch("%S+") do
	local fn = assert(code:match("\n(function H%." .. name .. "%(.-\nend)\n"), name)
	assert(load(fn, "@" .. name, "t", env))()
end

local function track(speed, angle, step)
	for k in pairs(tr) do tr[k] = nil end
	tr.straight_since = now - 3
	local dx, dy = math.cos(angle), math.sin(angle)
	H.hero_forward_2d = function() return dx, dy end
	target.hp, target.running, target.turning, target.modifier = 200, true, false, nil
	tr.ms, tr.samples = speed, {}
	for i = math.floor(0.66 / step), 0, -1 do
		local t, noise = i * step, 1.3 * math.sin(1.7 * i)
		tr.samples[#tr.samples + 1] = {
			t = now - t, x = target.pos.x - t * speed * dx + noise, y = target.pos.y - t * speed * dy - noise,
		}
	end
	return vec(target.pos.x + 1.72 * speed * dx, target.pos.y + 1.72 * speed * dy)
end

for _, step in ipairs({ 0.04, 0.05, 0.066, 0.085 }) do
	for _, speed in ipairs({ 245, 315, 395, 465, 550 }) do
		for i = 1, 8 do
			local expected = track(speed, i * math.pi / 4, step)
			local aim = assert(H.ss_cast_aim(me, target, tr, now))
			assert(H.dist2d(aim, expected) < 45)
		end
	end
end

local function invoke()
	local aim = track(320, 0, 0.05)
	available, after_invoke, cast = false, nil, nil
	assert(H.cast_ss_or_cata(me, false, aim, target, "moving", now, true))
	assert(after_invoke and not cast)
	available, now = true, now + 0.1
end

invoke()
target.turning = true
assert(not after_invoke() and not cast)
invoke()
target.running = false
assert(not after_invoke() and not cast)
for _, modifier in ipairs({ "modifier_juggernaut_blade_fury", "modifier_life_stealer_rage", "modifier_black_king_bar_immune" }) do
	invoke()
	target.modifier = modifier
	assert(not after_invoke() and not cast)
end
invoke()
tr.straight_since = now - 0.1
assert(not after_invoke() and not cast)
invoke()
target.hp = 401
assert(not after_invoke() and not cast)
invoke()
target.pos.x = target.pos.x + 32
local expected = track(320, 0, 0.05)
assert(after_invoke() and H.dist2d(cast, expected) < 5)

-- A failed live prediction must also cancel a pending camera cast.
cast = nil
state.ss_cam_pending_cast = { me = me, target = target, kind = "moving", pos = expected, fire_at = now, moved_at = now }
tr.samples = {}
H.tick_ss_camera(me, now)
assert(not cast and not state.ss_cam_pending_cast)
now = now + 3
expected = track(320, math.pi / 2, 0.05)
assert(H.cast_ss_or_cata(me, false, target.pos, target, "moving", now, false))
assert(H.dist2d(cast, expected) < 5)

-- A speed change can precede a change in the fitted movement vector.
track(430, 0, 0.05)
tr.ms = 360
assert(not H.ss_cast_aim(me, target, tr, now))
track(540, 0, 0.05)
H.hero_forward_2d = function() return math.cos(0.20), math.sin(0.20) end
assert(not H.ss_cast_aim(me, target, tr, now))

-- The release time and position must still work when Invoke finishes.
local function landing(left)
	track(320, 0, 0.05)
	tr.invuln, tr.cyclone_end = true, now + left
	available, after_invoke, cast = false, nil, nil
	assert(H.cast_ss_or_cata(me, false, vec(450, 320), target, "landing", now, true))
	assert(after_invoke and not cast)
	available, now = true, now + 0.2
end
landing(1.37)
assert(not after_invoke() and not cast)
landing(1.90)
target.pos = vec(745, 300)
assert(after_invoke() and H.dist2d(cast, target.pos) < 1)
landing(1.90)
tr.invuln, tr.cyclone_end = false, 0
assert(not after_invoke() and not cast)
landing(1.75)
tr.ready_ss_dodge = true
assert(not after_invoke() and not cast)
landing(1.91)
tr.ready_ss_dodge = true
assert(after_invoke() and H.dist2d(cast, target.pos) < 1)
landing(2.30)
assert(not after_invoke() and not cast)

track(320, 0, 0.05)
target.running = false
tr.idle_since, tr.ss_last_lock_at = now - 3, now - 0.2
assert(not H.cast_ss_or_cata(me, false, target.pos, target, "idle", now, false))
assert(not H.cast_ss_or_cata(me, false, target.pos, target, "ctrl", now, false))
tr.hard_disable_end = now + 1.2
assert(not H.cast_ss_or_cata(me, false, target.pos, target, "ctrl", now, false))
tr.hard_disable_end = now + 1.8
assert(H.cast_ss_or_cata(me, false, target.pos, target, "ctrl", now, false))

-- The debug path must never count an unseen target as a confirmed miss.
assert(not state.ss_debug)
local lines = {}
env.ui.debug = { Get = yes }
H.log = function(s) lines[#lines + 1] = s end
expected = track(320, 0, 0.05)
assert(H.cast_ss_or_cata(me, false, expected, target, "moving", now, false))
target.pos = vec(cast.x + 65, cast.y)
H.ss_debug_tick(now + 1.72)
H.ss_debug_damage(target, now + 1.74)
H.ss_debug_tick(now + 2.2)
assert(#lines == 1 and lines[1]:find("distance=65 ") and lines[1]:find("damage=confirmed"))
H.ss_debug_start(me, target, target.pos, "combo", now)
tr.dormant = true
H.ss_debug_tick(now + 1.72)
H.ss_debug_tick(now + 2.2)
assert(#lines == 2 and lines[2]:find("state=unseen") and lines[2]:find("damage=unknown"))
assert(not state.ss_debug)
print("Sun Strike prediction, Invoke, camera, control, immunity and debug checks passed")
