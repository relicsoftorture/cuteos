# Raw Accel curve (reference)

PUPPYOS installs Raw Accel and applies this curve automatically at every logon
(C:\Program Files\RawAccel\settings.json). RawAccel-curve.png is the curve as you set it in the app.

Your values: Synchronous, Gain ON, Sens Multiplier 0.77, Gamma 1.2, Smooth 0.5, Motivity 1.29,
SyncSpeed 2, Y/X 1, Rotation 0. Device: DPI 2400, polling rate 4000 Hz.

Because a DPI is set, Raw Accel shows the same curve in inches/s: Output DPI 1848 and SyncSpeed
0.833333 instead of 0.77 and 2. It behaves exactly like the screenshot:
~0.60x up to 1 count/ms, 0.72x at 3, 0.83x at 5, 0.91x at 10, 0.95x at 20, 0.98x at 60.

To type it in by hand instead: Devices -> DPI 0 and polling 0 gives you the screenshot's numbers.
