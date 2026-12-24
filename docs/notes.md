# Notes

## Balance (approved by Expand 2026-12-24, built in 5.43_fix2)

**MCM (preset)**, Easy / Normal / Hard; Normal = the defaults of 5.43_fix1:

| MCM id | Easy | Normal | Hard |
|---|---|---|---|
| `notice_time_free`, `_alert`, `_mutant` | 1.5 | 1 | 0.7 |
| `nvg_sight` | 1.1 | 1.3 | 1.6 |
| `memory` | 0.5 | 1 | 2 |
| `weight` (scales armour too) | 0.8 | 1 | 1.25 |
| `view_range`, m | 60 | 80 | 110 |
| `noise_scale` | 0.75 | 1 | 1.3 |
| `scent_trail_time`, s | 60 | 90 | 150 |
| `squad_alert_dur`, s (stored in ms) | 2 | 3 | 6 |
| `monster_alarm_dur`, s (stored in ms) | 2 | 4 | 8 |

- The same in every preset, slider kept: `night_light` 2.25, `crouch` 0.4, `low_crouch` 0.25, `movement` 1, `mutant_sound_dist` 30, `mutant_sound_time` 20.
- **Fixed**: armour 1.35 / 1.5 / 2.5, squad alarm range 200 m, mutant alarm radius 150 m.
- Become switches (**MCM**): fog, squad alarm, mutant alarm. "0 = off" goes from `nvg_sight` and `view_range` (minimum 40 m); the
  `npc_nvg` switch must also stop the dots and the headlamp rule (open finding B).
- `noise_scale` hint: no effect on hostile stalkers while the AlifeTactics handoff is on.
- Fixes: (1) night light never above the same light by day; (2) the HUD meter does not fade while the NPC is still building up detection and
  drops to 0 when line of sight breaks; (3) camouflage weaker in rain and stronger at night, not the reverse; (4) ghillie terrain rule reads
  the outfit slot (7) and uses the suit's own `npc_blindness_koeff` 20, **not** the script's 100 (higher is worse in this formula).
- Rejected: `night_light` 1.5. With the cap it halves nights that are already dark, which is most base GAMMA nights.

### What the game test changed (numbers: `history.md`)

- The direction holds: the preset values and the fixes stay as proposed.
- The night cap changes cloudy nights too: midnight cloudy light is 0.20, not 0.15, so the night curve lifts it to 0.29.
- At 30 m the presets differ clearly in low crouch, but hardly for an upright player: he is noticed within 2-3 looks in any preset.
- With a light load (12 kg) armour and `weight` change nothing at 30 m: the factor never goes below 1.

Calculated with the real script from the measured light, speeds and interval (30 m, 12.3 kg, medium armour; Easy / Normal / Hard, s).
The real script gives 15-30% longer times than measured in game (after counting the first interval).

| Case | Now | With the night cap |
|---|---|---|
| noon clear, upright | 0.4 / 0.4 / 0.2 | same |
| noon clear, low crouch | 2.8 / 1.9 / 1.3 | same |
| 20:48 clear, low crouch | 11.5 / 7.6 / 5.2 | same |
| 21:03 clear, low crouch | 7.1 / 4.8 / 3.2 | 10.0 / 6.7 / 4.5 |
| midnight clear, low crouch | 3.2 / 2.0 / 1.5 | 6.0 / 4.1 / 2.6 |
| midnight cloudy, low crouch | 7.3 / 4.8 / 3.3 | 10.2 / 6.9 / 4.6 |
| midnight clear, upright | 0.6 / 0.4 / 0.2 | 0.9 / 0.6 / 0.4 |
