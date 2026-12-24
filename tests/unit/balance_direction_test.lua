-- Wanted behaviour behind the balance proposal of 2026-12-24 (night light, HUD meter, camouflage), run against the
-- shipped scripts. The tests marked "wanted" fail on 5.43_fix1 and pass since 5.43_fix2.
local T = require("harness")
local noop = function() end
local LOG = setmetatable({ guard = function(_, f) return f end }, { __index = function() return noop end })
local THR = 95   -- unaware stalker, mod_system_stalker_stealth.ltx

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

-- o: hour, light (at the player), sky (sun and hemisphere), stance, speed, dist, kg, kind, section, koeff, ground, rain
local function scene(o)
	local s = { clock = 100000 }
	local cfg = { adaptation = false, glare = false, community = false, npc_nvg = false, scent = true, nvg_sight = 1.3,
		weight = 1, memory = 1, crouch = 0.4, low_crouch = 0.25, notice_time_free = 1, notice_time_alert = 1, notice_time_mutant = 1,
		movement = 1, night_light = 2.25, michiko_patch = false,
		rank_perception = false, long_sight_scoped = false, view_range = 80, fog = false }
	local function object(id)
		return { id = function() return id end, alive = function() return true end, mental_state = function() return 0 end,
			see = function() return false end, object = noop, get_luminocity = function() return o.light end, best_enemy = noop,
			best_danger = noop, item_in_slot = noop, get_total_weight = function() return o.kg or 0 end,
			has_info = function() return false end, position = function() return {} end, name = function() return "x" end,
			visibility_threshold = function() return THR end }
	end
	local actor, npc = object(0), object(5)
	actor.bleeding = 0
	if o.kind then
		local worn = { section = function() return o.section or "outfit" end }
		actor.item_in_slot = function(_, slot) return slot == 7 and worn or nil end
	end
	local sky = { x = o.sky, y = o.sky, z = o.sky }
	local vmm = T.load_script("visual_memory_manager", {
		anim = { danger = 1, free = 0 }, AC_ID = 0, GAME_VERSION = "1.5.3", clamp = clamp,
		time_global = function() return s.clock end, get_console_cmd = function() return "renderer_r4" end,
		IsStalker = function(x) return x ~= nil end, IsMonster = function() return false end, IsOutfit = function() return true end,
		IsMoveState = function(m) return (m == "mcCrouch" and o.stance ~= nil) or (m == "mcAccel" and o.stance == "low") end,
		ini_sys = { r_string_ex = function() return o.kind end, line_exist = function() return o.koeff ~= nil end,
			r_float = function() return o.koeff end },
		level = { get_time_hours = function() return math.floor(o.hour) end,
			get_time_minutes = function() return math.floor(o.hour % 1 * 60 + 0.5) end, rain_factor = function() return o.rain or 0 end },
		level_weathers = { bLevelUnderground = false }, weather = { get_value_vector = function() return sky end },
		db = { actor = actor, storage = {} }, stealth_util = { is_hostile_to_actor = function() return true end },
		stealth_scent = false, stealth_nvg = false, stealth_mcm = { get_config = function(k) return cfg[k] end },
		stealth_log = LOG, RegisterScriptCallback = noop, get_object_squad = noop, ranks = false,
	})
	vmm.slot_in_out({})
	if o.ground then vmm.actor_on_footstep(o.ground) end
	vmm.update_mcm_cache()
	s.vmm = vmm
	function s.look()
		s.clock = s.clock + 130
		return vmm.get_visible_value(npc, actor, 0.13, 0.05, 0.3, 0.5, o.speed or 0, 128, o.dist or 30, 0.15)
	end
	return s
end

local function step(o) return scene(o).look() end

T.test("wanted, night: the same light is never brighter for NPCs after 21:00", function()
	for _, light in ipairs({ 0.05, 0.1, 0.2, 0.3, 0.5 }) do
		local dusk = step({ hour = 20 + 59 / 60, light = light, sky = light })
		local night = step({ hour = 21 + 1 / 60, light = light, sky = light })
		T.ok(dusk > 0, "no detection at all")
		T.ok(night <= dusk + 1e-9, string.format("light %.2f: x%.2f after 21:00", light, night / dusk))
	end
end)

