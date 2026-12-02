# PUPPYOS 3.10.1

- Media bar shows / hides instantly on alt-tab: a focus-change hook triggers it (was up to 500 ms polling plus the shell's fullscreen-state delay). Fullscreen is detected directly (foreground window covers its monitor). It also re-asserts itself above the taskbar on every focus change.
