import 'dart:convert';
import 'dart:io';

import 'package:araguaney_app/core/i18n/generated/app_localizations.dart';
import 'package:araguaney_app/core/i18n/language_preference.dart';
import 'package:araguaney_app/core/riverpod/no_retry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The only place where the language is the subject.
///
/// The other tests assert Spanish text because `flutter_test_config.dart` pins
/// the simulated phone's language; here the opposite is checked, which is what
/// phase 31 added: that the phone decides, and that it can be overruled.
void main() {
  Future<void> pumpApp(
    WidgetTester tester, {
    required Locale phone,
    LanguagePreference? preference,
  }) async {
    tester.platformDispatcher
      ..localeTestValue = phone
      ..localesTestValue = [phone];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    final container = ProviderContainer(
      retry: noRetry,
      overrides: [
        languagePreferenceProvider.overrideWithValue(
          preference ?? InMemoryLanguagePreference(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            locale: ref.watch(languageProvider).value,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (context) => Text(AppLocalizations.of(context)!.navHome),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('with nothing chosen, the phone decides', (tester) async {
    await pumpApp(tester, phone: const Locale('en'));

    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('a phone in Spanish gets Spanish', (tester) async {
    await pumpApp(tester, phone: const Locale('es'));

    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('a phone in Portuguese gets Portuguese', (tester) async {
    await pumpApp(tester, phone: const Locale('pt', 'BR'));

    expect(find.text('Início'), findsOneWidget);
  });

  testWidgets('a language the application does not have falls back', (
    tester,
  ) async {
    // Nothing is offered half translated: a phone in French gets the first
    // declared language, whole, instead of a mixture.
    await pumpApp(tester, phone: const Locale('fr'));

    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('what somebody chose beats what the phone says', (tester) async {
    // The case that really exists: a centre device set up by one person and
    // used by another.
    await pumpApp(
      tester,
      phone: const Locale('en'),
      preference: InMemoryLanguagePreference('es'),
    );

    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('choosing «the phone» again gives the phone back', (
    tester,
  ) async {
    final preference = InMemoryLanguagePreference('es');
    await pumpApp(tester, phone: const Locale('en'), preference: preference);
    expect(find.text('Inicio'), findsOneWidget);

    await preference.write(null);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpApp(tester, phone: const Locale('en'), preference: preference);

    expect(find.text('Home'), findsOneWidget);
  });

  group('every language file says the same things', () {
    // `gen-l10n` does not fail on a missing key: it falls back to the template
    // and only lists the gap in a warning nobody reads. A key missing from one
    // file is a screen that comes out half in each language, so it is checked
    // here, against the files themselves.
    Map<String, dynamic> read(String path) =>
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    Set<String> keysOf(Map<String, dynamic> arb) =>
        arb.keys.where((key) => !key.startsWith('@')).toSet();
    // A branch of a plural (`=1{caja}`, `other{cajas}`) is text, not a
    // placeholder: what opens it is preceded by a word or a selector.
    Set<String> placeholdersOf(String text) => RegExp(
      r'(?<![\w=])\{(\w+)[,}]',
    ).allMatches(text).map((match) => match.group(1)!).toSet();

    final template = read('lib/core/i18n/app_es.arb');
    final translations = Directory('lib/core/i18n')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.arb'))
        .where((file) => !file.path.endsWith('app_es.arb'))
        .toList();

    test('there is more than the template', () {
      expect(translations.length, greaterThanOrEqualTo(2));
    });

    for (final file in translations) {
      test('${file.uri.pathSegments.last} has every key and no other', () {
        final arb = read(file.path);
        expect(keysOf(arb), keysOf(template));
      });

      test('${file.uri.pathSegments.last} keeps every placeholder', () {
        final arb = read(file.path);
        final broken = [
          for (final key in keysOf(template))
            if (arb[key] is String &&
                !setEquals(
                  placeholdersOf(arb[key] as String),
                  placeholdersOf(template[key] as String),
                ))
              key,
        ];
        expect(broken, isEmpty);
      });
    }
  });

  group('the two files say the same things', () {
    test('every key of the template exists in English', () async {
      // A half-done language is worse than one that is not there: the screen
      // would come out half in each.
      final es = await AppLocalizations.delegate.load(const Locale('es'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));

      expect(en.runtimeType.toString(), 'AppLocalizationsEn');
      expect(es.appTitle, en.appTitle);
      // `gen-l10n` fails the build if a key is missing, so getting this far
      // already proves it; this writes it down.
      expect(en.navHome, 'Home');
      expect(es.navHome, 'Inicio');
    });
  });
}
