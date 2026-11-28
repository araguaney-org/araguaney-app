import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The `foss` variant swaps two files: `scanner_engine.dart` and
// `push_engine.dart` (which builds `fcm_push_service.dart`). That only removes
// Google's code if nothing else imports it. This runs with every pull request,
// where the `foss` workflow, which builds an APK, runs only when its own files
// change — so a stray import is caught here, next to the change that made it.
void main() {
  test('only the engine files import Google packages', () {
    const allowed = {
      'lib/features/scanning/ui/scanner_engine.dart': 'mobile_scanner',
      'lib/core/push/fcm_push_service.dart': 'firebase',
    };
    final google = RegExp(r"import 'package:(mobile_scanner|firebase_\w+)/");
    final offenders = <String>[];

    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = file.path.replaceAll(r'\', '/');
      for (final match in google.allMatches(file.readAsStringSync())) {
        final package = match.group(1)!;
        final permitted = allowed[path];
        if (permitted == null || !package.startsWith(permitted)) {
          offenders.add('$path imports $package');
        }
      }
    }

    expect(offenders, isEmpty);
  });
}
