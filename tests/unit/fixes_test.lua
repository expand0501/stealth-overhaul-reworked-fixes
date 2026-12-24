-- Findings 1, 2, 5, 8, 9 and 10 of the 5.40 review, run against the shipped scripts.
-- Run with LUA_TEST_SRC = the installed original's scripts folder to see them fail there.
local T = require("harness")
local noop = function() end
local LOG = setmetatable({ guard = function(_, f) return f end }, { __index = function() return noop end })

local function object(id, kind, extra)
	local o = { _kind = kind, pos = { distance_to_sqr = function() return 1 end } }
	function o:id() return id end
	function o:alive() return true end
	function o:mental_state() return extra and extra.alerted and 1 or 0 end
	function o:see() return false end
	function o:object() return nil end
	function o:get_luminocity() return 0.05 end
	function o:best_enemy() return nil end
	function o:best_danger() return nil end
	function o:item_in_slot() return nil end
	function o:get_total_weight() return 0 end
	function o:has_info() return false end
	function o:position() return self.pos end
	for k, v in pairs(extra or {}) do o[k] = v end
	return o
end

-- Detection step the engine gets for one look of npc at the player
local function step(npc, o)
	local cfg = { adaptation = false, glare = false, community = false, npc_nvg = true, scent = true, nvg_sight = 1,
		weight = 1, memory = 1, crouch = 0.4, low_crouch = 0.25, notice_time_free = 1, notice_time_alert = 1, notice_time_mutant = 1,
		movement = 1, night_light = 2.25,
		michiko_patch = false, rank_perception = false, long_sight_scoped = false, view_range = 80, fog = false }
	for k, v in pairs(o.cfg or {}) do cfg[k] = v end
	local actor = object(0, "stalker", { bleeding = o.bleeding or 0 })
	local vmm = T.load_script("visual_memory_manager", {
		anim = { danger = 1, free = 0 }, AC_ID = 0, GAME_VERSION = "1.5.3", time_global = function() return 100000 end,
		get_console_cmd = function() return "renderer_r4" end,
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		IsStalker = function(x) return x._kind == "stalker" end, IsMonster = function(x) return x._kind == "monster" end,
		IsMoveState = function() return false end, IsOutfit = function() return true end,
		ini_sys = { r_string_ex = function() return o.kind end, line_exist = function() return false end },
		level = { get_time_hours = function() return o.hour or 23 end, get_time_minutes = function() return 30 end,
			rain_factor = function() return 0 end },
		level_weathers = { bLevelUnderground = false }, weather = {},
		db = { actor = actor, storage = {} },
		stealth_util = { is_hostile_to_actor = function() return false end },
		stealth_scent = false, stealth_nvg = { has_nvg = function(n) return n.nvg == true end },
		stealth_mcm = { get_config = function(k) return cfg[k] end },
		stealth_log = LOG, RegisterScriptCallback = noop,
	})
	vmm.lights_lum = function() return 0.02 end
	if o.kind then
		actor.item_in_slot = function(_, slot) return slot == 7 and { section = function() return "outfit" end } or nil end
		vmm.slot_in_out({})
	end
	vmm.update_mcm_cache()
	return vmm.get_visible_value(npc, actor, 0.13, 0.01, 0.05, 1, o.speed or 0, o.range or 100, o.dist or 20, 1)
end

local plain, owner = object(5, "stalker"), object(6, "stalker", { nvg = true })

T.test("1: NVG strength 1 or the switch off: owners see like others", function()
	local base = step(plain, {})
	T.ok(base > 0, "no detection at all")
	T.near(step(owner, {}), base, 1e-9, "strength 1")
	T.near(step(owner, { cfg = { nvg_sight = 2, npc_nvg = false } }), base, 1e-9, "switch off")
end)

T.test("1: NVG strength above 1 still helps owners only", function()
	T.near(step(owner, { cfg = { nvg_sight = 2 } }), 2 * step(plain, {}), 1e-9)
	T.near(step(plain, { cfg = { nvg_sight = 2 } }), step(plain, {}), 1e-9)
end)

