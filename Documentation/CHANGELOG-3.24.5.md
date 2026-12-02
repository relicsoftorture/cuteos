# PUPPYOS 3.24.5

- PUPPYTOOL Tools: BiosEditor (and the other GitHub tools) said "no download found" when GitHub's
  API refused the request (60 requests an hour without a login). It now reads the release page
  instead when that happens, reports a real connection failure as one, and lists the release's
  files if none matches. Releases whose tag isn't a version number (BiosEditor's tag is just
  "BiosEditor") are versioned by upload time, so re-uploads are picked up as updates.
