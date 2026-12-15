# CuteTool / CuteOS 3.40.63

- Added Native Display Manager profile discovery for the bundled XG270 EDID files and supported .bin, .dat, .inf, .txt, and .csv inputs.
- Added EDID block, extension-count, checksum, CTA and DisplayID timing inspection; the existing DisplayID 2.0 1920x1080 240.000 Hz profile is validated in CI.
- Added previous-override backup, timed keep/revert, explicit restore, and a one-click shortcut to the profile folder, with monitor/profile identity mismatch warnings.
- Replaced the visible CRU launcher with Native Display Manager while retaining the legacy CRU utility and profile files as a fallback until hardware verification.
- Removed the dashboard overview and retained its useful actions in a compact Quick Controls page.
- Made the CuteTool HUD adapt to shorter displays without shrinking its buttons and cards.
- Synced the Advanced Uninstaller and Moondrop LAN EQ utility into the CuteOS package.
- Removed obsolete Cute Dock build and packaging steps; CuteShell remains packaged.
- Fixed CuteTool/CuteOS bundled version synchronization and package validation.
