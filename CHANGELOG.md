# Changelog

## 5.44

- Same mod as 5.43_fix2 under a new version number; still based on the original 5.43.

## 5.43_fix2

- New in MCM: one balance preset (Easy, Normal, Hard) and the checkbox "Custom balance", which shows the sliders. Normal keeps
  the values of 5.43_fix1. Sliders you changed earlier stop counting until "Custom balance" is on.
- Nights: the same light is never brighter for NPCs and mutants after 21:00 than by day. Until now they noticed you faster on
  a bright night than by day in the same light. Applies to the Michiko weather patch too.
- HUD: the detection meter no longer fades while an NPC is still about to notice you, and empties when the line of sight breaks,
  as the detection itself does.
- Camouflage suits: stronger at night, weaker in rain (it was reversed). The ghillie suit is recognised (the mod looked in the
  wrong slot), uses its own camouflage value and works on natural ground only.
- "NPC night vision" off now also removes the dots at the eyes and lets the owners use their headlamps.
- Fog, squad alarm and mutant alarm are switches now, on by default. If you had one of them at 0, switch it off again. Fixed
  values: armour visibility 1.35 / 1.5 / 2.5, squad alarm within 200 m, mutant alarm within 150 m.
- "Weight" is now called "Armour and weight", which it always scaled. Clearer hints for several options.
- Measured in game with 5.43_fix1 (unaware stalker, 30 m, medium armour, 12 kg, low crouch): noon 1.3-1.5 s, dusk 3.4-6.2 s,
  clear midnight 1.3-1.7 s, cloudy midnight 3.6-4.2 s; upright at noon at most 0.25 s. The presets and the darker nights
  (clear midnight about 2 times, cloudy about 1.4 times as long) are calculated; this version has not been run in game.

## 5.43_fix1

- Now based on the original 5.43, which contains most fixes of 5.42_fix1 and fix2. Kept from ours: "Detection shown from
  (%)" at 30, "Ignore enemies busy fighting".
- Detection thresholds of stalkers: unaware 25 -> 95, alerted 20 -> 30; zombied 30/25 -> 115/40. Alerted stalkers count
  you as visible for 0.5 s after losing sight (was 1.5 s).
- Calculated for an unaware stalker at 30 m, medium armour, 55 kg (not measured in game): day walking 0.3 s, day low
  crouch 1.5 s, clear night low crouch 3 s, dark night low crouch 10 s. Before: 0.1, 0.3, 0.3 and 1 s.
- New MCM options "Time to notice" for unaware stalkers, alerted stalkers and mutants (0.25-4, default 1) replace
  Luminosity, Distance and Velocity, which all scaled the same number. They affect only how the player is noticed.
- New MCM option "Movement" (0-3, default 1): scales only the effect of speed. The old Velocity also worked standing still.
- New MCM option "Night brightness for NPCs" (1-4, default 2.25; was fixed at 3.5).
- New MCM options for armour visibility: light 1.35, medium and science 1.5 (was 2), heavy 2.5 (was 4.5).
- "Night visibility" of NPCs with night vision: default 1.3 (was 1). Saved under a new name, so old values don't apply.
- The hint of "Memory" gives the real duration (15-20 s instead of 100 s).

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
