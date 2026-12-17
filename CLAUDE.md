# Stealth Overhaul Reworked 5.40 Fixed (folder: stealth-overhaul-reworked-fixes)

Goal: the complete third-party mod Stealth Overhaul Reworked 5.40 (MIT licence) with fixes, shipped standalone (since 0.2.0; 0.1.0 was a patch, never shipped). Review with the evidence and the
state of every finding: workspace root `docs\reviews\2026-12-17-stealth-overhaul-reworked.md`.

## Decisions

- Ships every game file of 5.40 (from the installed `Stealth_Overhaul_Reworked-0.5.40`, same as the archive), converted to CRLF; the original readme as `src\README_original_5.40.md`. Left out: the promo PNG under `textures\` and `MODDB_DESCRIPTION.md`.
- Six scripts and the three `ui_st_stealth.xml` files carry the review fixes: the main changes sit inside local
  functions (`evaluate_visible`, `investigate`), so a runtime patch can't reach them. The first commit holds the
  unmodified 5.40 files: `git diff fb60623 -- src/gamedata` shows every change.
- **Only for 5.40.** When the original mod is updated, compare its new files with the first commit and redo the edits.
- NVG strength (**MCM** of the original, 0-3, default 1): 0 = off, below 1 counts as 1 (**fixed**), above 1 = owners
  see better at night. At 1 owners see no better than others.
- Corpse concealing (**MCM** of the original, default on): only stops NPC reactions; the texts now say so. No real
  hiding: it would need a new mechanism and a key press.
- Noise and monster-alarm stamps pass no object id, so NPCs look at the place of the noise (AlifeTactics and the
  mod's own danger scheme alike).
- "Hostile-only footsteps" removed from MCM: it did nothing; only hostile NPCs react, as before.

## Dependencies and conflicts

- Replaces Stealth Overhaul Reworked 5.40 (and the old live-link patch): disable those. Otherwise the original's requirements and load order.
- MCM `logging` and `log_stats` default off (release rule); in the original they were on.

## Related installed mods

- Stealth_Overhaul_Reworked-0.5.40: the patched mod.
- AlifeTactics-1.2.1: `at_danger.script` replaces `xr_danger.set_script_danger` and reads the stamps.
- Arena Reforged 1.3.8: wraps `set_script_danger`, passes all arguments on.
- Atmospherics 2.69 RC8.2: ships `visual_memory_manager.script`, must lose to this mod.

## Tests

- `tests\unit\fixes_test.lua` (`tools\lua-test.ps1`).

## Open items

- Not tested in game.
- Review findings 3, 4, 6, 7, 11-13 and the low ones are not fixed (5 fixed in 0.2.1). Package review of 0.2.0 with
  findings A-D: `docs\reviews\2026-12-17-package-0.2.0.md`.
- Publishing: full copy of another author's mod (MIT), no GitHub repository yet (ask Expand). `src\` files are MIT (their
  licence file ships with them); `LICENSE` covers only Expand's own work.
