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
local env = setmetatable({
	H = H, state = state, Vector = vec,
	K = { BKB_MODS = { modifier_juggernaut_blade_fury = true }, SPELLS = { sun_strike = {} } },
	ui = setmetatable({ ss_steady_check = { Get = yes }, ss_enable = { Get = yes } },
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
]]):gmatch("%S+") do
	local fn = assert(code:match("\n(function H%." .. name .. "%(.-\nend)\n"), name)
	assert(load(fn, "@" .. name, "t", env))()
end

local function track(speed, angle, step)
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
invoke()
target.modifier = "modifier_juggernaut_blade_fury"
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
print("Sun Strike prediction, Invoke and camera checks passed")
