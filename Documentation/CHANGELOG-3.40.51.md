# CuteOS 3.40.51

- **Network rebuilt:** every network setting now lives in one script (`CuteOS-Network.ps1`) instead of 5 places (13-network.yml, PUPPYOS-Network.bat, Apply-Network.ps1, Set-AutoMTU.ps1, Apply-Checklist.ps1). Nothing was dropped. Duplicates were merged, and the conflicts were settled for latency: RSS on with 1 queue, RSC / USO / URO / LSO off, checksum offload on, autotuning `normal` (was `experimental`), BBR2 kept. RSS follows your NIC interrupt pin. Undo: `CuteOS-Network.ps1 -Undo`.
- **Network test:** at CuteTool's first start after the restart, it measures your router round trip idle and while downloading, and keeps a value only if it clearly lowers latency. It covers RSS, RSC, USO, LSO, URO and the hidden Realtek values; buffers stay at 2048. Nothing else launches meanwhile; afterwards the cleanup runs, then your tools. Tray menu: Network test. Report: `nic-test.txt`.
- **GPU settings merged:** static values in `21-gpu.yml`; per-adapter values (P-states, deep C-states, HDCP) in `PUPPYOS-GPU.ps1`, re-applied at every logon. Duplicates removed.
- **Duplicates removed** elsewhere: FTH, inking personalization, keyboard flags, last-access, TrackNblOwner, Copilot policy (which was also written to the wrong key).
- **Power plans:** both plans are created reliably (one failing step used to leave only Low Latency). CuteTool checks and recreates both at every start, then picks by auto mode.
- **CRU:** Hyyote's method, one DisplayID 2.0 timing at exactly 240.000 Hz (585.648 MHz), no 60 / 144 Hz modes. A keep/revert window appears; with no click in 20 s it falls back to fastscan 240 Hz only, then to your previous profile. Audio over DisplayPort stops (the CTA block is removed).
- **Privacy / AI:** extra diagnostic-data policies, disk-controller telemetry, cross-device / Phone Link, cloud clipboard, voice activation, Bluetooth advertising and app diagnostics off; Notepad AI + Writing Tools off; file encryption (EFS) off. Undo: `CuteOS-Privacy.ps1 -Undo`.
- **Copilot removed completely:** app, Microsoft 365 Copilot, provider package, Start shortcuts, installed-apps entries; de-provisioned; runs again on every CuteTool update.
- **Apps:** Steam, Prism Launcher and Notepad++ (dark Draculassi theme, Cascadia Mono) are installed during setup.
- **CuteTool:** simpler Autoruns / CPU scheduler / Affinity tools; GPU driver files deleted after a verified install; sharper media bar text.
- Not added: stornvme LogSize / DiagnosticFlags. They're undocumented values the NVMe boot driver reads, and could stop Windows from booting.
