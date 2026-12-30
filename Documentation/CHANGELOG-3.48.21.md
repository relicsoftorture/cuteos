# 3.48.21 — Uncapped NVIDIA profiles

- Fix stale root profile imports: the versioned bundled file now wins, and the installer synchronizes the compatibility copy.
- Disable known NVIDIA FPS limiters (foreground/background, legacy, idle/dynamic, CPL cached, Whisper/Battery Boost, quiet mode, GFN, AutoFL and Fast Sync dynamic cap). Preserve queue depth and unrelated performance settings.
- Import once per profile hash after installation/update on NVIDIA PCs, and through the existing NVIDIA profile and Repair CuteOS actions. The current Inspector backs up customized profiles, merges the base profile and clears explicitly customized nonzero FPS limits in app profiles, then exports again for verification. Other app settings stay intact.
- No GPU-specific live verification in CI; games, external limiters and predefined-only driver settings remain outside the exported custom profile audit. Review nvidia-profile.log and the before/after exports.
