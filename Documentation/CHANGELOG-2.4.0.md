# PUPPYOS 2.4.0

New file `Configuration/puppyos/12-nvrx-extras.yml`, written as plain registry/command values from a review of the nvrx utility (nothing copied from its scripts). Every value that conflicts with an existing playbook value was NOT applied: the playbook wins.

Performance / latency
- MMCSS service Start=2, FTH disabled, GraphicsDrivers TdrDelay/TdrDdiDelay=8, EnableRuntimePowerManagement=0, MiracastForceDisable=1.
- Keyboard/mouse: MouseSensitivity=10, MouseTrails=0, KeyboardSpeed=31, InitialKeyboardIndicators=2, Keyboard Response filter values zeroed.
- USB (USB, usbhub): DisableSelectiveSuspend=1.
- Network: EnableLMHOSTS=0, SackOpts=1, RSC disabled, Teredo and ISATAP disabled.
- Hibernation extras: HibernateChecksummingEnabled=0, ForceHibernateDisabled, hibernate menu entry hidden.
- Unused drivers Start=4: arcsas, cht4tiscsi, cht4vbd, fdc, flpydisk, ItSas35i, sfloppy, scfilter, SpatialGraphFilter.

Quality of life
- Ads/tips/Spotlight/suggested content off, settings sync off, Insider experimentation off.

Deliberately not added (kept for your decision): bam, bowser, WacomPen, acpitime, AcpiPmi drivers; Windows AI removal; toast notifications off; Windows Update policy; per-app privacy ConsentStore denies; Defender/firewall/UAC removal; Device Manager disables.
Not live-tested on Windows.
