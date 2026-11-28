#!/usr/bin/env bash
# Turns a checkout of main into the `foss` variant: no Firebase and no Google
# ML Kit. Run it from the repository root, on a throwaway checkout; it edits
# files in place. See docs/release/foss.md.
#
# It swaps whole files rather than editing code, so it does not depend on how
# the rest of the application is written. Every step checks that it changed
# what it meant to change: a step that finds nothing to change fails the script
# instead of producing a `foss` build that quietly still carries Google's code.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
fail() { echo "foss: $*" >&2; exit 1; }

swap() { # swap <file in tool/foss> <file it replaces>
  [ -f "$2" ] || fail "$2 is gone; the variant no longer matches main"
  cp "$here/$1" "$2"
}

# 1. Notifications: no Firebase.
perl -0pi -e 's/^  firebase_core:.*\n//m; s/^  firebase_messaging:.*\n//m' pubspec.yaml
[ -f lib/core/push/fcm_push_service.dart ] \
  || fail "lib/core/push/fcm_push_service.dart is gone; the variant no longer matches main"
rm lib/core/push/fcm_push_service.dart
swap push_engine.dart lib/core/push/push_engine.dart

# 2. Scanning: zxing-cpp instead of Google ML Kit.
perl -0pi -e 's/^  mobile_scanner:.*$/  flutter_zxing: 4.0.0/m' pubspec.yaml
swap scanner_engine.dart lib/features/scanning/ui/scanner_engine.dart
swap scanner_engine_test.dart test/features/scanning/scanner_engine_test.dart

if grep -qE '^  (firebase_core|firebase_messaging|mobile_scanner):' pubspec.yaml; then
  fail "pubspec.yaml still declares a Google dependency"
fi
grep -q '^  flutter_zxing:' pubspec.yaml || fail "flutter_zxing was not added"
if grep -rqE "package:(mobile_scanner|firebase_[a-z_]+)/" lib test --include='*.dart'; then
  fail "lib/ or test/ still imports mobile_scanner or firebase"
fi

echo "foss: applied"
