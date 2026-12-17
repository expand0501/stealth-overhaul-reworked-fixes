-- Findings 1, 2, 5, 8, 9 and 10 of the 5.40 review, run against the shipped scripts.
-- Run with LUA_TEST_SRC = the installed original's scripts folder to see them fail there.
local T = require("harness")
local noop = function() end
local LOG = setmetatable({ guard = function(_, f) return f end }, { __index = function() return noop end })

local function object(id, kind, extra)
	local o = { _kind = kind, pos = { distance_to_sqr = function() return 1 end } }
	function o:id() return id end
	function o:alive() return true end
	function o:see() return false end
	function o:object() return nil end
	function o:get_luminocity() return 0.05 end
	function o:best_enemy() return nil end
	function o:item_in_slot() return nil end
	function o:get_total_weight() return 0 end
	function o:has_info() return false end
	function o:position() return self.pos end
	for k, v in pairs(extra or {}) do o[k] = v end
	return o
end

-- Detection step the engine gets for one look of npc at the player
local function step(npc, o)
	local cfg = { adaptation = false, glare = false, community = false, npc_nvg = true, scent = true, nvg_val = 1,
		michiko_patch = false, rank_perception = false, long_sight_scoped = false, view_range = 0, fog_vision = 0 }
	for k, v in pairs(o.cfg or {}) do cfg[k] = v end
	local actor = object(0, "stalker", { bleeding = o.bleeding or 0 })
	local vmm = T.load_script("visual_memory_manager", {
		AC_ID = 0, GAME_VERSION = "1.5.3", time_global = function() return 100000 end,
		get_console_cmd = function() return "renderer_r4" end,
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		IsStalker = function(x) return x._kind == "stalker" end, IsMonster = function(x) return x._kind == "monster" end,
		IsMoveState = function() return false end,
		level = { get_time_hours = function() return o.hour or 23 end, get_time_minutes = function() return 30 end,
			rain_factor = function() return 0 end },
		level_weathers = { bLevelUnderground = false }, weather = {},
		db = { actor = actor, storage = {} },
		stealth_util = { is_hostile_to_actor = function() return false end },
		stealth_nvg = { has_nvg = function(n) return n.nvg == true end },
		stealth_mcm = { get_config = function(k) return cfg[k] end },
		stealth_log = LOG, RegisterScriptCallback = noop,
	})
	vmm.lights_lum = function() return 0.02 end
	vmm.update_mcm_cache()
	return vmm.get_visible_value(npc, actor, 0.13, 0.01, 0.05, 1, 0, o.range or 100, o.dist or 20, 1)
end

local plain, owner = object(5, "stalker"), object(6, "stalker", { nvg = true })

T.test("1: NVG strength never makes an owner see worse than others", function()
	local base = step(plain, {})
	T.ok(base > 0, "no detection at all")
	for _, v in ipairs({ 0, 0.05, 0.7, 1 }) do T.near(step(owner, { cfg = { nvg_val = v } }), base, 1e-9, "strength " .. v) end
end)

T.test("1: NVG strength above 1 still helps owners only", function()
	T.near(step(owner, { cfg = { nvg_val = 2 } }), 2 * step(plain, {}), 1e-9)
	T.near(step(plain, { cfg = { nvg_val = 2 } }), step(plain, {}), 1e-9)
end)

T.test("8: blood scent depends on the distance to the player", function()
	local dog = object(7, "monster")
	for _, range in ipairs({ 30, 150 }) do   -- the mutant's own view range must not matter
		T.near(step(dog, { range = range, dist = 20, bleeding = 0.5 }), 2 * step(dog, { range = range, dist = 20 }), 1e-9, "near, range " .. range)
	end
	T.near(step(dog, { range = 150, dist = 45, bleeding = 0.5 }), step(dog, { range = 150, dist = 45 }), 1e-9, "45 m, limit 40 m")
end)

T.test("1: strength 0 at load keeps the saved NVG owners", function()
	local nvg = T.load_script("stealth_nvg", { GAME_VERSION = "1.5.3", CreateTimeEvent = noop, sr_light = false,
		empty_table = function(t) for k in pairs(t) do t[k] = nil end end, stealth_mcm = { get_config = function() return 0 end } })
	nvg.load_state({ stealth_nvg_ps = { [6] = true } })
	nvg.actor_on_first_update()
	T.eq(nvg.stealth_nvg_ps[6], true)
end)

