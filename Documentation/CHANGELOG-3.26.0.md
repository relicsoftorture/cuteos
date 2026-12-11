# PUPPYOS 3.26.0

## Aim Tuner (new) - PUPPYTOOL > Mouse tuner
Finds your best Raw Accel curve by testing curves on you, blind (you never see which one is on).
- Every test = 3 drills, ~45 s: Tracking (target speeds up, slows down, stops dead for ~1 s,
  reverses - sometimes after slowing down), Target switching (flick + settle), Dynamic clicking.
- Measures: time on target, speed matching, overshoot/error after stops and turns (weighted
  highest), acquire/settle time, flick overshoot, time to kill, misses.
- Order: warm-up -> your curve vs Raw Accel OFF (flat, same base sens) vs every saved curve ->
  fine-tuning one setting at a time (smooth, gamma, motivity, sync speed), best curve re-tested
  every 5 tests to cancel warm-up/fatigue -> final A-B-B-A test vs your original.
- A new curve is kept only if it is still 3%+ better in the final test. It's then the PUPPYOS
  curve (applied at every logon) and saved as curve-T-tuned-<date> in the Manual; the old one is
  backed up. Quit any time = original curve back.
- Raw Accel is switched by the tuner itself (writer.exe). Sensitivity: Valorant sens or cm/360.
- Results: C:\ProgramData\PUPPYOS\aimtuner-results.csv / aimtuner-summary.txt / aimtuner.log
- While it runs, PUPPYTOOL treats it like a game (PUPPYOS plan, Thread boost, timer) but closes
  nothing and records no match report.

## Thread boost: core 0 kept free
- Core 0 is reserved (Windows ReservedCpuSets) while Thread boost is on: nothing is scheduled there
  by default - games included - and only interrupts pinned to it (your GPU, via the old taskbar tool)
  run there. Reboot once to activate. The game process itself is still never touched.
- When a game ends, the log shows core 0's average/peak load during it, to prove it stayed free.
- Thread boost off = the core-0 reservation is removed (only if PUPPYTOOL set it).
- Check PUPPYOS: "Core 0 kept free" row (also shows which CPU the GPU interrupts are pinned to).
