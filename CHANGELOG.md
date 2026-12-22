# Changelog

## 5.42_fix2

- Fixed (5.42_fix1): with Useful Idiots (part of GAMMA) a mutant heard from 30 m or more ended an NPC's alert about a
  gunshot, a corpse or an attack at once. Its config writes the alert times as conditions, which were read as 0.
- Hits, enemy gunfire and ricochets now alert NPCs also when they come while a mutant keeps growling in the distance.
  Known limit: a corpse found at such a moment can still be missed.
- Cries of pain of hurt mutants follow both "mutant sound" MCM options. Before: up to 70-84 m, also with distance 0.
- Shots of neutrals and corpses that don't concern an NPC no longer keep him open to far mutant sounds.
- The start-up check notices when an older text file of Stealth Overhaul Reworked replaces ours.
- Readme: distances and times corrected for GAMMA.

## 5.42_fix1

- Now based on the original 5.42 (was 5.40) and named after it: <original version>_fix<number>. 5.42 brings among other
  things the blood trail that mutants follow, visible blood, and hiding bodies by holding a key (default K).
- The 0.1.0-0.2.1 fixes for NVG strength, blood scent, noise alerts and the HUD after a cancelled death are part of the
  original since 5.41-5.42; its versions are used. Corpse concealing: the original's new mechanic replaces ours.
- Kept from the fork: log options off by default, and everything under 0.3.0 below.
- SEARCHING (amber) follows 5.42: a danger counts only when it comes from the player; plus enemies after him unseen.

## 0.3.0 (never delivered, first shipped in 5.42_fix1)

- New MCM option "Detection shown from (%)" (default 30): the white arc and SUSPICIOUS appear only from this detection
  level. Before: arc from 3 %, status from 12 %, both fixed.
- New MCM option "Ignore enemies busy fighting" (default on): a hostile fighting someone else is not shown as noticing
  the player until he really sees them. Both options change only the HUD, not detection.
- HUD: red and COMPROMISED only while an enemy sees the player (plus the 2.5 s hold). An enemy after the player without
  seeing him is amber (SEARCHING); a mutant counts only while it hunts him, not when it merely remembers him.
- Mutant sounds: NPCs are alerted only by a hostile mutant heard within "Mutant sounds alert NPCs within (m)" (new MCM
  option, 0-70, default 30) and for "Alert after a mutant sound (s)" (new, 5-75, default 20). Before: 70 m, up to 75 s.
  Works with and without AlifeTactics. Seen mutants, hits, gunshots, corpses and script alarms are not affected.
- Monster alarm: raised only by mutants hostile to the player, at most once per 10 s each; only stalkers who see the
  mutant or are within 30 m of it react.
- Without AlifeTactics: NPCs are no longer put in danger by fights of NPCs or mutants that are not their enemies.
- The log line "HUD status" names the ID and distance of the NPC with the strongest shown meter.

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
