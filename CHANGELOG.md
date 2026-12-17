# Changelog

## 0.2.1

- The stealth HUD no longer disappears for good when another mod cancels the player's death (Revival System, the
  Seraphim artefact of Artefacts Reinvention): it removed itself on `actor_on_before_death` and came back only after a
  reload or an MCM save.

## 0.2.0

- Now a standalone mod: the complete Stealth Overhaul Reworked 5.40 with the fixes of 0.1.0, installed in place of
  the original (renamed "Stealth Overhaul Reworked 5.40 Fixed"). The original readme ships as `README_original_5.40.md`;
  its promo picture (`textures\Stealth Overhaul — Reworked.png`, unused by the game) and ModDB text are left out.
- MCM "Logging" and "Log telemetry (STATS)" are off by default (saved values are kept).
## 0.1.0

- First version. Edited files of Stealth Overhaul Reworked 5.40.
- NVG strength below 1 no longer makes NPCs with NVGs see worse than NPCs without; 0 switches the NVG system off
  without changing their sight, and the NVG owners of the save are kept.
- Corpse hiding: the option and the message now say what happens (stalkers ignore the body, it stays visible and
  lootable). Calls to engine functions that don't exist are gone.
- Blood scent: mutants smell a bleeding player by the real distance (20-60 m).
- Removed the MCM option "Hostile-only footsteps", which did nothing.
- Alerted NPCs look at the place a noise came from, not at the player.