T.test("balance: each time-to-notice option slows only its own observers", function()
	local alerted, dog = object(7, "stalker", { alerted = true }), object(8, "monster")
	for npc, key in pairs({ [plain] = "notice_time_free", [alerted] = "notice_time_alert", [dog] = "notice_time_mutant" }) do
		local base = step(npc, {})
		T.ok(base > 0, key .. ": no detection at all")
		for _, k in ipairs({ "notice_time_free", "notice_time_alert", "notice_time_mutant" }) do
			T.near(step(npc, { cfg = { [k] = 2 } }), k == key and base / 2 or base, 1e-9, key .. " / " .. k)
		end
	end
end)

T.test("balance: movement counts only while the player moves", function()
	T.near(step(plain, { cfg = { movement = 3 } }), step(plain, {}), 1e-9, "standing")
	T.near(step(plain, { speed = 2, cfg = { movement = 0 } }), step(plain, {}), 1e-9, "off")
	T.near(step(plain, { speed = 2 }), 3 * step(plain, {}), 1e-9, "default")
end)

T.test("balance: night brightness changes nights only", function()
	T.near(step(plain, { cfg = { night_light = 2 } }), 2 ^ 1.6 * step(plain, { cfg = { night_light = 1 } }), 1e-9, "night")
	T.near(step(plain, { cfg = { night_light = 4 } }), step(plain, { hour = 12 }), 1e-9, "night, never above the day")
	T.near(step(plain, { cfg = { michiko_patch = true } }), step(plain, { hour = 12 }), 1e-9, "Michiko, never above the day")
	T.near(step(plain, { hour = 12, cfg = { night_light = 4 } }), step(plain, { hour = 12 }), 1e-9, "day")
end)

T.test("balance: armour multiplier of the worn kind", function()
	local near = { dist = 10, range = 100 }
	local function worn(kind, cfg) return step(plain, { dist = 10, range = 100, kind = kind, cfg = cfg }) end
	local bare = step(plain, near)
	-- 0.9 = the fade with distance at 10 m, no carried weight
	T.near(worn("o_light"), 1.35 * 0.9 * bare, 1e-9, "light")
	T.near(worn("o_medium"), 1.5 * 0.9 * bare, 1e-9, "medium")
	T.near(worn("o_sci"), 1.5 * 0.9 * bare, 1e-9, "science")
	T.near(worn("o_heavy"), 2.5 * 0.9 * bare, 1e-9, "heavy")
end)

T.test("8: blood scent depends on the distance to the player", function()
	local dog = object(7, "monster")
	for _, range in ipairs({ 30, 150 }) do   -- the mutant's own view range must not matter
		T.near(step(dog, { range = range, dist = 20, bleeding = 0.5 }), 2 * step(dog, { range = range, dist = 20 }), 1e-9, "near, range " .. range)
	end
	T.near(step(dog, { range = 150, dist = 45, bleeding = 0.5 }), step(dog, { range = 150, dist = 45 }), 1e-9, "45 m, limit 40 m")
end)

T.test("1: NPC night vision off at load keeps the saved NVG owners", function()
	local nvg = T.load_script("stealth_nvg", { GAME_VERSION = "1.5.3", CreateTimeEvent = noop, sr_light = false,
		empty_table = function(t) for k in pairs(t) do t[k] = nil end end, stealth_mcm = { get_config = function() return false end } })
	nvg.load_state({ stealth_nvg_ps = { [6] = true } })
	nvg.actor_on_first_update()
	T.eq(nvg.stealth_nvg_ps[6], true)
end)

T.test("2: a hidden body stays hidden after a load, also one saved by 5.40, and only while the option is on", function()
	local on = true
	local td = T.load_script("stealth_takedown", { stealth_util = { alive = function() return false end }, stealth_log = LOG,
		stealth_mcm = { get_config = function() return on end } })
	td.load_state({ stealth_corpses = { [9] = { hidden = true, t = 1 } } })
	T.ok(td.is_corpse_hidden(object(9, "stalker")), "lost")
	on = false
	T.ok(not td.is_corpse_hidden(object(9, "stalker")), "option off")
end)

