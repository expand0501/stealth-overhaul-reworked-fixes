# Tests

## Offline (`tools\lua-test.ps1 -Mod stealth-overhaul-reworked-fixes`)

- `tests\unit\fixes_test.lua`: the shipped fixes, must be green.
- `tests\unit\balance_direction_test.lua`: behaviour behind the balance fixes of 5.43_fix2. The six tests named
  "wanted" fail on 5.43_fix1.
- MCM page (preset, hidden sliders): `tools\lua-test\mcm_balance_test.lua` in the workspace.

## In game: detection measurements (`tools\autotest\run.ps1 -Suite stl`, about 6 min; run in parts on 2026-12-24, results in `docs\history.md`)

Scenarios, order and method: `tools\autotest\suites\stl.md`. The live link must be on in `Claude Test` and the original
5.43 off. It measures light, player speeds, update interval, detection times, the HUD meter just before `see()`, the jump
at 21:00 and the reset when the view breaks. Results are fed back into the offline script before the proposal is judged.

Not measured: shade, ghillie in game, and the Easy and Hard presets (calculated from the measured inputs).
