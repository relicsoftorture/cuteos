# CuteOS 3.40.47

- **Hardware Hub - Memory timings**: the timings the RAM really runs (tCL-tRCD-tRP-tRAS, tCWL, tRFC, tREFI, tWR,
  tRTP, tRDRD, Gear), read from the memory controller through PawnIO's signed IntelMCHBAR module, with tips for
  tREFI / tRFC / Gear.
- **Hardware Hub - Sensors**: fan speeds, board and VRM temperatures, Vcore from the ITE sensor chip (PawnIO LpcIO,
  read-only). Fan control stays in the BIOS on purpose.
- **Hardware Hub - Network**: link speed/duplex, packet errors, driver type, adapter settings vs CuteOS's values,
  one-click re-apply, router/internet latency test.
- **BIOS settings**: completeness check of the SCEWIN export.
