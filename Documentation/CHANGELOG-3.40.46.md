# CuteOS 3.40.46

- **Hardware Hub** in CuteTool (Configuration > Hardware). It reads the CPU, RAM, GPU, motherboard/BIOS, drives,
  PCIe, USB and monitors, including the CPU's real power limits and throttle reasons (PawnIO, read-only) and
  NVMe health.
- **Health & fixes / BIOS advisor**: microcode vs Intel's Vmin Shift fix (0x12F), limits vs Intel Default
  Settings, all-core overclock, XMP, Resizable BAR, GPU lane width, drive wear, WHEA errors, GPU driver resets.
- **BIOS settings through SCEWIN**: reads every setting; one-click XMP and Resizable BAR fixes with a full
  backup first and verification after the restart. Voltages, ratios, power/current limits and protections are
  never written.
- **GPU tuning** (power limit, clock offsets, profiles) with automatic undo after a driver reset, hardware
  error or crash while testing; **USB input device power** setting; **History** of every change.
