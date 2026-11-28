import 'package:araguaney_app/core/api/api_providers.dart';
import 'package:araguaney_app/core/api/generated/rest_client.dart';
import 'package:araguaney_app/core/i18n/generated/app_localizations.dart';
import 'package:araguaney_app/core/platform/open_link.dart';
import 'package:araguaney_app/core/riverpod/no_retry.dart';
import 'package:araguaney_app/features/account/ui/profile_view.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fake_http_adapter.dart';

void main() {
  Map<String, Object?> profileJson() => {
    'id': 'u-1',
    'username': 'quien',
    'email': 'quien@sea.example',
    'full_name': 'Quien Sea',
    'center_id': 'c-1',
    'center_name': 'Centro Caracas',
    'center_role': 'coordinator',
    'avatar_url': null,
    'campaigns': <Object?>[],
  };

  Map<String, Object?> meJson({required bool totp, bool terms = false}) => {
    'id': 'u-1',
    'username': 'quien',
    'email': 'quien@sea.example',
    'full_name': 'Quien Sea',
    'role': 'user',
    'is_active': true,
    'must_accept_terms': terms,
    'current_terms_version': '1.3',
    'totp_enabled': totp,
    'avatar_url': null,
    'center_id': 'c-1',
    'center_role': 'coordinator',
    'country_code': null,
  };

  /// Mounts the profile and answers `/me` and `/me/profile`. Anything else —
  /// the acceptance — goes to [onOther]. Returns the adapter and the links
  /// opened, so a test can check what was sent and where it led.
  Future<({FakeHttpAdapter http, List<String> opened})> pumpProfile(
    WidgetTester tester, {
    required bool totp,
    bool terms = false,
    FakeResponse Function(RequestOptions options)? onOther,
  }) async {
    final http = FakeHttpAdapter((options) {
      if (options.path.endsWith('/profile')) {
        return FakeResponse(200, profileJson());
      }
      if (options.path.endsWith('/me')) {
        return FakeResponse(200, meJson(totp: totp, terms: terms));
      }
      return onOther?.call(options) ?? const FakeResponse(404, null);
    });
    final opened = <String>[];
    final container = ProviderContainer(
      retry: noRetry,
      overrides: [
        restClientProvider.overrideWithValue(RestClient(fakeDio(http))),
        openLinkProvider.overrideWithValue((
          url, {
          target = LinkTarget.systemApp,
        }) async {
          opened.add(url);
          return true;
        }),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProfileView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (http: http, opened: opened);
  }

  /// The tile sits below the fold of the default 800×600 test screen, so the
  /// screen is made as tall as a phone's.
  Future<void> openTerms(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Términos pendientes de aceptar'));
    await tester.pumpAndSettle();
  }

  int meReads(FakeHttpAdapter http) =>
      http.requests.where((r) => r.path.endsWith('/me')).length;

  Iterable<RequestOptions> acceptances(FakeHttpAdapter http) =>
      http.requests.where((r) => r.path.endsWith('/accept-terms'));

  testWidgets('it says who you are, with the centre named', (tester) async {
    await pumpProfile(tester, totp: false);

    expect(find.text('Quien Sea'), findsOneWidget);
    expect(find.text('quien@sea.example'), findsOneWidget);
    expect(find.text('Centro Caracas'), findsOneWidget);
    // The role reads in Spanish, not as the server's key.
    expect(find.text('Coordinación'), findsOneWidget);
    expect(find.text('coordinator'), findsNothing);
  });

  testWidgets('with no second factor it says what that means', (tester) async {
    // It is not a setting that is off: it is an account protected by its
    // password alone, and saying it that way is the difference between a switch
    // and a warning.
    await pumpProfile(tester, totp: false);

    expect(
      find.textContaining('tu contraseña es lo único que protege'),
      findsOneWidget,
    );
  });

  testWidgets('with the second factor on it says so', (tester) async {
    await pumpProfile(tester, totp: true);

    expect(find.textContaining('Activada'), findsOneWidget);
  });

  testWidgets('changing the password is offered before it is demanded', (
    tester,
  ) async {
    await pumpProfile(tester, totp: false);

    expect(find.textContaining('no solo cuando toca'), findsOneWidget);
  });

  testWidgets('pending terms are offered, never interposed', (tester) async {
    // The server does not block over them, so neither does the application.
    await pumpProfile(tester, totp: false, terms: true);

    expect(find.text('Términos pendientes de aceptar'), findsOneWidget);
  });

  testWidgets('with terms already accepted nothing is said about them', (
    tester,
  ) async {
    await pumpProfile(tester, totp: false);

    expect(find.text('Términos pendientes de aceptar'), findsNothing);
  });

  testWidgets('the terms are shown before anything is accepted', (
    tester,
  ) async {
    final (:http, :opened) = await pumpProfile(
      tester,
      totp: false,
      terms: true,
    );

    await openTerms(tester);

    expect(acceptances(http), isEmpty);
    // What gets recorded is named, so it can be matched to what was read.
    expect(find.text('Versión 1.3'), findsOneWidget);
    await tester.tap(find.text('Términos y Condiciones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aviso de privacidad'));
    await tester.pumpAndSettle();
    expect(opened, hasLength(2));
    expect(opened[0], endsWith('/terminos'));
    expect(opened[1], endsWith('/aviso-de-privacidad'));
  });

  testWidgets('declining leaves the terms pending and sends nothing', (
    tester,
  ) async {
    final (:http, opened: _) = await pumpProfile(
      tester,
      totp: false,
      terms: true,
    );

    await openTerms(tester);
    await tester.tap(find.text('Ahora no'));
    await tester.pumpAndSettle();

    expect(acceptances(http), isEmpty);
  });

  testWidgets('accepting sends the version the server published', (
    tester,
  ) async {
    // Never a version written in the application: the server's own is the only
    // one it will take.
    final (:http, opened: _) = await pumpProfile(
      tester,
      totp: false,
      terms: true,
      onOther: (_) => const FakeResponse(200, {
        'accepted_terms_version': '1.3',
        'must_accept_terms': false,
        'current_terms_version': '1.3',
      }),
    );
    final readsBefore = meReads(http);

    await openTerms(tester);
    await tester.tap(find.text('Los leí y los acepto'));
    await tester.pumpAndSettle();

    expect(acceptances(http).single.data, {'version': '1.3'});
    expect(
      find.text('Listo, aceptaste los términos vigentes.'),
      findsOneWidget,
    );
    expect(meReads(http), greaterThan(readsBefore));
  });

  testWidgets('a version mismatch is explained and the account read again', (
    tester,
  ) async {
    final (:http, opened: _) = await pumpProfile(
      tester,
      totp: false,
      terms: true,
      onOther: (_) => const FakeResponse(409, {
        'error': {
          'code': 'TERMS_VERSION_MISMATCH',
          'message':
              'Los documentos legales se actualizaron. Recarga la '
              'página e intenta de nuevo.',
          'field': null,
        },
      }),
    );
    final readsBefore = meReads(http);

    await openTerms(tester);
    await tester.tap(find.text('Los leí y los acepto'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Los términos se actualizaron'), findsOneWidget);
    expect(find.textContaining('Recarga la página'), findsNothing);
    expect(meReads(http), greaterThan(readsBefore));
  });

  testWidgets('a server failure keeps the profile on screen', (tester) async {
    // Only a version mismatch is worth reading the account again; anything
    // else would fail the same way and replace the profile with an error.
    final (:http, opened: _) = await pumpProfile(
      tester,
      totp: false,
      terms: true,
      onOther: (_) => const FakeResponse(503, {
        'error': {'code': 'UNAVAILABLE', 'message': 'down', 'field': null},
      }),
    );
    final readsBefore = meReads(http);

    await openTerms(tester);
    await tester.tap(find.text('Los leí y los acepto'));
    await tester.pumpAndSettle();

    expect(meReads(http), readsBefore);
    expect(find.text('Quien Sea'), findsOneWidget);
    expect(find.text('Términos pendientes de aceptar'), findsOneWidget);
  });
}
