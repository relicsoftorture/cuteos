# PUPPYOS 3.7.0

## Hyyote: in-depth guide only
- Removed `13-hyyote-tweaks.yml` (from his old `files-` repo; it contained `Services\Null Start=4`,
  the line that broke the NUL device).
- New `13-hyyote-guide.yml`, from github.com/Hyyote/in-depth-Windows-tweaking only: his Autoruns
  service/driver list, 31 entries, applied only where the service exists, logged to
  `C:\ProgramData\PUPPYOS\hyyote-guide.log`.
- Left out of his list, because each breaks something here: PlugPlay, Winmgmt, KeyIso, Appinfo,
  AppXSvc, AppReadiness, ClipSVC, sppsvc, UdkUserSvc (reasons in the file header).
- Not taken: his bcdedit block, GPU core pinning, RWEverything MSR writes.

## Opline restored
- `14-opline-tweaks.yml` exactly as applied in 3.6.1 (your original choices, NVIDIA included).

## Manual\CRU
- Hyyote's CRU method, his screenshot, official CRU / SRE links, display-scaling note.

Zero value conflicts across the playbook.
