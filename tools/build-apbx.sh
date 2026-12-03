#!/bin/sh
# Builds dist/PUPPYOS-<version>.apbx (AME Wizard playbook = zip, password "malte").
# Syncs Executables/PUPPYTOOL + extras from a puppytool checkout first if one is given:
#   tools/build-apbx.sh [path/to/puppytool]
set -e
cd "$(dirname "$0")/.."
if [ -n "$1" ] && [ -d "$1/PUPPYTOOL" ]; then
  rm -rf Executables/PUPPYTOOL && cp -r "$1/PUPPYTOOL" Executables/PUPPYTOOL
  cp "$1/Extras/Check-PUPPYOS.ps1" Executables/Check-PUPPYOS.ps1
  cp "$1/Extras/Apply-Checklist.ps1" "$1/Extras/PUPPYOS-Base.nip" Executables/
fi
V=$(grep -o '<Version>[^<]*' playbook.conf | cut -d'>' -f2)
mkdir -p dist; rm -f "dist/PUPPYOS-$V.apbx"
zip -q -r -P malte "dist/PUPPYOS-$V.apbx" Configuration Documentation Executables Images playbook.conf
echo "dist/PUPPYOS-$V.apbx"
