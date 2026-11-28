#!/usr/bin/env bash
# Fails if an APK carries Google's proprietary client code: Firebase, ML Kit
# or Google Play services. Usage: tool/foss/check_apk.sh path/to/app.apk
#
# It reads the class references inside every dex file, which is where such
# code would be; a package name in a string or a resource proves nothing. See
# docs/release/foss.md for what this found before the scanner was swapped.
set -euo pipefail

apk="${1:?usage: check_apk.sh path/to/app.apk}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

unzip -q "$apk" 'classes*.dex' -d "$work"

found="$(
  for dex in "$work"/classes*.dex; do strings "$dex"; done \
    | grep -oE 'Lcom/google/(firebase|mlkit|android/gms)/[A-Za-z0-9_/$]+' \
    | awk -F/ '{print $1"/"$2"/"$3"/"$4}' | sort | uniq -c || true
)"

if [ -n "$found" ]; then
  echo "The APK carries proprietary Google code:" >&2
  echo "$found" >&2
  exit 1
fi
echo "foss: no Firebase, ML Kit or Play services classes in $(basename "$apk")"