T.test("9: the dead option is gone from the menu and the defaults", function()
	local mcm = T.load_script("stealth_mcm", { ui_mcm = false, DIK_keys = { DIK_F8 = 66 } })
	T.eq(mcm.get_all_config().noise_hostile_only, nil)
	local seen = {}
	for _, o in ipairs(mcm.on_mcm_load().gr) do seen[o.id] = true end
	T.ok(seen.noise_handoff and seen.scent, "neighbours missing")
	T.ok(not seen.noise_hostile_only, "option still in the menu")
end)

-- the MCM script with saved values
local function settings(saved)
	return T.load_script("stealth_mcm", { DIK_keys = {}, RegisterScriptCallback = noop, ui_mcm = {
		get = function(path) return saved[path:match("^stealth/(.+)")] end, set = function(path, v) saved[path:match("^stealth/(.+)")] = v end } })
end

T.test("MCM: values saved by 5.43_fix1 break nothing", function()
	local old = { nvg_sight = 0, view_range = 0, fog_vision = 0, squad_alert_range = 0, squad_alert_dur = 0, monster_alarm_radius = 0,
		monster_alarm_dur = 0, memory = 3 }
	local mcm = settings(old)
	for k, v in pairs(mcm.presets.normal) do T.eq(mcm.get_config(k), v, k) end
	T.ok(mcm.get_config("fog") and mcm.get_config("squad_alarm") and mcm.get_config("monster_alarm"), "a new switch starts off")
	old.custom_balance = true
	for _, k in ipairs({ "nvg_sight", "view_range", "squad_alert_dur", "monster_alarm_dur" }) do T.eq(mcm.get_config(k), mcm.presets.normal[k], "sliders on, " .. k) end
	T.eq(mcm.get_config("memory"), 3, "a valid slider counts")
	mcm.on_game_start()
	T.ok(old.view_range == 80 and old.nvg_sight == 1.3 and old.memory == 3, "saved values: only those out of range are replaced")
	old.custom_balance, old.balance = false, "nonsense"
	T.eq(mcm.get_config("memory"), 1, "unknown preset")
end)

