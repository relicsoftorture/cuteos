# PUPPYOS 3.28.0

- PUPPYOS, PUPPYTOOL and Trinity now live in private GitHub repos (relicsoftorture/puppyos,
  /puppytool, /trinity). New versions are published as GitHub Releases.
- PUPPYTOOL updates itself from GitHub: checks 2 minutes after start and every 6 hours, never
  installs while a game runs, shows what changed, keeps the previous version
  (tray > Roll back PUPPYTOOL). Updates also carry Check PUPPYOS, the media bar and the CRU
  profiles, so the Apply-x.bat files aren't needed any more.
- Trinity (image search) updates the same way from its repo as soon as it has a release.
- Needs a read-only GitHub token once: tray > GitHub updates... (stored encrypted with Windows DPAPI).
