#!/usr/bin/env bash
# Turns a checkout of main into the `foss` variant: no Firebase and no Google
# ML Kit. Run it from the repository root, on a throwaway checkout; it edits
# files in place. See docs/release/foss.md.
#
# Every step checks that it changed what it meant to change. A step that finds
# nothing to change fails the script instead of producing a `foss` build that
# quietly still carries Google's code.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
fail() { echo "foss: $*" >&2; exit 1; }

# 1. Notifications: drop Firebase and the only file that imports it.
perl -0pi -e 's/^  firebase_core:.*\n//m; s/^  firebase_messaging:.*\n//m' pubspec.yaml
rm -f lib/core/push/fcm_push_service.dart
perl -0pi -e "s/import 'fcm_push_service.dart';\n//; s/  if \(!AppConfig.pushEnabled\) return const NoopPushService\(\);\n  return FcmPushService\(\);/  return const NoopPushService();/" \
  lib/core/push/push_providers.dart
if grep -q 'FcmPushService' lib/core/push/push_providers.dart; then
  fail "push_providers.dart still uses FcmPushService"
fi

# 2. Scanning: zxing-cpp instead of Google ML Kit.
perl -0pi -e 's/^  mobile_scanner:.*$/  flutter_zxing: 4.0.0/m' pubspec.yaml
cp "$here/scanner_engine.dart" lib/features/scanning/ui/scanner_engine.dart

if grep -qE '^  (firebase_core|firebase_messaging|mobile_scanner):' pubspec.yaml; then
  fail "pubspec.yaml still declares a Google dependency"
fi
grep -q '^  flutter_zxing:' pubspec.yaml || fail "flutter_zxing was not added"
if grep -rqE "package:(mobile_scanner|firebase_[a-z_]+)/" lib --include='*.dart'; then
  fail "lib/ still imports mobile_scanner or firebase"
fi

echo "foss: applied"
