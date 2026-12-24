# Stealth Overhaul Reworked 5.43, fixed (folder: stealth-overhaul-reworked-fixes)

Goal: the complete third-party mod Stealth Overhaul Reworked 5.43 (MIT licence) with our fixes, shipped standalone.
Findings and their state: workspace root `docs\reviews\2026-12-22-stealth-overhaul-open-findings.md`.

## Decisions

- Public name: "Stealth Overhaul Reworked by Expand", never "fix": it is a standalone mod (Expand, 2026-12-24). The folder, the repository
  and the MO2 live link `Stealth Overhaul Reworked fix (Claude live)` keep their old names.
- 5.44 (Expand, 2026-12-24) is 5.43_fix2 renumbered, still based on the original 5.43; next number: ask Expand. Before it:
  versions were `<original version>_fix<n>`, zip `Stealth_Overhaul_Reworked_5.43_fix<n>_by_Expand` (Expand, 2026-12-22). `bump.ps1`
  takes only numeric versions: change `mod.json` and its `versionFiles` by hand, then run `release.ps1`.
- Ships every game file of 5.43 (`F:\GAMMA\mods\Stealth_Overhaul_Reworked_v5.43`), text files as CRLF; the original
  readme as `src\README_original_5.43.md`. Left out: the promo PNG under `textures\`.
- Our edits: `visual_memory_manager`, `stealth_mcm`, `stealth_nvg`, `stealth_ui`, `stealth_log`, `stealth_compat`, the two vision
  ltx files and the three `ui_st_stealth.xml`. See them by comparing `src\gamedata` with the original folder (ignore line endings).
- For a new original version: three-way merge (old original, new original, `src`), not a copy over it.
- 5.41-5.42 took over our 0.1.0-0.2.1 fixes; those files are the original's. 5.43 took over 0.3.0-fix2 except `hud_ignore_busy` and `hud_notice_min` 30 (its own: 15).
- Detection balance (5.43_fix1, Expand 2026-12-22). **Fixed** (ltx): thresholds unaware/alerted 95/30, zombied 115/40, alerted
  `still_visible_time` 500 (the engine has no setter). **MCM**: `notice_time_free` / `_alert` / `_mutant` (1; divide the
  step, player only, not memory or the unseen-hit mark), `movement` (1, player only), `night_light` (2.25; no effect with
  `michiko_patch`), `nvg_sight` (1.3, was `nvg_val`).
  Crouch 0.4 / 0.25 kept on Expand's word, so day walking at 30 m stays at 0.3 s instead of his 0.5 s target.
- Balance preset (5.43_fix2, Expand 2026-12-24; numbers in `docs\notes.md`): `balance` + `custom_balance`, 17 hidden sliders, 6 of
  them equal in every preset. One table, `presets` in `stealth_mcm.script`; `get_config` returns its value while `custom_balance` is off.
  Old saved values below a slider's minimum (0 = off before) count as Normal (`slider_min`).
- **Fixed** in script since fix2: armour 1.35 / 1.5 / 2.5, squad alarm 200 m, mutant alarm 150 m. **MCM** switches `fog`, `squad_alarm`,
  `monster_alarm` (new ids, old values not copied); `npc_nvg` also stops the eye dots and the headlamp rule.
- Night (fix2): the curve is capped at the same light by day, before the NVG factor; `michiko_patch` is capped too and keeps ignoring NVG strength.
- HUD meter (fix2) adds up like the engine's and is 0 after 500 ms without an evaluation (`VIEW_LOST_MS`), no fading.
- Camouflage (fix2): lower = better hidden; night / 1.3, rain removes up to half. Ghillie: slot 7, the suit's own `npc_blindness_koeff`, natural ground only.
- HUD "noticing" display (0.3.0, both **MCM**, display only): `hud_notice_min` (5-90 %, default 30) for white arc and
  status; `hud_ignore_busy` (default on) hides hostiles whose best enemy is someone else, unless they see or search.
- HUD red = seen only; after the player without sight = amber; mutants use `get_enemy()` (0.3.0, **fixed**).
- Mutant sounds (0.3.0, both **MCM**): `mutant_sound_dist` (0-70 m, default 30; 0 = never, 70 = old behaviour),
  `mutant_sound_time` (5-75 s, default 20; 75 = old). A veto in `xr_danger.script` `on_eval_danger` on
  `npc_on_eval_danger`, which AlifeTactics sends too. The engine ranks enemy sounds above all other dangers, so the veto
  waits while an earlier alert (hit, corpse, gunshot, closer mutant, script stamp) still runs. Hurt mutants
  (`entity_attacked`) follow the same limits (fix2). Hits and enemy gunfire hidden behind a mutant sound are remembered
  in handlers of our own (`remember_hit`, `remember_gunfire`); a corpse is not (known limit).
- Danger config rows can be condlists: read them with `row_number` in `xr_danger.script`, never with `tonumber` (fix2).
- Monster alarm (0.3.0): hostile mutants only, stalkers within 30 m or seeing it (**fixed**);
  150 m is the outer limit. The 10 s cooldown per mutant is the original's.

## Dependencies and conflicts

- Replaces Stealth Overhaul Reworked (any version) and "5.40 Fixed": disable those. Otherwise the original's requirements and load order.
- MCM `logging` and `log_stats` default off (release rule); in the original they were on.

## Related installed mods

- AlifeTactics-1.2.1: `at_danger.script` replaces `xr_danger.set_script_danger` and reads the stamps.
- Useful Idiots 1.4.10 (base GAMMA, on in both profiles): its unlocalizer and `illish\patches\` replace `xr_danger`'s
  `is_danger`, `npc_on_hit_callback` (empty), `npc_on_hear_callback` (skipped during a danger) and
  `xr_combat_ignore.is_enemy`; `mod_xr_danger_z_idiots.ltx` makes the `danger_inertion` rows condlists.
- Arena Reforged 1.3.8: wraps `set_script_danger`, passes all arguments on.
- Atmospherics 2.69 RC8.2: ships `visual_memory_manager.script`, must lose to this mod.

## Tests

- `tests.md`: offline tests and the in-game suite `stl`.

## Open items

- Detection of 5.43_fix1 measured in game 2026-12-24 (`docs\history.md`); the rest of the mod and all of 5.43_fix2 / 5.44 are not tested in game (presets and the night cap are calculated).
- Report (Rostok, new game): white HUD from zombied stalkers fighting guards, several buildings away. Cause unknown: the
  meter fills only after the engine's sight ray passes. Get the "HUD status" log line with `hud_ignore_busy` off, threshold 5.
- Open findings: workspace root `docs\reviews\2026-12-22-stealth-overhaul-open-findings.md` (5.42 numbering). Package review of 0.2.0 with
  findings A-D: `docs\reviews\2026-12-17-package-0.2.0.md`; of 5.42_fix1: `docs\reviews\2026-12-22-package-5.42_fix1.md`
  (its findings 1-6 are fixed in fix2).
- Public repository `expand0501/stealth-overhaul-reworked-fixes` since 5.43_fix2 (Expand's go, 2026-12-24). The 5.42 and 5.43 packages hold
  no licence file; ours is the one of 5.40 (MIT). `src\` files stay MIT (their licence file ships with them); `LICENSE` covers only Expand's own work.
