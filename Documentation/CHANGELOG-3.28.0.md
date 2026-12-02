# PUPPYOS 3.28.0

- PUPPYOS, PUPPYTOOL and Trinity now live in private GitHub repos (relicsoftorture/puppyos,
  /puppytool, /trinity). A push to main is the update (version.txt in the repo); the playbook .apbx is
  built and published as a GitHub Release automatically (GitHub Actions).
- PUPPYTOOL updates itself from GitHub: checks 2 minutes after start and every 6 hours, never
  installs while a game runs, shows what changed, keeps the previous version
  (tray > Roll back PUPPYTOOL). Updates also carry Check PUPPYOS, the media bar and the CRU
  profiles, so the Apply-x.bat files aren't needed any more.
- Trinity (image search) updates the same way from its repo (needs version.txt + Install-Trinity.ps1 there).
- Needs a read-only GitHub token once: tray > GitHub updates... (stored encrypted with Windows DPAPI).
