# 3.46.4

- **Check CuteOS / Repair CuteOS**: CuteTool no longer closes itself and runs a hidden script (which looked like "the UI closes and nothing happens"). It now stays open, shows that the check is running, opens the report in Notepad, and tells you if the script is missing or failed.
- **Close apps while gaming**: CuteTool now logs and shows what it closed, what it kept and why. Steam is deliberately kept for games from a Steam library (KovaaK's, CS2, ...) because the game needs it. Write `!` in front of a name in the close list (for example `!steam`) to close it anyway.
