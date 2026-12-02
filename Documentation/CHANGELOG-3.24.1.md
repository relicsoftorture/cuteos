# PUPPYOS 3.24.1

- Discord install: fixes "A fatal Javascript error occurred - (InconsistentInstallerState) Attempt
  to install host that is currently running". The install step no longer kills the Discord
  installer or Discord's first-start updater halfway, and never runs the installer a second time
  while Discord is already installed or running. Discord is closed normally once its real window
  is up.
