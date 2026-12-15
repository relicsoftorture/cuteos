# CuteOS 3.41.0

## Bundled CuteTool

- Synchronize the bundled native CuteTool source and version with CuteTool 3.41.0.
- Add CuteTool Intelligence read-only system diagnostics, evidence-based recommendations, DPC/ISR report access, and report export.
- Add safer Thread Director scheduling with per-thread confidence/activity tracking, quiet-thread grace, preservation of external scheduling overrides, and rollback safeguards.
- Preserve the native Display Manager, imported CRU profile support, Advanced Uninstaller, and Moondrop LAN music EQ.

## Automatic sign-in

- Keep the automatic sign-in utility and its disable switch.
- Remove all password-entry and password-validation prompts.
- Configure passwordless sign-in without collecting or storing a user-entered password; log failures without prompting.

## Validation

- CuteTool native Windows build, ETW latency, UI, power-plan, Hardware Hub, Display Manager profile, PowerShell, CuteShell, and release-package checks pass in GitHub Actions.
- Actual monitor profile application/rollback and in-game frametime impact still require verification on the target PC.
