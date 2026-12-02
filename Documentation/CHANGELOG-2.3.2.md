# PUPPYOS 2.3.2

- TraySense.exe (SHA-256 8871d18632bae884f5f2638fabd4eee85f2822f02af573b928288c73a0dc01ed) is bundled in `Executables` and installed from there; the GitHub release download is only a fallback.
- PawnIO is installed immediately by launching `TraySense.exe /install-pawnio` (TraySense downloads PawnIO 2.2.0 and checks its own built-in SHA-256). If PawnIO is not detected within about two minutes, the same installer is downloaded directly and run only when its Authenticode signature is valid.
- Everything is logged to `%ProgramData%\PUPPYOS\extras.log`. Not live-tested.
