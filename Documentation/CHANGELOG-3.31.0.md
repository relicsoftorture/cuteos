# PUPPYOS 3.31.0

- PUPPYTOOL 3.31.0
  - **Latency check** (Tools > Diagnostics). A built-in rebuild of a DPC/ISR latency checker on
    Windows' own kernel trace (ETW). No xperf or LatencyMon needed.
    - Highest DPC and interrupt time, which driver caused them, and DPC + ISR time per CPU
      (core 0 highlighted, so you can see if core 0 isolation works).
    - Optional "ready time": how long programs, and your running game, waited for a free CPU.
      This is the number Thread boost tries to lower.
    - Reports are saved in `C:\ProgramData\PUPPYOS\latency`. It never touches the game process.
  - **Thread boost v2**, rebuilt from the scheduling guide:
    - Background apps get the E-cores as a soft CPU-set preference, never a hard affinity.
    - Only apps that are actually using CPU are lowered (Below Normal, low I/O, and EcoQoS when
      they have no visible window). They get their priority back after about 16 s idle. Waiting
      threads don't compete with the game, and lowering them only risks priority inversion.
    - Discord, Spotify, Teams, Zoom and Voicemeeter are placed but never lowered (no voice crackle).
    - Starvation guard: if the E-cores stay above 90 % they may use the P-cores too (core 0
      stays reserved), still at lower priority. They go back when the E-cores drop below 65 %.
  - **Thread boost log** (Tools > Diagnostics) shows what was moved, lowered and restored, and why.
- Interrupt-Affinity guide: step 1 now points to the latency check.
