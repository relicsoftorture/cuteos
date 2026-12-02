# PUPPYOS

Vain-based AME Wizard playbook for an i7-14700KF / RTX 3060 Ti / Z790 gaming PC.

- Install: download the `.apbx` from the latest Release, open it in AME Wizard (password `malte`).
- After install, PUPPYTOOL (repo `puppytool`) and Trinity (repo `trinity`) update themselves from GitHub.
- Build: `tools/build-apbx.sh ../puppytool` -> `dist/PUPPYOS-<version>.apbx`; publish it as a Release `v<version>`.
- Changelogs: `Documentation/CHANGELOG-*.md`.

Private repo: based on the Vain playbook (license restricts redistribution) and bundles third-party
tools (RWEverything, TraySense, NIC driver, Raw Accel, ...). Do not make it public.
