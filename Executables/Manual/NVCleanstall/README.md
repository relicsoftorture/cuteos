# NVIDIA driver with NVCleanstall (Vortex FPS guide, section 10)

NVCleanstall (TechPowerUp, free) installs the NVIDIA driver with only the parts you pick.
Download it from TechPowerUp: https://www.techpowerup.com/download/techpowerup-nvcleanstall/
(not bundled - TechPowerUp's download mirrors can't be fetched automatically).

1. Run NVCleanstall -> "Install best possible driver for my hardware" -> latest Game Ready driver.
2. Components - tick:
   - Display Driver (required)
   - **NVIDIA App** (or "ShadowPlay / Share" on older drivers) - **needed for clipping**
   - HD Audio Driver only if you use audio over the monitor's DisplayPort/HDMI
   Leave PhysX, USB-C, FrameView and telemetry unticked.
3. Installation tweaks:
   - Disable installer telemetry & advertising: on
   - Disable Ansel: on
   - Perform a clean installation: on
   - Disable HDCP: **off** (some streaming sites refuse to play without HDCP)
   - Enable Message Signaled Interrupts: optional - your MSI settings are already handled
4. Install, reboot.
5. NVIDIA Control Panel -> Adjust desktop size and position -> **No Scaling**, perform scaling on **Display**.

6. **Run `Import-NVIDIA-Profile.bat` (in this folder)** - a clean install wipes driver profiles, so the PUPPYOS
   NVIDIA profile (Opline values, CUDA - Force P2 State off) has to be imported again.
7. Reboot twice: PUPPYOS sets NVIDIA dynamic P-states off at the next logon; it applies on the reboot after that.
If Windows ever reverts the driver: CuteOS blocks Windows Update driver installs, so it shouldn't.
