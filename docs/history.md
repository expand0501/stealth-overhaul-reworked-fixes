# History

## 2026-12-24: 5.44

5.43_fix2 published again as 5.44 on Expand's word; only the version strings differ.

## 2026-12-24: 5.43_fix2 built

Offline tests 35 of 35, MCM page test 180 of 180, one diff review (one finding, fixed: MCM showed a slider's minimum for an
old saved 0 while the game used Normal). Not run in game.

## 2026-12-24: detection measured in game (5.43_fix1, suite `stl`)

Profile `Claude Test`, live link of 5.43_fix1, save `claude_test`, `AnomalyDX11AVX.exe` (Quark), Cordon, live link session (runs live8,
live10, live12 in `claude_autotest_stl.log`). One hostile, unaware stalker (threshold 95) at 30 m, medium armour, 12.3 kg, no lamp.
In memory off: NVG, rank, faction, scope, fog, glare, eye adaptation, player noise. Not run in base GAMMA.

**Light** (raw = what NPCs use by day; after 21:00 they use the night curve instead)

| Case | Player | Sun | Hemi | Raw | Night curve |
|---|---|---|---|---|---|
| noon clear / cloudy | 0.547 / 0.294 | 0.458 / 0.241 | 0.346 / 0.258 | 0.743 / 0.466 | - |
| 20:45 clear | 0.024 | 0 | 0.239 | 0.179 | - |
| 21:02 clear / 21:06 cloudy | 0.024 / 0.014 | 0.023 / 0.020 | 0.296 / 0.027 | 0.201 / 0.067 | 0.282 / 0.049 |
| 00:06 clear / 00:08 cloudy | 0.145 / 0.094 | 0.112 / 0.076 | 0.296 / 0.027 | 0.350 / 0.203 | 0.682 / 0.285 |

**Speeds:** upright 2.6-2.8, crouch 1.2-1.3, low crouch 0.5 m/s. Vision update interval: 0.17-0.23 s (average 0.186).

**Times** from the first look to `see()` (up to one interval of about 0.19 s comes on top), low crouch unless said:

| Case | Measured, s | Real script with the measured inputs, s |
|---|---|---|
| noon clear, upright | 0.03 / 0.03 / 0.25 (2-3 looks) | 0.4 |
| noon clear | 1.31 / 1.34 / 1.53 | 1.9 |
| 20:46-20:51 clear | 5.76 / 5.65 / 6.18 | 7.6 |
| 21:02-21:05 clear | 3.54 / 3.57 / 3.36 | 4.8 |
| midnight clear | 1.34 / 1.72 | 2.0 |
| midnight cloudy | 3.74 / 4.15 / 3.57 | 4.8 |

The script column counts every interval, so about 0.2 s of the difference is the counting; the rest (script 15-30% longer) is unexplained.

- HUD meter in the last sample before `see()`: 45-47% after 6 s, 56-62% after 3.5-4 s, 70-77% after 1.3-1.7 s.
- View broken for 1 s: 33-46 points gathered before it, 84-85 needed after it, four of four. The build-up starts again from zero.
- Left out: runs with a gap in the view (their totals above 95 show the same reset), one clear midnight run at 1.9 m/s (stance not
  finished), three standing-still midnight runs (2.4 s) shortly before the player died in live8 (cause not checked).
- Not measured: ghillie, presets (calculated), base GAMMA weathers.
