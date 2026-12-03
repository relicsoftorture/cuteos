# PUPPYOS 3.35.1

New in PUPPYTOOL: **Power plans** - a full power-plan editor, built in. Open it from the tray menu (right-click the P icon) > Power plans.

- Shows **every** Windows power setting, including the hidden ones (178 on a clean install), grouped the way Windows groups them.
- Every setting is explained in **plain language** (the important ones hand-written; the rest show Windows' own wording underneath as "Technical"), with a "for gaming" hint where it matters.
- Edit the **gaming** plan, the **desktop** plan, or **create a new one**. Changes apply right away, separately for plugged-in and on-battery.
- **Export** any plan to a `.pow` file.
- **Send to GitHub**: replace the gaming plan, replace the desktop plan, or add a plan alongside - this bumps the PUPPYOS version and publishes a release, so new installs get it. (Needs a GitHub token with write access.)

Playbook wiring to match:
- A shipped `Executables/PUPPYOS_Desktop.pow` (from "replace the desktop plan") is now imported as the desktop plan instead of the built-in defaults, and survives reboots.
- Extra plans in `Executables/plans/*.pow` ("add alongside") are imported on a fresh install.

Only Windows' own powercfg/powrprof is used - nothing touches a game.
