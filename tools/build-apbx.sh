#!/bin/sh
# Builds dist/CuteOS-<version>.apbx (AME Wizard playbook = zip, password "malte").
# Syncs Executables/PUPPYTOOL + extras from a cutetool checkout first if one is given:
#   tools/build-apbx.sh [path/to/cutetool]
set -e
cd "$(dirname "$0")/.."
if [ -n "$1" ] && [ -d "$1/PUPPYTOOL" ]; then
  rm -rf Executables/PUPPYTOOL && cp -r "$1/PUPPYTOOL" Executables/PUPPYTOOL
  cp "$1/Extras/Check-CuteOS.ps1" Executables/Check-CuteOS.ps1
  cp "$1/Extras/Apply-Checklist.ps1" "$1/Extras/PUPPYOS-Base.nip" Executables/
  # CuteOS dock (Rust) source - release.yml builds cutedock.exe into Executables/PUPPYTOOL
  if [ -d "$1/dock" ]; then rm -rf tools/dock && mkdir -p tools/dock && cp -r "$1/dock/Cargo.toml" "$1/dock/src" tools/dock/; fi
  rm -f Executables/PUPPYTOOL/cutedock.exe
fi
V=$(grep -o '<Version>[^<]*' playbook.conf | cut -d'>' -f2)
mkdir -p dist; rm -f "dist/CuteOS-$V.apbx"
zip -q -r -P malte "dist/CuteOS-$V.apbx" Configuration Documentation Executables Images playbook.conf
echo "dist/CuteOS-$V.apbx"
