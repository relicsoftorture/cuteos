# PUPPYOS - notes for Claude

- Playbook = AME Wizard .apbx (zip, password malte), built by tools/build-apbx.sh. PUPPYTOOL source of
  truth is the `puppytool` repo; Executables/PUPPYTOOL here is a synced copy (build script syncs it).
- AME YAML: inline PowerShell double quotes get stripped - anything needing quotes goes in a .ps1.
- Bump playbook.conf <Version> + Documentation/CHANGELOG-<version>.md for every release; publish
  Release v<version> with the .apbx. Keep version numbers in step with puppytool.
- Constraints: never run Opline's batch; no MSR writes, HPET/test signing, wer.dll stub, DWM disable;
  don't reverse-engineer third-party tools; don't bundle license-restricted files publicly (repo stays
  private); no unpinned kernel drivers from plain HTTP; never read, write or inject into a game's memory.
- User: i7-14700KF (HT off), RTX 3060 Ti, Z790 EAGLE AX, DDR5-7400, XG270 240 Hz, 2400 DPI @ 4 kHz,
  Win 11 Home 23H2. Games: Fortnite, Valorant, Minecraft. Wants answer-first, concise replies,
  ToS-safety confirmation, risks flagged.
