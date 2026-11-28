#!/usr/bin/env bash
# Fails if an APK carries Google's proprietary client code: Firebase, ML Kit
# or Google Play services. Usage: tool/foss/check_apk.sh path/to/app.apk
#
# It reads the class references inside every dex file, which is where such
# code would be; a package name in a string or a resource proves nothing.
# Release builds are shrunk by R8, which can rename a class nothing keeps, so
# the `foss` workflow also checks Gradle's resolved dependencies, where a
# renamed class still shows up under its artifact. See docs/release/foss.md.
#
# One family is let through: `com/google/android/play/core/`. Flutter's own
# engine names those classes in `PlayStoreDeferredComponentManager`, for
# deferred components, in every Flutter app; they are references to a library
# that is not in the APK, and the Gradle check is what proves it is not.
set -euo pipefail

apk="${1:?usage: check_apk.sh path/to/app.apk}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

unzip -q "$apk" 'classes*.dex' -d "$work"

found="$(
  for dex in "$work"/classes*.dex; do strings "$dex"; done \
    | grep -oE 'Lcom/google/(firebase|mlkit|android/gms|android/play|android/datatransport|android/odml)/[A-Za-z0-9_/$]+' \
    | grep -vE '^Lcom/google/android/play/core/' \
    | awk -F/ '{print $1"/"$2"/"$3"/"$4}' | sort | uniq -c || true
)"

if [ -n "$found" ]; then
  echo "The APK carries proprietary Google code:" >&2
  echo "$found" >&2
  exit 1
fi
echo "foss: no Google client classes in $(basename "$apk")"
