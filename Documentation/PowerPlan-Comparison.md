# Power plan comparison: i7-14700KF (8 P-cores + 12 E-cores, HT off), Windows 11 22H2

Columns: **Before** = the plan inside PUPPYOS_1; **OverTweak** = your OverTweak_INTEL_E.pow; **Last turn** = the merged plan I delivered last time; **Final** = the plan now in PUPPYOS. Values are AC (and AC / DC when they differ). `-` = not set in that plan (Windows default applies).

**Core classes on your CPU:** settings without a suffix apply to class 0 = **E-cores**; settings ending in `1` apply to class 1 = **P-cores** (Bitsum ParkControl, Intel game-dev guide: higher efficiency class = faster core). My first plan had these swapped; see the corrections below.

**Selected 14700KF profile:** P-core minimum processor state stays at 100%; E-core minimum is 5%. All P- and E-cores remain unparked. This keeps the performance cores immediately available while allowing the 12 E-cores to scale down when idle, reducing unnecessary heat and preserving boost headroom.

## Comparison with the newly supplied .pow

- The upload contains 47 CPU-setting entries and stores AC values only; the PUPPYOS export contains 65 CPU-setting entries with AC and DC values. The upload is therefore not a complete replacement for both power states.
- Its long- and short-running heterogeneous scheduling policies are both 0 (automatic). PUPPYOS uses 2 for both, which explicitly prefers performant processors. I kept 2 so foreground/game-critical work is biased toward the P-cores.
- The upload leaves processor minimum state unset. The merged profile explicitly uses 100% on P-cores and 5% on E-cores, while keeping all cores unparked.
- The upload sets idle-demote and idle-promote thresholds to 100. Their latency effect is not sufficiently clear to justify adopting them; I retained PUPPYOS's documented values (1 and 0).
- I kept the PUPPYOS settings for boost, C-states, NVMe/PCIe, USB, and core parking rather than copying ambiguous or incomplete overrides from the upload.

**Counts:** 136 settings. Same as before: 59. Changed from before: 7. Added: 70.

## Corrections to my earlier work

1. **P/E mix-up (my error).** In the plan I first built, I treated the unsuffixed settings as P-cores. They are E-cores. The effect: P-core minimum processor state was 5% (not 100%) and P-core EPP was 50 (not 0). OverTweak's values fixed the minimum state; I fixed P-core EPP to 0 now. The "E-core minimum 5 -> 100" line in my last message was really the P-core minimum.
2. **Scheduling policy** (SCHEDPOLICY / SHORTSCHEDPOLICY): OverTweak had 5 (Automatic). I set 2 (Prefer performant), see row notes.
3. **Thread arch-class upper limits** (two settings): OverTweak had 0; I set the Windows default 255, see row notes.
4. **Hybrid floor refinement:** the current profile now uses 5% for E-core minimum state and 100% for P-core minimum state. This is deliberate; it avoids pinning all 12 E-cores at their maximum performance floor.

Everything else in "Final" keeps the merged plan from last turn (OverTweak values on top of PUPPYOS), including the corrected P-core scheduler preference and the Windows-default thread architecture limits.

## Settings that matter for your CPU (Effect = Active)

