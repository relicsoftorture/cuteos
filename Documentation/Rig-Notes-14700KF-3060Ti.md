# Rig-specific notes: i7-14700KF + RTX 3060 Ti + Z790, Fortnite/Valorant, 240 Hz, no VRR

Things that matter for this exact machine and are **not** playbook registry tweaks. Ordered by how
much they actually change, biggest first.

## 1. BIOS microcode 0x12B or newer (do this first)

The i7-14700KF is one of the Raptor Lake parts affected by Vmin Shift Instability - the degradation
issue where the CPU becomes permanently unstable over time from excessive voltage requests. Intel's
0x12B microcode is the fix, shipped in motherboard BIOS updates, and Gigabyte described it as the
final mitigation for 13th/14th gen.

This is not a performance tweak. It is damage prevention, and it is irreversible once degradation has
happened. Check your current BIOS version against the latest on Gigabyte's support page for your
exact board revision and flash it if older.

While in BIOS, keep the **Intel default/performance power profile** rather than the board's
"Enhanced" or unlimited multi-core setting. An unlimited PL1/PL2 with a raised ICCMax is what drove
the degradation in the first place. For an i7, ICCMax should not be above 400 A.

## 2. Memory: XMP on

DDR5 at JEDEC defaults leaves real FPS on the table in Fortnite, since Unreal Engine is sensitive to
memory latency. Enable XMP, then test stability. This is a bigger Fortnite gain than any registry
value in this playbook.

## 3. E-cores and Hyper-Threading: leave both ON

Fortnite (UE5) spreads shader compilation, asset streaming and audio onto worker threads that are
happy on E-cores, which keeps them off the P-cores running the render and game threads. Valorant is
light enough that it does not care either way. Turning E-cores off to "reduce scheduler confusion" on
Windows 11 with current Thread Director costs you Fortnite performance for nothing.

## 4. Fortnite: Performance Mode is the single biggest lever

A 3060 Ti will be GPU-bound in Fortnite long before it feeds a 240 Hz panel in DirectX 12. Fortnite's
**Performance Mode** uses a different, far cheaper renderer and roughly doubles frame rate on this
class of card. Nothing in this playbook comes close to that effect.

## 5. Ultra Low Latency does nothing in DirectX 12 - use Reflex instead

The NVIDIA profile in this playbook sets Ultra Low Latency to Ultra (`390467 = 2`). NVIDIA's
low-latency mode only applies to DirectX 9 and 11. In DirectX 12 and Vulkan the engine owns queue
depth, so the setting is inert.

Fortnite in DX12 and Valorant both expose **NVIDIA Reflex**. Set it to **On + Boost** in the game.
That is the real low-latency path, and it does what you wanted Ultra Low Latency to do. The profile
value is harmless, just not doing anything in DX12 - keep it for DX11 titles.

## 6. Frame cap with no VRR

No VRR, 240 Hz, V-Sync forced off in the profile. That is already the lowest-latency configuration;
the cost is tearing. With Reflex On + Boost the driver paces frames just under the GPU limit, which
stabilises frametimes without adding the latency a V-Sync cap would. Do not add an in-game cap on top
of Reflex unless you are CPU-bound and chasing consistency.

## 7. Mouse and USB

- Keep the mouse on a rear port on its own controller, not sharing a hub with a headset or a
  capture device. The interrupt affinity script pins whichever controller the mouse is on, so if you
  move it to a port on a different controller, re-run the script.
- 1000 Hz polling is the safe default. 4000/8000 Hz raises interrupt load noticeably on some systems
  and can cost frametime consistency. Test both, do not assume higher is better.

## 8. Display

- Confirm 240 Hz is actually active in Windows display settings, not just supported by the panel.
- Turn Windows HDR and Auto HDR off. Both add a composition path and latency, and neither helps in
  these two games.

## 9. BIOS hygiene

- CSM off, Above 4G Decoding on (clean UEFI boot). Worth doing even with Resizable BAR off, which is
  what you asked to keep.
- Do **not** disable C-states while Turbo Boost is active. PC-Tuning is explicit that forcing C-State
  0 hurts single-threaded performance and raises temperature, and on this CPU heat is already the
  limiter.
- PCIe link speed at the maximum the board and card support. Verify the GPU is at x16 Gen 4 under
  load in HWiNFO, not dropped to x8 or Gen 1.

## 10. Driver install

Install the NVIDIA driver clean (DDU in safe mode, then driver only). Skip the NVIDIA App's
telemetry and overlay components unless you need the overlay for Reflex stats.

## Open items not applied

| Item | Why it is not in the playbook |
|---|---|
| MPO disable (`HKLM\SOFTWARE\Microsoft\Windows\Dwm\OverlayTestMode = 5`) | NVIDIA's documented workaround for windowed-mode stutter and flicker. Fixes a real bug but costs the multi-plane overlay path, so it is a trade, not a free win. Ask to have it added. |
| HAGS off | The playbook sets `HwSchMode = 2` (on). On a 3060 Ti with Reflex, on vs off is a benchmark item, and off sometimes lowers DPC latency. Needs measuring on your machine. |
| Per-game the old taskbar tool rules for Fortnite/Valorant | `12-finalize.yml` already has rules for Steam, EA and Ubisoft launchers. Adding the two game executables would need the old taskbar tool actually installed - see Taskbar-Troubleshooting.md. |
| CPU mitigations | Already disabled by CuteOS. Nothing more to add. |

Nothing in this file is applied automatically. None of it is tested on Windows.
