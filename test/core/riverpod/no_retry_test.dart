import 'dart:io';

import 'package:araguaney_app/core/riverpod/no_retry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a failed provider is not asked again by itself', () async {
    var calls = 0;
    final failing = FutureProvider<int>((ref) async {
      calls++;
      // An exception, not an `Error`: Riverpod never retries the latter.
      throw Exception('refused');
    });
    final container = ProviderContainer(retry: noRetry);
    addTearDown(container.dispose);
    final subscription = container.listen(failing, (_, _) {});
    addTearDown(subscription.close);

    await expectLater(container.read(failing.future), throwsException);
    // Longer than Riverpod's first automatic retry would wait.
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(calls, 1);
    expect(container.read(failing).hasError, isTrue);
  });

  test('every provider container is built with that policy', () {
    // Riverpod 3 retries by default. A container built without the policy —
    // the application's root, or a test's — would quietly ask a 403 again
    // and again, or leave a test with a pending timer.
    final offenders = <String>[];
    for (final dir in ['lib', 'test']) {
      for (final file in Directory(dir).listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        if (file.path.contains('/generated/')) continue;
        final source = file.readAsStringSync();
        final opening = RegExp(
          r'(?<!Uncontrolled)\b(ProviderContainer|ProviderScope)\(',
        );
        for (final match in opening.allMatches(source)) {
          final call = source.substring(
            match.start,
            (match.start + 200).clamp(0, source.length),
          );
          if (!call.contains('retry: noRetry')) {
            final line = source.substring(0, match.start).split('\n').length;
            offenders.add('${file.path}:$line');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