T.test("B: NPC night vision off: headlamps follow the original rule", function()
	local on, original = true, 0
	local env = { sr_light = { check_light = function() original = original + 1 end }, time_global = function() return 1000 end,
		level = { get_time_hours = function() return 23 end, get_time_minutes = function() return 0 end }, db = { storage = { [6] = {} } },
		stealth_mcm = { get_config = function(k) if k == "npc_nvg" then return on end return 1.3 end } }
	local nvg = T.load_script("stealth_nvg", env)
	nvg.load_state({ stealth_nvg_ps = { [6] = true } })
	env.sr_light.check_light(object(6, "stalker"))
	T.eq(original, 0, "on")
	on = false
	env.sr_light.check_light(object(6, "stalker"))
	T.eq(original, 1, "off")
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

-- HUD model for one hostile; o: meter (threshold 100), enemy id, seen, cfg overrides
local function hud(o)
	local kind = o.monster and "monster" or "stalker"
	local cfg = { hud_notice_min = 30, hud_ignore_busy = true, monster_alarm = false, monster_alarm_dur = 4000 }
	for k, v in pairs(o.cfg or {}) do cfg[k] = v end
	local actor = object(0, "stalker")
	local npc = object(5, kind, { get_enemy = function() return o.hunts and object(o.hunts, "stalker") or nil end, see = function() return o.seen == true end, visibility_threshold = function() return 100 end,
		best_enemy = function() return o.enemy and object(o.enemy, "stalker") or nil end })
	local ui = T.load_script("stealth_ui", {
		time_global = function() return 100000 end, clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		IsStalker = function(x) return x._kind == "stalker" end, IsMonster = function(x) return x._kind == "monster" end, xr_combat_ignore = false, at_danger = false,
		db = { actor = actor, storage = { [5] = { danger_flag = o.alert } } }, level = { object_by_id = function() return npc end },
		stealth_util = { alive = function() return true end, is_hostile_to_actor = function() return true end },
		stealth_noise = { online_npcs = { [5] = true }, is_suspect = function() return false end, remove_from_registry = noop },
		visual_memory_manager = { vis_acc = { [5] = o.meter }, vis_last = {}, VIEW_LOST_MS = 500, alarm_boost = {} },
		stealth_mcm = { get_config = function(k) return cfg[k] end }, stealth_log = LOG, RegisterScriptCallback = noop,
	})
	ui.on_game_start()
	ui.stealth_ui_update()
	return ui.status, ui.threats[5] ~= nil
end

local function check(o, status, arc)
	local s, a = hud(o)
	T.eq(s, status, "status") T.eq(a, arc, "arc")
end

T.test("HUD: weak detection stays hidden up to the MCM threshold", function()
	check({ meter = 29 }, 0, false)
	check({ meter = 30 }, 1, true)
	check({ meter = 12, cfg = { hud_notice_min = 5 } }, 1, true)
	check({ meter = 0, cfg = { hud_notice_min = 5 } }, 0, false)
end)

T.test("HUD: a hostile fighting someone else shows only when he sees or searches", function()
	check({ meter = 80, enemy = 7 }, 0, false)
	check({ meter = 80, enemy = 7, cfg = { hud_ignore_busy = false } }, 1, true)
	check({ meter = 80, enemy = 7, alert = true }, 2, true)
	check({ meter = 80, enemy = 7, seen = true }, 3, true)
	check({ meter = 80, enemy = 0 }, 2, true)   -- after the player without seeing him: amber
	check({ meter = 0, enemy = 0, seen = true }, 3, true)
end)

T.test("HUD: a mutant counts only while it hunts the player, not when it remembers him", function()
	check({ monster = true, meter = 0, enemy = 0 }, 0, false)
	check({ monster = true, meter = 0, enemy = 0, hunts = 0 }, 2, true)
	check({ monster = true, meter = 0, seen = true }, 3, true)
end)

T.test("4: monster alarm: hostile mutants only, once per 10 s each", function()
	local now, sees, hostile, alarms = 100000, true, true, 0
	local actor = object(0, "stalker")
	local dog = object(7, "monster", { see = function() return sees end, get_enemy = noop, visibility_threshold = function() return 100 end })
	local ui = T.load_script("stealth_ui", {
		time_global = function() return now end, clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		IsStalker = function() return false end, IsMonster = function() return true end, xr_combat_ignore = false,
		db = { actor = actor, storage = {} }, level = { object_by_id = function() return dog end }, nearest_hostile = false,
		stealth_util = { alive = function() return true end, is_hostile_to_actor = function() return hostile end },
		stealth_noise = { online_npcs = { [7] = true }, is_suspect = function() return false end, alarm_nearby = function() alarms = alarms + 1 end },
		visual_memory_manager = { vis_acc = {}, vis_last = {}, alarm_boost = {} },
		stealth_mcm = { get_config = function(k) return k == "hud_ignore_busy" or 50 end }, stealth_log = LOG, RegisterScriptCallback = noop,
	})
	ui.on_game_start()
	local function look(t, s) now, sees = t, s; ui.stealth_ui_update() end
	hostile = false; look(100000, true) T.eq(alarms, 0, "neutral mutant")
	hostile = true; look(101000, true) T.eq(alarms, 1, "first sight")
	look(102000, false) look(103000, true) T.eq(alarms, 1, "cooldown")
	look(111000, false) look(112000, true) T.eq(alarms, 2, "after the cooldown")
end)

T.test("4: monster alarm reaches only stalkers near the mutant or seeing it", function()
	local function alarmed(dist, sees, radius)
		local boost = {}
		local npc = object(5, "stalker", { see = function() return sees end, character_name = function() return "x" end })
		local noise = T.load_script("stealth_noise", {
			AC_ID = 0, time_global = function() return 100000 end, IsStalker = function(x) return x._kind == "stalker" end,
			IsWounded = function() return true end, character_community = function() return "bandit" end,
			stealth_util = { alive = function() return true end, is_hostile_to_actor = function() return true end },
			level = { object_by_id = function() return npc end }, visual_memory_manager = { alarm_boost = boost },
			xr_combat_ignore = false, stealth_log = LOG, db = { storage = { [5] = {} } }, stealth_noise = { online_npcs = { [5] = true } },
		})
		noise.alarm_nearby(object(7, "monster", { pos = { distance_to_sqr = function() return dist * dist end } }), radius, 4000)
		return boost[5] ~= nil
	end
	T.eq(alarmed(29, false, 150), true, "close")
	T.eq(alarmed(31, false, 150), false, "far, unseen")
	T.eq(alarmed(100, true, 150), true, "far, seen")
	T.eq(alarmed(160, true, 150), false, "outside the radius")
	T.eq(alarmed(29, false, 20), false, "small radius is the limit")
end)

-- The real xr_danger with its callbacks; world.* is what the engine reports
local ENEMY_SOUND, ATTACKED, ATTACK_SOUND = 7, 5, 1
local function danger_world(o)
	local w = { now = 100000, dist = 20, heard = 100000, type = ENEMY_SOUND, kind = "monster", relation = 2 }
	for k, v in pairs(o or {}) do w[k] = v end
	local cb, st = {}, {}
	local cfg = { mutant_sound_dist = w.cfg_dist or 30, mutant_sound_time = w.cfg_time or 20 }
	local rows = w.rows or { entity_attacked = "50000", enemy_sound = "75000", attacked = "50000", attack_sound = "50000" }
	local radius = { bullet_ricochet = "10625", entity_attacked = "15625", enemy_sound = "15625", attacked = "15625", attack_sound = "8855" }
	local source = object(7, w.kind)
	local danger = { type = function() return w.type end, time = function() return w.heard end, object = function() return source end,
		dependent_object = function() return nil end, position = function() return { distance_to_sqr = function() return w.dist * w.dist end } end }
	local npc = object(5, "stalker", { best_danger = function() return danger end, see = function() return w.sees == true end,
		relation = function() return w.relation end })
	w.xr = T.load_script("xr_danger", {
		AC_ID = 0, time_global = function() return w.now end, vec_set = function(p) return p end,
		vector = function() return { set = function(_, p) return p end } end,
		danger_object = { bullet_ricochet = 0, attack_sound = 1, entity_attacked = 2, entity_death = 3, entity_corpse = 4, attacked = 5, grenade = 6, enemy_sound = 7 },
		ini_file = function() return {} end,
		utils_data = { collect_section = function(_, s) return s:find("inertion") and rows or radius end },
		class = function() return noop end,
		IsStalker = function(x) return x._kind == "stalker" end, IsMonster = function(x) return x._kind == "monster" end,
		IsWounded = function() return false end, character_community = function() return "stalker" end,
		db = { actor = object(0, "stalker"), storage = { [5] = st, [7] = { object = source } } }, stealth_log = false, xr_danger = false,
		xr_combat_ignore = { ignore_enemy_by_overrides = function() return false end, is_enemy = function() return true end,
			is_peaceful_npc = false, npc_in_safe_zone = false },
		-- no condition holds: the value after the last comma
		xr_logic = { parse_condlist = function(_, _, _, v) return { v } end, pick_section_from_condlist = function(_, _, l) return l[1]:match("([^,%s]+)%s*$") end },
		xr_wounded = { is_heavy_wounded_by_id = function() return false end }, xrs_kill_wounded = false,
		xr_corpse_detection = { is_under_corpse_detection = function() return false end },
		xr_help_wounded = { is_under_help_wounded = function() return false end },
		SendScriptCallback = function(n, ...) cb[n](...) end,
		stealth_mcm = { get_config = function(k) return cfg[k] end }, at_danger = w.at or false,
		RegisterScriptCallback = function(n, f)
			local before = cb[n]
			cb[n] = before and function(...) before(...) f(...) end or f
		end,
	})
	if w.idiots then w.xr.set_script_danger = noop end   -- its empty hit callback: no stamp
	w.xr.on_game_start()
	w.cb, w.npc, w.st = cb, npc, st
	-- One evaluation as AlifeTactics and this mod do it: verdict -> callback -> danger_flag
	function w.eval(verdict)
		local flags = { ret_value = true }
		cb.npc_on_eval_danger(npc, flags)
		local r = flags.ret_value and verdict ~= false
		st.danger_flag = r
		return r
	end
	return w
end

T.test("6: mutant sounds alert only from nearby and for a limited time", function()
	T.eq(danger_world({ dist = 29 }).eval(), true, "near")
	T.eq(danger_world({ dist = 31 }).eval(), false, "far")
	T.eq(danger_world({ now = 119000 }).eval(), true, "19 s")
	T.eq(danger_world({ now = 121000 }).eval(), false, "21 s")
	T.eq(danger_world({ dist = 1, cfg_dist = 0 }).eval(), false, "0 = off")
	T.eq(danger_world({ dist = 69, now = 174000, cfg_dist = 70, cfg_time = 75 }).eval(), true, "70 / 75 = unlimited")
	T.eq(danger_world({ dist = 69, now = 121000, cfg_dist = 70 }).eval(), false, "time alone")
	T.eq(danger_world({ dist = 60, sees = true }).eval(), true, "seen mutant")
	T.eq(danger_world({ dist = 60, kind = "stalker" }).eval(), true, "stalker or zombied")
	T.eq(danger_world({ heard = false }).eval(), true, "engine time missing")
end)

T.test("6: a far mutant sound ends no other alert", function()
	local w = danger_world({ type = ATTACKED })
	T.eq(w.eval(), true)
	w.type, w.dist, w.now, w.heard = ENEMY_SOUND, 60, 140000, 140000
	T.eq(w.eval(), true, "attacked 40 s ago")
	w.now, w.heard = 151000, 151000
	T.eq(w.eval(), false, "that alert is over")
	w = danger_world({ type = ATTACKED })
	w.eval(false)                                   -- the scheme did not take that danger seriously
	w.type, w.dist = ENEMY_SOUND, 60
	T.eq(w.eval(), false, "ignored danger holds nothing")
	w = danger_world({ dist = 20 })
	w.eval()
	w.dist, w.now, w.heard = 60, 110000, 110000
	T.eq(w.eval(), true, "closer sound 10 s ago")
	w.now = 121000
	T.eq(w.eval(), false, "closer sound 21 s ago")
	w = danger_world({ dist = 60 })
	w.cb.npc_on_hear_callback(w.npc, 7, "WPN_shoot", 50 * 50, 1, {})
	T.eq(w.eval(), true, "enemy shot heard")
	w = danger_world({ dist = 60, relation = 1 })
	w.cb.npc_on_hear_callback(w.npc, 7, "WPN_shoot", 50 * 50, 1, {})
	T.eq(w.eval(), false, "neutral shot")
end)

-- Useful Idiots (part of GAMMA) turns the rows into condlists
local COND = { entity_attacked = "{=npc_companion} 4000, 30000", enemy_sound = "{=npc_companion} 4000, 55000", attacked = "{=npc_companion} 4000, 120000",
	attack_sound = "{=npc_companion} 4000, 90000", bullet_ricochet = "{=npc_companion} 4000, 90000", entity_corpse = "{=npc_companion} 4000, 120000" }

T.test("6: with condlist rows a far mutant sound ends no other alert either", function()
	local w = danger_world({ type = ATTACKED, rows = COND })
	T.eq(w.eval(), true)
	w.type, w.dist, w.now, w.heard = ENEMY_SOUND, 60, 219000, 219000
	T.eq(w.eval(), true, "attacked 119 s ago")
	w.now, w.heard = 221000, 221000
	T.eq(w.eval(), false, "that alert is over")
	w = danger_world({ dist = 60, rows = COND })
	w.cb.npc_on_hear_callback(w.npc, 7, "WPN_shoot", 50 * 50, 1, {})
	w.now, w.heard = 189000, 189000
	T.eq(w.eval(), true, "enemy shot heard 89 s ago")
	w.now, w.heard = 191000, 191000
	T.eq(w.eval(), false, "too long ago")
end)

T.test("6: a hit or ricochet hidden behind a growling mutant still alerts", function()
	for _, idiots in ipairs({ false, true }) do
		local w = danger_world({ dist = 60, rows = COND, idiots = idiots })
		T.eq(w.eval(), false, "calm")
		w.cb.npc_on_hit_callback(w.npc, 1, nil, object(7, "stalker"), 3)
		w.now, w.heard = 108000, 108000
		T.eq(w.eval(), true, "hit 8 s ago")
		w.now, w.heard = 221000, 221000
		T.eq(w.eval(), false, "hit 121 s ago")
	end
	local w = danger_world({ dist = 60, rows = COND })
	w.cb.npc_on_hit_callback(w.npc, 1, nil, nil, 3)
	w.cb.npc_on_hit_callback(w.npc, 1, nil, object(7, "stalker"), "from_death_callback")
	w.now, w.heard = 108000, 108000
	T.eq(w.eval(), false, "anomaly, own death")
	w.cb.npc_on_hear_callback(w.npc, 7, "WPN_hit", 50 * 50, 1, {})
	T.eq(w.eval(), true, "enemy ricochet")
end)

T.test("6: a danger the evaluators ignore holds nothing", function()
	-- AlifeTactics keeps its verdict true while the first alert runs, whatever the engine reports meanwhile
	local function after(relation, danger_type)
		local w = danger_world({ type = ATTACKED, rows = { attacked = "50000", bullet_ricochet = "120000", entity_corpse = "120000", enemy_sound = "75000" } })
		w.eval()
		w.type, w.relation, w.now, w.heard = danger_type, relation, 110000, 110000
		w.eval()
		w.type, w.relation, w.dist, w.now, w.heard = ENEMY_SOUND, 2, 60, 160000, 160000
		return w.eval()
	end
	T.eq(after(1, 0), false, "neutral ricochet")
	T.eq(after(2, 0), true, "enemy ricochet")
	T.eq(after(2, 4), false, "mutant corpse")
end)

T.test("6: hurt mutants follow the same limits", function()
	T.eq(danger_world({ type = 2, dist = 29 }).eval(), true, "near")
	T.eq(danger_world({ type = 2, dist = 31 }).eval(), false, "far")
	T.eq(danger_world({ type = 2, dist = 1, cfg_dist = 0 }).eval(), false, "0 = never")
	T.eq(danger_world({ type = 2, now = 121000 }).eval(), false, "21 s")
	T.eq(danger_world({ type = 2, dist = 60, kind = "stalker" }).eval(), true, "hurt stalker")
	local function cry(cfg_dist, s_type)   -- heard 10 m away while a far sound is the top danger
		local w = danger_world({ dist = 60, cfg_dist = cfg_dist })
		w.cb.npc_on_hear_callback(w.npc, 7, s_type, 100, 1, {})
		return w.eval()
	end
	T.eq(cry(0, "MST_damage"), false, "0 = never, close cry")
	T.eq(cry(30, "MST_damage"), true, "close cry")
	T.eq(cry(0, "MST_attack"), true, "attacks still alert")
end)

T.test("6: script alarms are kept, with and without AlifeTactics", function()
	local w = danger_world({ dist = 60 })
	w.xr.set_script_danger(w.npc, 7000, nil, {})
	T.eq(w.eval(), true, "own stamp")
	w.now, w.heard = 108000, 108000
	T.eq(w.eval(), false, "own stamp over")
	T.eq(danger_world({ dist = 60, at = { get_script_danger = function() return "solid" end } }).eval(), true, "AT stamp")
	T.eq(danger_world({ dist = 60, at = { get_script_danger = function() return nil end } }).eval(), false, "no AT stamp")
end)

T.test("5 and 6: the mod's own evaluator (no AlifeTactics)", function()
	local function verdict(o)
		local w = danger_world(o)
		return w.xr.evaluator_danger.evaluate({ object = w.npc, a = {} })
	end
	T.eq(verdict({ type = 2, kind = "stalker", relation = 1 }), false, "neutral fight")
	T.eq(verdict({ type = 2, kind = "stalker", relation = 2 }), true, "enemy")
	T.eq(verdict({ dist = 20 }), true, "near mutant sound")
	T.eq(verdict({ dist = 40 }), false, "far mutant sound")
end)

return T.run()
