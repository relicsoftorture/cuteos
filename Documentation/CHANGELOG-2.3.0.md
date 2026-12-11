# PUPPYOS 2.3.0 changes (on top of 2.2.0)

- `puppyos/11-extra-apps.yml` + `Install-Extras.ps1`: installs RWEverything portable x64 v1.7 to `C:\Program Files\RW-Everything` (SHA-256 pinned, download discarded on mismatch) and TraySense to `C:\Program Files\TraySense` (SHA-256 checked against the release's `.sha256`, logon task with highest privileges). Downloads fall back from Invoke-WebRequest to curl.exe to BITS. Log: `%ProgramData%\PUPPYOS\extras.log`.
- `base/03-apps.yml`: the 12 separate Visual C++ downloads are replaced by the VisualCppRedist AIO (`/ai /gm2`) plus `Verify-Redists.ps1`, which logs each runtime and falls back to Microsoft's signed 2015-2026 installers if needed. DirectX June 2010 is unchanged.
- `base/03-apps.yml` 7-Zip: `ContextMenu` 4903 -> 4 (only "Extract to <folder>"), `CascadedMenu` 0, `ElimDupExtract` 0 -> 1.
- `puppyos/30-network-bbr2.yml`: BBR2 for the Internet and InternetCustom templates, plus `loopbacklargemtu=disable`. Not live-tested.
