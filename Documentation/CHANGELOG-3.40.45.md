# CuteOS 3.40.45

- **Taskbar Start button opens CuteShell Start.** CuteShell finds the button through UI Automation and
  places an invisible, non-activating click target over it, so Windows' own Start (or its "Critical Error"
  when Start was removed) no longer opens. Right-click still opens the Win+X menu. No hooks, nothing
  injected; hidden while a fullscreen app runs.
- **CuteShell Start**: the power menu is now two one-click buttons, Restart and Shut down.