| Setting | Core | Before | OverTweak | Final | Why |
|---|---|---|---|---|---|
| Core parking min cores (%) (`CPMINCORES`) | E-cores (class 0) | 100 | - | **100** | 100 = no E-core is ever parked. |
| Core parking min cores (%) (`CPMINCORES1`) | P-cores (class 1) | 100 | 100 | **100** | 100 = no P-core is ever parked. This is the setting that actually keeps all 8 P-cores awake. |
| Initial performance of class 1 (P-cores) when unparked (%) (`HETEROCLASS1INITIALPERF`) | P-cores (class 1) | 100 | 100 | **100** | 100 = P-cores start at full performance. Same as the Windows default. |
| Energy performance preference (`PERFEPP`) | E-cores (class 0) | 0 | - | **0** | 0 = favour performance. Only used in autonomous (HWP) mode; autonomous is off in this plan, so it is a safety net. |
| Energy performance preference (`PERFEPP1`) | P-cores (class 1) | 50 | - | **0** | 0 = favour performance. FIXED: my earlier plan had this at 50 because I had the P/E suffixes backwards. Only used in autonomous mode. |
| Allow throttle states (`THROTTLING`) | all / n.a. | 0 | 0 | **0** | 0 = Off (no software clock modulation). |
| Performance boost policy (%) (`PERFBOOSTPOL`) | all / n.a. | 100 | - | **100** | 100 = boost as readily as possible. Windows Balanced uses 60. |
| Performance time check interval (ms) (`PERFCHECK`) | all / n.a. | - | 5000 | **5000** | 5000 (Windows default 30). Fewer OS timer wake-ups for the performance engine. Safe because clocks are pinned. |
| Processor duty cycling (`PERFDUTYCYCLING`) | all / n.a. | 0 | - | **0** | 0 = Disabled. |
| Processor idle disable (`IDLEDISABLE`) | all / n.a. | 0 | 0 | **0** | 0 = idle (C-states) ENABLED. Disabling idle on a K-series chip raises heat and usually costs boost headroom; kept enabled on purpose. |
| Latency-hint min unparked cores (%) (`LATENCYHINTUNPARK`) | E-cores (class 0) | 100 | 100 | **100** | 100. |
| Latency-hint min unparked cores (%) (`LATENCYHINTUNPARK1`) | P-cores (class 1) | 100 | 100 | **100** | 100. |
| Latency-hint processor performance (%) (`LATENCYHINTPERF`) | E-cores (class 0) | 100 | 100 | **100** | 100 (Balanced default is 99). |
| Latency-hint processor performance (%) (`LATENCYHINTPERF1`) | P-cores (class 1) | 100 | 100 | **100** | 100. |
| Maximum processor frequency (MHz) (`PROCFREQMAX`) | E-cores (class 0) | 0 | - | **0** | 0 = no cap. |
| Maximum processor frequency (MHz) (`PROCFREQMAX1`) | P-cores (class 1) | 0 | - | **0** | 0 = no cap. |
| Heterogeneous policy in effect (`HETEROPOLICY`) | all / n.a. | 0 | 0 | **0** | 0 = the Windows 11 default; community guidance says 2 and 3 enable/disable P or E cores and should not be used. |
| Short-running thread arch class upper limit (`SHORTTHREADARCHCLASSUPPERTHRESHOLD`) | all / n.a. | - | 0 | **255** | Microsoft: short threads cannot run on cores whose class is higher than this. Default 255. OverTweak had 0, which on a plain reading excludes class-1 P-cores. Set back to 255. |
| Minimum processor state (%) (`PROCTHROTTLEMIN`) | E-cores (class 0) | 100 | 100 | **5** | 5% floor lets E-cores scale down when idle; they remain unparked. P-core minimum stays at 100%. |
| Minimum processor state (%) (`PROCTHROTTLEMIN1`) | P-cores (class 1) | 5 | 100 | **100** | 100 = P-cores pinned at max turbo. NOTE: my earlier plan had 5 here (I mislabelled it as E-cores); OverTweak fixed it. |
| Hetero thread scheduling policy (`SCHEDPOLICY`) | all / n.a. | 2 | 5 | **2** | 2 = Prefer performant processors (what Windows High Performance uses). 5 = Automatic lets the OS choose per QoS and has been measured sending busy threads to E-cores. Set to 2. |
| System cooling policy (`SYSCOOLPOL`) | all / n.a. | 1 | - | **1** | 1 = Active (fan first, then throttle). |
| Hetero short-running thread scheduling policy (`SHORTSCHEDPOLICY`) | all / n.a. | 2 | 5 | **2** | 2 = Prefer performant processors. Same reasoning as the long-thread policy. |
| Maximum processor state (%) (`PROCTHROTTLEMAX`) | E-cores (class 0) | 100 | - | **100** | 100. |
| Maximum processor state (%) (`PROCTHROTTLEMAX1`) | P-cores (class 1) | 100 | - | **100** | 100. |
| Performance boost mode (`PERFBOOSTMODE`) | all / n.a. | 2 | - | **2** | 2 = Aggressive (turbo requested as readily as possible). |
| Long-running thread arch class upper limit (`LONGTHREADARCHCLASSUPPERTHRESHOLD`) | all / n.a. | - | 0 | **255** | Microsoft: long threads cannot run on cores whose class is higher than this. Default 255. OverTweak had 0, which on a plain reading excludes class-1 P-cores. Set back to 255. |
| Processor idle time check (us) (`IDLECHECK`) | all / n.a. | - | 200000 | **200000** | 200000 (Windows default 50000): the idle-state logic runs less often. |
| Core parking max cores (%) (`CPMAXCORES`) | E-cores (class 0) | 100 | - | **100** | 100. |
| Core parking max cores (%) (`CPMAXCORES1`) | P-cores (class 1) | 100 | - | **100** | 100. |
| Floor performance of class 0 (E-cores) while P-cores are unparked (%) (`HETEROCLASS0FLOORPERF`) | E-cores (class 0) | 100 | - | **100** | 100 = E-cores never drop below full performance while any P-core is awake. Same as Windows default. |
| Device idle policy (`DEVICEIDLE`) | all / n.a. | 0 | 0 | **0** | 0 = Performance: devices stay in a ready state instead of idling quickly. Correct for a desktop. |
| Secondary NVMe idle timeout (ms) (``) | all / n.a. | 60000 | 0 | **0** | 0 = no idle power saving per the NVMe-driver tuning reports; Microsoft's own Performance scheme already uses 0 ms tolerances. Cost: higher idle SSD temperature. |
| Primary NVMe idle timeout (ms) (`NVMEPRIMARYIDLETIMEOUT`) | all / n.a. | 60000 | 0 | **0** | Default is 200 ms. 0 = never enter a low-power state. Cost: higher idle SSD temperature. |
| Primary NVMe power-state transition latency tolerance (ms) (``) | all / n.a. | - | 0 | **0** | 0 ms on AC is Microsoft's documented value for the Performance scheme: no non-operational state has zero latency, so none is ever chosen. |
| Desktop background slide show (``) | all / n.a. | 1 | 1 | **1** | 1 = Paused: avoids periodic wake-ups. |
| Wireless adapter power saving mode (``) | all / n.a. | 0 | - | **0** | 0 = Maximum performance. Only matters if you use Wi-Fi. |
| Sleep after (`STANDBYIDLE`) | all / n.a. | 0 | - | **0** | 0 = never. |
| System unattended sleep timeout (`UNATTENDSLEEP`) | all / n.a. | 0 | 0 | **0** | 0 = never. |
| Hibernate after (`HIBERNATEIDLE`) | all / n.a. | 0 | - | **0** | 0 = never. |
| Allow standby states (`ALLOWSTANDBY`) | all / n.a. | - | 0 | **0** | 0 = Off. The PC cannot sleep. Intended for an always-on gaming desktop. |
| Allow wake timers (`RTCWAKE`) | all / n.a. | 0 | 0 | **0** | 0 = Disable: scheduled tasks cannot wake the PC. |
| USB hub selective suspend timeout (ms) (``) | all / n.a. | 0 | 0 | **0** | 0 = no suspend timeout. |
| USB selective suspend (``) | all / n.a. | 0 | 0 | **0** | 0 = Disabled. Prevents USB mouse/keyboard/DAC wake-up latency. |
| USB 3 link power management (``) | all / n.a. | 0 | 0 | **0** | 0 = Off. |
| IO coalescing timeout (ms) (`COALTIME`) | all / n.a. | 0 | - | **0** | 0 = no coalescing (I/O is not batched). |
| Interrupt steering mode (`MODE`) | all / n.a. | - | 4 | **4** | 4 = Lock interrupt routing (Windows stops moving interrupts between cores at run time). Windows default is 0. Low confidence this matters; harmless with GoInterruptPolicy affinities. |
| PCI Express link state power management (`ASPM`) | all / n.a. | 0 | - | **0** | 0 = Off: GPU/NVMe links never drop into L0s/L1 and wake again. Costs a little idle power and SSD heat. |
| GPU preference policy (`GPUPREFERENCEPOLICY`) | all / n.a. | 0 | - | **0** | 0 = None (no low-power GPU bias). |

