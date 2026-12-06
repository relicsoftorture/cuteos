# PUPPYOS 3.40.9

- Synchronize the bundled PUPPYTOOL with standalone release 3.40.9, including the documented DWM MMCSS opt-in lifecycle in ThreadBoost.
- Keep the MMCSS service available and retain the documented 10% low-priority CPU reserve; leave Windows task profiles and task priorities untouched.
- Add read-only MMCSS checks to Check PUPPYOS for service state, SystemResponsiveness, Games/Window Manager task profiles, and the last DWM MMCSS ThreadBoost event.
- Preserve the existing NIC-first installation order.
