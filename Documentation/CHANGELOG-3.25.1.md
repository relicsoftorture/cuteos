# PUPPYOS 3.25.1

- PUPPYTOOL "Timer res" (GAME MODE, off by default). First click runs a 3-minute test - the
  micro-adjust method from valleyofdoom's TimerResolution, built in: every resolution from
  0.500 to 0.800 ms in 0.002 ms steps plus 1.000 ms, Sleep(1) precision measured 40 times each
  under the PUPPYOS plan. Best = lowest average delay + jitter, and only if it clearly beats the
  1 ms games already request (otherwise it stays off). When on, the resolution is requested only
  while a game runs and released when it closes. Results: C:\ProgramData\PUPPYOS\timer-benchmark.csv.
  Re-test: tray menu > Re-test timer resolution. New Check PUPPYOS row.
- HUD: GAME MODE is now 2 x 2 (Thread boost, Close apps, Match report, Timer res).