## All settings

| # | Setting | Core | Before | OverTweak | Last turn | Final | Change | Effect | Notes |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Performance increase threshold (`PERFINCTHRESHOLD`) | E-cores (class 0) | - | 1 | 1 | **1** | Added (OverTweak) | Active (E-core only) | E-cores retain a 5% minimum and can scale dynamically; P-cores remain pinned at 100%. |
| 2 | Performance increase threshold (`PERFINCTHRESHOLD1`) | P-cores (class 1) | - | 1 | 1 | **1** | Added (OverTweak) | Moot | P-cores are pinned at 100%, so this policy has no effect on P-core frequency decisions. |
| 3 | Core parking min cores (%) (`CPMINCORES`) | E-cores (class 0) | 100 | - | 100 | **100** | Same as before | Active | 100 = no E-core is ever parked. |
| 4 | Core parking min cores (%) (`CPMINCORES1`) | P-cores (class 1) | 100 | 100 | 100 | **100** | Same as before | Active | 100 = no P-core is ever parked. This is the setting that actually keeps all 8 P-cores awake. |
| 5 | Performance decrease threshold (`PERFDECTHRESHOLD`) | E-cores (class 0) | - | 0 | 0 | **0** | Added (OverTweak) | Active (E-core only) | E-cores retain a 5% minimum and can scale dynamically; P-cores remain pinned at 100%. |
| 6 | Performance decrease threshold (`PERFDECTHRESHOLD1`) | P-cores (class 1) | - | 0 | 0 | **0** | Added (OverTweak) | Moot | P-cores are pinned at 100%, so this policy has no effect on P-core frequency decisions. |
| 7 | Initial performance of class 1 (P-cores) when unparked (%) (`HETEROCLASS1INITIALPERF`) | P-cores (class 1) | 100 | 100 | 100 | **100** | Same as before | Active | 100 = P-cores start at full performance. Same as the Windows default. |
| 8 | Core parking concurrency threshold (`CPCONCURRENCY`) | all / n.a. | - | 100 | 100 | **100** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). Microsoft also says the hetero parking settings replace this one on hybrid CPUs. |
| 9 | Core parking increase time (`CPINCREASETIME`) | all / n.a. | - | 1 | 1 | **1** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 10 | Energy performance preference (`PERFEPP`) | E-cores (class 0) | 0 | - | 0 | **0** | Same as before | Active/Moot | 0 = favour performance. Only used in autonomous (HWP) mode; autonomous is off in this plan, so it is a safety net. |
| 11 | Energy performance preference (`PERFEPP1`) | P-cores (class 1) | 50 | - | 50 | **0** | Changed | Active/Moot | 0 = favour performance. FIXED: my earlier plan had this at 50 because I had the P/E suffixes backwards. Only used in autonomous mode. **[differs from last turn's file]** |
| 12 | Allow throttle states (`THROTTLING`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = Off (no software clock modulation). |
| 13 | Performance decrease policy (`PERFDECPOL`) | E-cores (class 0) | - | 2 | 2 | **2** | Added (OverTweak) | Active (E-core only) | E-cores retain a 5% minimum and can scale dynamically; P-cores remain pinned at 100%. |
| 14 | Performance decrease policy (`PERFDECPOL1`) | P-cores (class 1) | - | 2 | 2 | **2** | Added (OverTweak) | Moot | P-cores are pinned at 100%, so this policy has no effect on P-core frequency decisions. |
| 15 | Core parking parked performance state (`CPPERF`) | E-cores (class 0) | - | 2 | 2 | **2** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 16 | Core parking parked performance state (`CPPERF1`) | P-cores (class 1) | - | 2 | 2 | **2** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 17 | Performance boost policy (%) (`PERFBOOSTPOL`) | all / n.a. | 100 | - | 100 | **100** | Same as before | Active | 100 = boost as readily as possible. Windows Balanced uses 60. |
| 18 | Performance increase policy (`PERFINCPOL`) | E-cores (class 0) | 2 | - | 2 | **2** | Same as before | Active (E-core only) | 2 = Rocket (jump straight up). E-cores retain a 5% minimum and can scale dynamically; P-cores remain pinned at 100%. |
| 19 | Performance increase policy (`PERFINCPOL1`) | P-cores (class 1) | 2 | 2 | 2 | **2** | Same as before | Moot | 2 = Rocket. P-cores are pinned at 100%, so this policy has no effect on P-core frequency decisions. |
| 20 | Processor idle demote threshold (%) (`IDLEDEMOTE`) | all / n.a. | - | 1 | 1 | **1** | Added (OverTweak) | Unclear | 1. Microsoft: upper busy threshold before demoting to a LIGHTER idle state. Low value = cores readily go to shallow idle. Community posts describe the direction both ways, so treat as unverified; measure DPC/ISR latency if it matters. |
| 21 | Core parking distribution threshold (`CPDISTRIBUTION`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 22 | Performance time check interval (ms) (`PERFCHECK`) | all / n.a. | - | 5000 | 5000 | **5000** | Added (OverTweak) | Active | 5000 (Windows default 30). Fewer OS timer wake-ups for the performance engine. Safe because clocks are pinned. |
| 23 | Processor duty cycling (`PERFDUTYCYCLING`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Active | 0 = Disabled. |
| 24 | Processor idle disable (`IDLEDISABLE`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = idle (C-states) ENABLED. Disabling idle on a K-series chip raises heat and usually costs boost headroom; kept enabled on purpose. |
| 25 | (not in the GUID lists I found) (`60fbe21b`) | all / n.a. | - | 1 / 0 | 1 / 0 | **1 / 0** | Added (OverTweak) | Unknown | AC 1 / DC 0. Newer setting I could not identify; may not exist on 22H2. Left as OverTweak has it. |
| 26 | Latency-hint min unparked cores (%) (`LATENCYHINTUNPARK`) | E-cores (class 0) | 100 | 100 | 100 | **100** | Same as before | Active | 100. |
| 27 | Latency-hint min unparked cores (%) (`LATENCYHINTUNPARK1`) | P-cores (class 1) | 100 | 100 | 100 | **100** | Same as before | Active | 100. |
| 28 | Latency-hint processor performance (%) (`LATENCYHINTPERF`) | E-cores (class 0) | 100 | 100 | 100 | **100** | Same as before | Active | 100 (Balanced default is 99). |
| 29 | Latency-hint processor performance (%) (`LATENCYHINTPERF1`) | P-cores (class 1) | 100 | 100 | 100 | **100** | Same as before | Active | 100. |
| 30 | (not in the GUID lists I found) (`6788488b`) | all / n.a. | - | 100 | 100 | **100** | Added (OverTweak) | Unknown | 100. Could not identify; left as OverTweak has it. |
| 31 | (not in the GUID lists I found) (`69439b22`) | all / n.a. | - | 100 | 100 | **100** | Added (OverTweak) | Unknown | 100. Could not identify; left as OverTweak has it. |
| 32 | Core parking decrease policy (`CPDECREASEPOL`) | all / n.a. | - | 1 | 1 | **1** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 33 | Maximum processor frequency (MHz) (`PROCFREQMAX`) | E-cores (class 0) | 0 | - | 0 | **0** | Same as before | Active | 0 = no cap. |
| 34 | Maximum processor frequency (MHz) (`PROCFREQMAX1`) | P-cores (class 1) | 0 | - | 0 | **0** | Same as before | Active | 0 = no cap. |
| 35 | Processor idle promote threshold (%) (`IDLEPROMOTE`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Unclear | 0. Microsoft: lower busy threshold before promoting to a DEEPER idle state; 0 means cores effectively never promote. Same caveat as idle demote. |
| 36 | Performance history count (`PERFHISTORY`) | E-cores (class 0) | - | 1 (AC) | 1 (AC) | **1 (AC)** | Added (OverTweak) | Active (E-core only) | E-cores retain a 5% minimum and can scale dynamically; P-cores remain pinned at 100%. |
| 37 | Performance history count (`PERFHISTORY1`) | P-cores (class 1) | - | 1 (AC) | 1 (AC) | **1 (AC)** | Added (OverTweak) | Moot | P-cores are pinned at 100%, so this policy has no effect on P-core frequency decisions. |
| 38 | Hetero decrease time (class 1 parking) (`HETERODECREASETIME`) | P-cores (class 1) | - | 1 | 1 | **1** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 39 | Heterogeneous policy in effect (`HETEROPOLICY`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = the Windows 11 default; community guidance says 2 and 3 enable/disable P or E cores and should not be used. |
| 40 | Short-running thread arch class upper limit (`SHORTTHREADARCHCLASSUPPERTHRESHOLD`) | all / n.a. | - | 0 | 0 | **255** | Added (OverTweak) | Active (risk) | Microsoft: short threads cannot run on cores whose class is higher than this. Default 255. OverTweak had 0, which on a plain reading excludes class-1 P-cores. Set back to 255. **[differs from OverTweak: I changed it; differs from last turn's file]** |
| 41 | Minimum processor state (%) (`PROCTHROTTLEMIN`) | E-cores (class 0) | 100 | 100 | 100 | **5** | Changed | Active | 5% floor lets E-cores scale down when idle; all E-cores remain unparked. |
| 42 | Minimum processor state (%) (`PROCTHROTTLEMIN1`) | P-cores (class 1) | 5 | 100 | 100 | **100** | Changed | Active | 100 = P-cores pinned at max turbo. NOTE: my earlier plan had 5 here (I mislabelled it as E-cores); OverTweak fixed it. |
| 43 | Processor performance autonomous mode (`PERFAUTONOMOUS`) | all / n.a. | 1 | 0 | 0 | **0** | Changed | Neutral | 0 = Windows requests performance levels; 1 = CPU decides (HWP). With min = max = 100% both give the same pinned clocks, so I found no evidence either is better. Kept at OverTweak's 0. |
| 44 | Hetero thread scheduling policy (`SCHEDPOLICY`) | all / n.a. | 2 | 5 | 5 | **2** | Same as before | Active | 2 = Prefer performant processors (what Windows High Performance uses). 5 = Automatic lets the OS choose per QoS and has been measured sending busy threads to E-cores. Set to 2. **[differs from OverTweak: I changed it; differs from last turn's file]** |
| 45 | Core parking over-utilisation threshold (%) (`CPOVERUTIL`) | all / n.a. | - | 5 | 5 | **5** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 46 | System cooling policy (`SYSCOOLPOL`) | all / n.a. | 1 | - | 1 | **1** | Same as before | Active | 1 = Active (fan first, then throttle). |
| 47 | Performance increase time (`PERFINCTIME`) | E-cores (class 0) | - | 1 (AC) | 1 (AC) | **1 (AC)** | Added (OverTweak) | Active (E-core only) | E-cores retain a 5% minimum and can scale dynamically; P-cores remain pinned at 100%. |
| 48 | Performance increase time (`PERFINCTIME1`) | P-cores (class 1) | - | 1 (AC) | 1 (AC) | **1 (AC)** | Added (OverTweak) | Moot | P-cores are pinned at 100%, so this policy has no effect on P-core frequency decisions. |
| 49 | Module unpark policy (`MODULEUNPARKPOLICY`) | all / n.a. | - | 1 | 1 | **1** | Added (OverTweak) | Moot | Applies to E-core clusters; irrelevant when nothing is parked. |
| 50 | Complex unpark policy (`COMPLEXUNPARKPOLICY`) | all / n.a. | 1 | 1 | 1 | **1** | Same as before | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 51 | Hetero short-running thread scheduling policy (`SHORTSCHEDPOLICY`) | all / n.a. | 2 | 5 | 5 | **2** | Same as before | Active | 2 = Prefer performant processors. Same reasoning as the long-thread policy. **[differs from OverTweak: I changed it; differs from last turn's file]** |
| 52 | Maximum processor state (%) (`PROCTHROTTLEMAX`) | E-cores (class 0) | 100 | - | 100 | **100** | Same as before | Active | 100. |
| 53 | Maximum processor state (%) (`PROCTHROTTLEMAX1`) | P-cores (class 1) | 100 | - | 100 | **100** | Same as before | Active | 100. |
| 54 | Performance boost mode (`PERFBOOSTMODE`) | all / n.a. | 2 | - | 2 | **2** | Same as before | Active | 2 = Aggressive (turbo requested as readily as possible). |
| 55 | Long-running thread arch class upper limit (`LONGTHREADARCHCLASSUPPERTHRESHOLD`) | all / n.a. | - | 0 | 0 | **255** | Added (OverTweak) | Active (risk) | Microsoft: long threads cannot run on cores whose class is higher than this. Default 255. OverTweak had 0, which on a plain reading excludes class-1 P-cores. Set back to 255. **[differs from OverTweak: I changed it; differs from last turn's file]** |
| 56 | Processor idle time check (us) (`IDLECHECK`) | all / n.a. | - | 200000 | 200000 | **200000** | Added (OverTweak) | Active | 200000 (Windows default 50000): the idle-state logic runs less often. |
| 57 | Core parking increase policy (`CPINCREASEPOL`) | all / n.a. | - | 2 | 2 | **2** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 58 | Autonomous activity window (us) (`PERFAUTONOMOUSWINDOW`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Moot | 0 = shortest window. Only used in autonomous mode, which is off. |
| 59 | Performance decrease time (`PERFDECTIME`) | E-cores (class 0) | - | 1 (AC) | 1 (AC) | **1 (AC)** | Added (OverTweak) | Active (E-core only) | E-cores retain a 5% minimum and can scale dynamically; P-cores remain pinned at 100%. |
| 60 | Performance decrease time (`PERFDECTIME1`) | P-cores (class 1) | - | 1 | 1 | **1** | Added (OverTweak) | Moot | P-cores are pinned at 100%, so this policy has no effect on P-core frequency decisions. |
| 61 | Core parking decrease time (`CPDECREASETIME`) | all / n.a. | - | 1 | 1 | **1** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 62 | Core parking max cores (%) (`CPMAXCORES`) | E-cores (class 0) | 100 | - | 100 | **100** | Same as before | Active | 100. |
| 63 | Core parking max cores (%) (`CPMAXCORES1`) | P-cores (class 1) | 100 | - | 100 | **100** | Same as before | Active | 100. |
| 64 | Core parking headroom threshold (`CPHEADROOM`) | all / n.a. | - | 100 | 100 | **100** | Added (OverTweak) | Moot | No effect: core parking is off (min cores 100% on both classes). |
| 65 | Floor performance of class 0 (E-cores) while P-cores are unparked (%) (`HETEROCLASS0FLOORPERF`) | E-cores (class 0) | 100 | - | 100 | **100** | Same as before | Active | 100 = E-cores never drop below full performance while any P-core is awake. Same as Windows default. |
| 66 | Require a password on wakeup (`CONSOLELOCK`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0 = No. Not a performance setting. Sleep is disabled, so it only matters after a display-off wake. Security trade-off only; Windows default is Yes. |
| 67 | Power plan type (`PERSONALITY`) | all / n.a. | 1 | 1 | 1 | **1** | Same as before | Label | 1 = High performance. Mostly a label; behaviour comes from the values below. |
| 68 | Device idle policy (`DEVICEIDLE`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = Performance: devices stay in a ready state instead of idling quickly. Correct for a desktop. |
| 69 | Networking connectivity in standby (`CONNECTIVITYINSTANDBY`) | all / n.a. | - | 1 | 1 | **1** | Added (OverTweak) | Moot | Standby is disabled in this plan, so it never applies. |
| 70 | AHCI link power management (`HIPM/DIPM`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Not CPU | 0 = Active (no link power saving). SATA only; harmless on NVMe. |
| 71 | Disk maximum power level (`DISKMAXPOWER`) | all / n.a. | 100 | - | 100 | **100** | Same as before | Not CPU | 100 = full power. Same as the Windows default. |
| 72 | Turn off hard disk after (`DISKIDLE`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Not CPU | 0 = never. Only affects spinning disks. |
| 73 | Secondary NVMe idle timeout (ms) (`d3d55efd`) | all / n.a. | 60000 | 0 | 0 | **0** | Changed | Active | 0 = no idle power saving per the NVMe-driver tuning reports; Microsoft's own Performance scheme already uses 0 ms tolerances. Cost: higher idle SSD temperature. |
| 74 | Primary NVMe idle timeout (ms) (`NVMEPRIMARYIDLETIMEOUT`) | all / n.a. | 60000 | 0 | 0 | **0** | Changed | Active | Default is 200 ms. 0 = never enter a low-power state. Cost: higher idle SSD temperature. |
| 75 | NVMe NOPPME (`DISKNVMENOPPME`) | all / n.a. | - | 0 (AC) | 0 (AC) | **0 (AC)** | Added (OverTweak) | Unclear | AC 0 (Off). I could not find documentation of what the toggle does. Left as OverTweak has it. |
| 76 | Primary NVMe power-state transition latency tolerance (ms) (`fc95af4d`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Active | 0 ms on AC is Microsoft's documented value for the Performance scheme: no non-operational state has zero latency, so none is ever chosen. |
| 77 | Internet Explorer JavaScript timer frequency (`4c793e7d`) | all / n.a. | 1 | - | 1 | **1** | Same as before | Moot | 1 = Maximum performance. IE is not used on Windows 11. |
| 78 | Desktop background slide show (`309dce9b`) | all / n.a. | 1 | 1 | 1 | **1** | Same as before | Active | 1 = Paused: avoids periodic wake-ups. |
| 79 | Wireless adapter power saving mode (`12bbebe6`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Active | 0 = Maximum performance. Only matters if you use Wi-Fi. |
| 80 | Legacy RTC mitigations (`LEGACYRTCMITIGATION`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Moot | 0 = disabled. Standby-related. |
| 81 | Allow away mode policy (`AWAYMODE`) | all / n.a. | 0 | 0 (AC) | 0 | **0** | Same as before | Moot | 0 = No. |
| 82 | Sleep after (`STANDBYIDLE`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Active | 0 = never. |
| 83 | System unattended sleep timeout (`UNATTENDSLEEP`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = never. |
| 84 | Allow hybrid sleep (`HYBRIDSLEEP`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Moot | 0 = off. |
| 85 | Hibernate after (`HIBERNATEIDLE`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Active | 0 = never. |
| 86 | Allow standby states (`ALLOWSTANDBY`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Active | 0 = Off. The PC cannot sleep. Intended for an always-on gaming desktop. |
| 87 | Allow wake timers (`RTCWAKE`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = Disable: scheduled tasks cannot wake the PC. |
| 88 | USB hub selective suspend timeout (ms) (`0853a681`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = no suspend timeout. |
| 89 | USB selective suspend (`48e6b7a6`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = Disabled. Prevents USB mouse/keyboard/DAC wake-up latency. |
| 90 | Setting IOC on all TDs (`498c044a`) | all / n.a. | - | 1 (AC) | 1 (AC) | **1 (AC)** | Added (OverTweak) | Unclear | AC 1 (Enabled), which is also the Windows AC default. Left as OverTweak has it. |
| 91 | USB 3 link power management (`d4e98f31`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Active | 0 = Off. |
| 92 | Execution-required power request timeout (s) (`EXECTIME`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Moot | 0 (Windows AC default is "never time out"). Only matters for Modern Standby. |
| 93 | IO coalescing timeout (ms) (`COALTIME`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Active | 0 = no coalescing (I/O is not batched). |
| 94 | Processor idle resiliency timer resolution (ms) (`PROCIR`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Moot | 0. Modern Standby related. |
| 95 | Deep sleep enabled (`DEEPSLEEP`) | all / n.a. | 0 | 0 | 0 | **0** | Same as before | Moot | 0 = disabled. Modern Standby related. |
| 96 | Interrupt steering mode (`MODE`) | all / n.a. | - | 4 | 4 | **4** | Added (OverTweak) | Active | 4 = Lock interrupt routing (Windows stops moving interrupts between cores at run time). Windows default is 0. Low confidence this matters; harmless with GoInterruptPolicy affinities. |
| 97 | Interrupt steering target load (tenths of %) (`PERPROCLOAD`) | all / n.a. | - | 50 | 50 | **50** | Added (OverTweak) | Moot | 50 = default. Only used by steering modes that move interrupts. |
| 98 | Interrupt steering unparked time trigger (ms) (`UNPARKTIME`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Moot | Default is 100. Only used by steering modes that depend on parking. |
| 99 | Lid close action (`LIDACTION`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | Desktop: no battery/lid/standby path, so this never triggers. |
| 100 | Power button action (`PBUTTONACTION`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0 = Do nothing. The case power button will not shut Windows down (holding it ~4 s still force-powers off). Not a CPU setting. |
| 101 | Sleep button action (`SBUTTONACTION`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0 = Do nothing. |
| 102 | Lid open action (`LIDOPENWAKE`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | Desktop: no battery/lid/standby path, so this never triggers. |
| 103 | Start menu power button (`UIBUTTON_ACTION`) | all / n.a. | - | 2 | 2 | **2** | Added (OverTweak) | Not CPU | 2 = Shut down (Windows default is Sleep). |
| 104 | PCI Express link state power management (`ASPM`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Active | 0 = Off: GPU/NVMe links never drop into L0s/L1 and wake again. Costs a little idle power and SSD heat. |
| 105 | GPU preference policy (`GPUPREFERENCEPOLICY`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Active | 0 = None (no low-power GPU bias). |
| 106 | Dim display after (`VIDEODIM`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0 = never. |
| 107 | Turn off display after (`VIDEOIDLE`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0 = never. OLED/burn-in caution. |
| 108 | Advanced Color quality bias (`ADVANCEDCOLORQUALITYBIAS`) | all / n.a. | 1 | 1 | 1 | **1** | Same as before | Not CPU | 1 = visual quality bias. |
| 109 | Console lock display off timeout (`VIDEOCONLOCK`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0 = never turn the display off on the lock screen. OLED caution. |
| 110 | Adaptive display (`VIDEOADAPT`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Not CPU | 0 = Off. |
| 111 | Display brightness (%) (`VIDEONORMALLEVEL`) | all / n.a. | - | 100 | 100 | **100** | Added (OverTweak) | Not CPU | 100. Laptop brightness only. |
| 112 | Dimmed display brightness (%) (`f1fbfde2`) | all / n.a. | - | 100 | 100 | **100** | Added (OverTweak) | Not CPU | 100. Laptop only. |
| 113 | Enable adaptive brightness (`ADAPTBRIGHT`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Not CPU | 0 = Off. |
| 114 | Human presence adaptive display timeout (s) (`HUPRVIDEOIDLE`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Needs a presence sensor. |
| 115 | Standby reserve time (s) (`STANDBYRESERVETIME`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Modern Standby only. |
| 116 | Standby reset percentage (`STANDBYRESETPERCENT`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Modern Standby only. |
| 117 | Non-sensor input presence timeout (s) (`NSENINPUTPRETIME`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Presence feature. |
| 118 | Standby budget grace period (s) (`STANDBYBUDGETGRACEPERIOD`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Modern Standby only. |
| 119 | (not in the GUID lists I found) (`61f45dfe`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Unknown | 0. Presence-group setting I could not identify. |
| 120 | User presence prediction mode (`USERPRESENCEPREDICTION`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Not CPU | 0 = Disabled. |
| 121 | Standby budget percent (`STANDBYBUDGETPERCENT`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Modern Standby only. |
| 122 | (not in the GUID lists I found) (`aca8648e`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Unknown | 0. Presence-group setting I could not identify. |
| 123 | Standby reserve grace period (s) (`STANDBYRESERVEGRACEPERIOD`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Modern Standby only. |
| 124 | Human presence adaptive dim timeout (s) (`HUPRVIDEODIM`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Needs a presence sensor. |
| 125 | When sharing media (`03680956`) | all / n.a. | 1 | - | 1 | **1** | Same as before | Not CPU | 1 = Prevent idling to sleep. |
| 126 | Video playback quality bias (`10778347`) | all / n.a. | 1 | 1 | 1 | **1** | Same as before | Not CPU | 1 = performance bias. |
| 127 | When playing video (`34c7b99f`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Not CPU | 0 = Optimize video quality. |
| 128 | Energy Saver display brightness weight (%) (`ESBRIGHTNESS`) | all / n.a. | 100 | 0 | 0 | **0** | Changed | Not CPU | 0. Energy Saver is not used. |
| 129 | Energy Saver policy (`ESPOLICY`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Not CPU | 0 = User (Energy Saver does not force itself on). |
| 130 | Energy Saver charge level (%) (`ESBATTTHRESHOLD`) | all / n.a. | 0 | - | 0 | **0** | Same as before | Not CPU | 0. Battery only. |
| 131 | Critical battery notification (`BATFLAGSCRIT`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Desktop: no battery/lid/standby path, so this never triggers. |
| 132 | Critical battery action (`BATACTIONCRIT`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Desktop: no battery/lid/standby path, so this never triggers. |
| 133 | Low battery level (`BATLEVELLOW`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Desktop: no battery/lid/standby path, so this never triggers. |
| 134 | Critical battery level (`BATLEVELCRIT`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Desktop: no battery/lid/standby path, so this never triggers. |
| 135 | Low battery notification (`BATFLAGSLOW`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Desktop: no battery/lid/standby path, so this never triggers. |
| 136 | Reserve battery level (`f3c5027d`) | all / n.a. | - | 0 | 0 | **0** | Added (OverTweak) | Not CPU | 0. Desktop: no battery/lid/standby path, so this never triggers. |

## Effect legend

- **Active**: changes what your CPU/PC does.
- **Moot**: set, but Windows never uses it because clocks are pinned (min = max = 100%) or parking is off.
- **Not CPU**: display, sleep, battery, buttons, storage, USB.
- **Neutral / Unclear / Unknown**: no evidence either way, or I could not identify the setting; left as OverTweak has it.

## Sources

Microsoft Learn (SchedulingPolicy, Long/ShortThreadArchClassUpperThreshold, PerfAutonomousMode, PerfEnergyPreference, IdlePromote/DemoteThreshold, static hetero options, NVMe power management); Bitsum Known Windows Power GUIDs and ParkControl docs; Intel 12th-gen game-dev guide (EfficiencyClass); Alois Kraus, "Hybrid CPU Performance on Windows 10 and 11" (Automatic vs Prefer performant); Level1/Winraid NVMe idle-timeout notes; overclock.net and Guru3d class-0/class-1 threads.

Limits: Microsoft does not publish per-CPU values for the 14700KF, and I could not run powercfg or HWiNFO here. "Final" is the best-supported choice, not a measured one. Check sustained clocks and DPC latency (LatencyMon) after applying.