T.test("2: concealing a corpse suppresses the reaction and claims nothing else", function()
	local tips, calls = {}, {}
	local pos = { distance_to_sqr = function() return 1 end }
	local vec = { set = function(v) return v end, sub = function(v) return v end, magnitude = function() return 1 end, mul = function(v) return v end }
	local body = object(9, "stalker", { alive = function() return false end, character_name = function() return "x" end, pos = pos })
	body.set_visible = function() calls[#calls + 1] = "set_visible" end
	local now = 0
	local td = T.load_script("stealth_takedown", {
		AC_ID = 0, time_global = function() return now end, IsStalker = function(x) return x._kind == "stalker" end,
		IsMoveState = function() return true end, vector = function() return vec end,
		stealth_util = { alive = function(x) return x:alive() end }, stealth_log = LOG,
		stealth_mcm = { get_config = function() return true end },
		db = { actor = object(0, "stalker", { direction = function() return { dotproduct = function() return 1 end } end }), storage = {} },
		level = { iterate_nearest = function(_, _, f) f(body) end }, alife = function() return { object = function() return {} end } end,
		game = { translate_string = function(id) return "T:" .. id end },
		news_manager = { send_tip = function(_, t) tips[#tips + 1] = t end },
	})
	for i = 1, 12 do now = i * 250; td.stealth_takedown_update() end
	T.ok(td.is_corpse_hidden(body), "corpse not registered")
	T.eq(#tips, 1) T.eq(tips[1], "T:ui_st_stealth_corpse_ignored")
	T.eq(#calls, 0, "dead engine calls")
	local saved = {} td.save_state(saved) td.load_state(saved)
	T.ok(td.is_corpse_hidden(body), "lost after save and load")
end)

T.test("9: the dead option is gone from the menu and the defaults", function()
	local mcm = T.load_script("stealth_mcm", { ui_mcm = false, DIK_keys = { DIK_F8 = 66 } })
	T.eq(mcm.get_all_config().noise_hostile_only, nil)
	local seen = {}
	for _, o in ipairs(mcm.on_mcm_load().gr) do seen[o.id] = true end
	T.ok(seen.noise_handoff and seen.scent, "neighbours missing")
	T.ok(not seen.noise_hostile_only, "option still in the menu")
end)

T.test("10: noise stamps carry the place, not the player", function()
	local got = {}
	local stamp = function(...) got[#got + 1] = { n = select("#", ...), ... } end
	local pos = { x = 1 }
	local noise = T.load_script("stealth_noise", {
		AC_ID = 0, time_global = function() return 1000 end, IsStalker = function() return true end, IsWounded = function() return false end,
		character_community = function() return "bandit" end, vec_set = function(p) return p end,
		stealth_util = { alive = function() return true end, is_hostile_to_actor = function() return true end },
		xr_combat_ignore = false, stealth_log = LOG, db = { storage = { [5] = {}, [6] = {} } },
		xr_danger = { set_script_danger = stamp }, at_danger = { set_script_danger = stamp },   -- AlifeTactics active
	})
	noise.investigate(object(5, "stalker"), pos, 2)
	noise.investigate(object(6, "stalker"), pos, 1)
	T.eq(#got, 2)
	for i, grade in ipairs({ "solid", "faint" }) do
		T.eq(got[i][3], nil, "object id") T.eq(got[i][4], pos, "position") T.eq(got[i][5], grade)
	end
end)

T.test("5: the HUD survives a cancelled death", function()
	local registered = {}
	local hud = T.load_script("stealth_hud", {
		class = function() return noop end,
		StealthHud = setmetatable({}, { __call = function() return {} end }),
		get_hud = function() return { AddDialogToRender = noop, RemoveDialogToRender = noop } end,
		RegisterScriptCallback = function(name) registered[name] = (registered[name] or 0) + 1 end,
		UnregisterScriptCallback = function(name) registered[name] = (registered[name] or 0) - 1 end,
		stealth_log = LOG,
	})
	hud.activate_hud()
	T.eq(registered.actor_on_net_destroy, 1, "level-exit cleanup")
	T.eq(registered.actor_on_before_death, nil, "a cancellable death must not remove the HUD")
	hud.deactivate_hud()
	T.eq(registered.actor_on_net_destroy, 0)
end)

return T.run()