T.test("night: a dark night stays darker than the same light by day", function()
	local day, night = step({ hour = 12, light = 0.02, sky = 0.02 }), step({ hour = 23, light = 0.02, sky = 0.02 })
	T.ok(night < day, string.format("x%.2f", night / day))
end)

T.test("wanted, HUD: the meter is nearly full when a slow detection completes", function()
	local s = scene({ hour = 23, light = 0.05, sky = 0.06, stance = "low", speed = 0.6, kg = 55, kind = "o_medium" })
	local engine, looks, before = 0, 0, 0   -- the engine adds every step and never calms down while it still looks
	while engine < THR and looks < 1000 do
		before = (s.vmm.vis_acc[5] or 0) / THR
		engine = engine + s.look()
		looks = looks + 1
	end
	T.ok(looks * 0.13 > 4 and looks < 1000, "the case must be a slow detection: " .. looks * 0.13 .. " s")
	T.ok(before > 0.9, string.format("meter %.0f%% one look before being spotted after %.1f s", before * 100, looks * 0.13))
end)

T.test("wanted, HUD: a broken line of sight empties the meter, as in the engine", function()
	local npc = { id = function() return 5 end, position = function() return { distance_to_sqr = function() return 1 end } end,
		see = function() return false end, visibility_threshold = function() return 100 end, best_enemy = noop }
	local cfg = { hud_notice_min = 30, hud_ignore_busy = true, monster_alarm = false, monster_alarm_dur = 4000 }
	local ui = T.load_script("stealth_ui", {
		time_global = function() return 100000 end, clamp = clamp, IsStalker = function() return true end,
		IsMonster = function() return false end, xr_combat_ignore = false, at_danger = false,
		db = { actor = { id = function() return 0 end, position = noop }, storage = {} }, level = { object_by_id = function() return npc end },
		stealth_util = { alive = function() return true end, is_hostile_to_actor = function() return true end },
		stealth_noise = { online_npcs = { [5] = true }, is_suspect = function() return false end, remove_from_registry = noop },
		visual_memory_manager = { vis_acc = { [5] = 80 }, vis_last = { [5] = 99000 }, VIEW_LOST_MS = 500, alarm_boost = {} },
		stealth_mcm = { get_config = function(k) return cfg[k] end }, stealth_log = LOG, RegisterScriptCallback = noop,
	})
	ui.on_game_start()
	ui.stealth_ui_update()
	T.eq(ui.status, 0, "status 1 s after the last look")
end)

-- Share of the detection left by the camouflage of a suit; same scene without the suit's camouflage = 1
local function camo(o)
	o.light, o.sky, o.kind, o.dist = 0.1, 0.1, "o_light", o.dist or 31
	local with = step(o)
	o.koeff = nil
	return with / step(o)
end

T.test("camouflage helps a player who stands still", function()
	T.ok(camo({ hour = 12, koeff = 20, ground = "materials\\grass" }) < 0.75)
end)

T.test("wanted, camouflage: rain makes it weaker", function()
	local dry, wet = camo({ hour = 12, koeff = 20, ground = "materials\\grass" }), camo({ hour = 12, koeff = 20, ground = "materials\\grass", rain = 1 })
	T.ok(wet > dry, string.format("x%.2f dry, x%.2f in heavy rain", dry, wet))
end)

T.test("wanted, camouflage: night makes it stronger", function()
	local day, night = camo({ hour = 12, koeff = 20, ground = "materials\\grass" }), camo({ hour = 23, koeff = 20, ground = "materials\\grass" })
	T.ok(night < day, string.format("x%.2f by day, x%.2f at night", day, night))
end)

T.test("wanted, ghillie: camouflage only on natural ground", function()
	local on = camo({ hour = 12, koeff = 20, section = "ghillie_outfit", ground = "materials\\grass" })
	local off = camo({ hour = 12, koeff = 20, section = "ghillie_outfit", ground = "materials\\asphalt" })
	T.ok(on < 0.75, string.format("grass x%.2f", on))
	T.near(off, 1, 1e-9, "asphalt")
end)

return T.run()
