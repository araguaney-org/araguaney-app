import 'package:araguaney_app/core/api/api_providers.dart';
import 'package:araguaney_app/core/api/generated/clients/risk_reviews_api.dart';
import 'package:araguaney_app/core/api/generated/rest_client.dart';
import 'package:araguaney_app/core/auth/auth_providers.dart';
import 'package:araguaney_app/core/i18n/generated/app_localizations.dart';
import 'package:araguaney_app/core/riverpod/no_retry.dart';
import 'package:araguaney_app/features/risk_reviews/data/risk_reviews_repository.dart';
import 'package:araguaney_app/features/risk_reviews/ui/risk_reviews_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/fixtures.dart';
import '../../support/l10n.dart';

void main() {
  group('the repository', () {
    RiskReviewsRepository repositoryOn(FakeHttpAdapter adapter) =>
        RiskReviewsRepository(RiskReviewsApi(fakeDio(adapter)));

    test('resolving sends the decision and the note', () async {
      final adapter = FakeHttpAdapter(
        (_) => FakeResponse(200, riskReviewJson()),
      );

      final outcome = await repositoryOn(adapter).resolve(
        reviewId: 'rr-1',
        resolution: RiskResolution.approve,
        note: 'Se verificó con el donante',
      );

      expect(outcome, isA<ReviewResolved>());
      expect(adapter.requests.single.path, '/v1/risk-reviews/rr-1/resolve');
      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(body['resolution'], 'APPROVED');
      expect(body['note'], 'Se verificó con el donante');
    });

    test('a note is optional', () async {
      final adapter = FakeHttpAdapter(
        (_) => FakeResponse(200, riskReviewJson()),
      );

      await repositoryOn(
        adapter,
      ).resolve(reviewId: 'rr-1', resolution: RiskResolution.reject);

      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(body['note'], isNull);
    });

    test('one already resolved elsewhere says exactly that', () async {
      // Somebody having closed it from the panel while this screen was open is
      // the normal case, not an oddity.
      final adapter = FakeHttpAdapter(
        (_) => FakeResponse(409, {
          'error': {
            'code': 'ALREADY_RESOLVED',
            'message': 'Esta revisión ya fue resuelta',
          },
        }),
      );

      final outcome = await repositoryOn(
        adapter,
      ).resolve(reviewId: 'rr-1', resolution: RiskResolution.approve);

      expect(
        (outcome as ResolveRefused).failure.operatorMessage(await spanish()),
        'Esta revisión ya fue resuelta',
      );
    });
  });

  group('the screen', () {
    Future<FakeHttpAdapter> pumpReviews(
      WidgetTester tester, {
      required bool canResolve,
      List<Map<String, Object?>>? reviews,
    }) async {
      final adapter = FakeHttpAdapter((options) {
        if (options.path.endsWith('/resolve')) {
          return FakeResponse(200, riskReviewJson());
        }
        if (options.path.startsWith('/v1/intakes/')) {
          return FakeResponse(200, intakeJson());
        }
        return FakeResponse(
          200,
          reviews ??
              [
                riskReviewJson(
                  id: 'rr-1',
                  reason: 'Volumen inusual para una donación anónima',
                ),
              ],
        );
      });

      final container = ProviderContainer(
        retry: noRetry,
        overrides: [
          restClientProvider.overrideWithValue(RestClient(fakeDio(adapter))),
          isCenterCoordinatorProvider.overrideWithValue(canResolve),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RiskReviewsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('coordination can close a review, with the reason in view', (
      tester,
    ) async {
      final adapter = await pumpReviews(tester, canResolve: true);

      await tester.tap(find.text('Aprobar o rechazar'));
      await tester.pumpAndSettle();

      // The reason stays in front while it is being decided.
      expect(
        find.textContaining('Volumen inusual para una donación anónima'),
        findsWidgets,
      );

      await tester.enterText(find.byType(TextField), 'Se verificó');
      await tester.tap(find.widgetWithText(FilledButton, 'Aprobar'));
      await tester.pumpAndSettle();

      final resolve = adapter.requests.firstWhere(
        (r) => r.path.endsWith('/resolve'),
      );
      final body = resolve.data as Map<String, dynamic>;
      expect(body['resolution'], 'APPROVED');
      expect(body['note'], 'Se verificó');
    });

    testWidgets('rejecting is offered with the same weight as approving', (
      tester,
    ) async {
      // Hiding it behind one more step would make the hard decision the
      // awkward one.
      await pumpReviews(tester, canResolve: true);

      await tester.tap(find.text('Aprobar o rechazar'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(OutlinedButton, 'Rechazar'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Aprobar'), findsOneWidget);
    });

    testWidgets('a review opens the capture it is about', (tester) async {
      // The notice lands here because the reason is here; the capture is one
      // tap away rather than a search through the history.
      final adapter = await pumpReviews(tester, canResolve: false);

      await tester.tap(find.text('Ver la captura'));
      await tester.pumpAndSettle();

      expect(adapter.requests.last.path, startsWith('/v1/intakes/'));
      expect(find.text('BX-0001'), findsOneWidget);
    });

    testWidgets('a volunteer reads the reason but cannot close it', (
      tester,
    ) async {
      await pumpReviews(tester, canResolve: false);

      expect(
        find.textContaining('Volumen inusual para una donación anónima'),
        findsOneWidget,
      );
      expect(find.text('Aprobar o rechazar'), findsNothing);
    });

    testWidgets('resolved ones drop below, under their own heading', (
      tester,
    ) async {
      // They stay readable — knowing that something was approved, and with what
      // note, is half the value of having flagged it — and they stop competing
      // with what is still waiting for a decision.
      await pumpReviews(
        tester,
        canResolve: true,
        reviews: [
          riskReviewJson(id: 'rr-1', status: 'APPROVED'),
          riskReviewJson(id: 'rr-2'),
        ],
      );

      expect(find.text('Ya resueltas'), findsOneWidget);
      expect(find.text('Aprobada'), findsOneWidget);
      // Only the pending one offers a decision.
      expect(find.text('Aprobar o rechazar'), findsOneWidget);
    });

    testWidgets('with nothing pending it says what this screen is for', (
      tester,
    ) async {
      await pumpReviews(
        tester,
        canResolve: true,
        reviews: const <Map<String, Object?>>[],
      );

      expect(
        find.textContaining('el servidor marcó para que alguien las mire'),
        findsOneWidget,
      );
    });
  });
}
