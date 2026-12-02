# PUPPYOS 3.9.7

- **Media bar text was low quality:** "Segoe UI Variable" is a variable font that GDI+ cannot load,
  so it silently fell back to the old bitmap font. Now Segoe UI Semibold / Segoe UI, smooth
  anti-aliasing, high-quality pixel offset.
- **No album cover:** the cover is now read two ways (stream wrapper, then WinRT DataReader) and
  retried for up to 10 s per track (Spotify publishes the cover after the title). Failures are
  logged to media-bar.log.
- **Check PUPPYOS closed instantly:** the result now opens in Notepad (falls back to waiting for
  Enter), whether started from the desktop .bat or by double-clicking the .ps1.
