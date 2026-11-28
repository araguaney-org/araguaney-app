import 'package:araguaney_app/core/api/api_providers.dart';
import 'package:araguaney_app/core/api/generated/rest_client.dart';
import 'package:araguaney_app/core/i18n/generated/app_localizations.dart';
import 'package:araguaney_app/core/riverpod/no_retry.dart';
import 'package:araguaney_app/features/email_failures/ui/email_failures_view.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fake_http_adapter.dart';

Map<String, Object?> failureJson({
  String id = 'f-1',
  String emailType = 'invitation',
  String eventType = 'bounced',
  String toEmail = 'rosa@manostachira.org',
  String? reason = 'Mailbox does not exist',
  String? resolvedAt,
}) => {
  'id': id,
  'email_type': emailType,
  'event_type': eventType,
  'to_email': toEmail,
  'reason': reason,
  'resend_email_id': 're_123',
  'entity_id': null,
  'entity_type': null,
  'occurred_at': '2026-11-27T10:00:00Z',
  'created_at': '2026-11-27T10:00:01Z',
  'resolved_at': resolvedAt,
};

void main() {
  late List<RequestOptions> sent;

  setUp(() => sent = []);

  Future<void> pumpFailures(
    WidgetTester tester, {
    List<Map<String, Object?>> failures = const [],
    FakeResponse? listResponse,
    FakeResponse? resendResponse,
  }) async {
    final adapter = FakeHttpAdapter((options) {
      sent.add(options);
      if (options.method == 'POST') {
        return resendResponse ??
            FakeResponse(200, failureJson(resolvedAt: '2026-11-28T10:00:00Z'));
      }
      return listResponse ?? FakeResponse(200, failures);
    });
    final container = ProviderContainer(
      retry: noRetry,
      overrides: [
        restClientProvider.overrideWithValue(RestClient(fakeDio(adapter))),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: EmailFailuresView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Iterable<RequestOptions> resends() => sent.where((r) => r.method == 'POST');

  testWidgets('says who did not get what, in words', (tester) async {
    await pumpFailures(tester, failures: [failureJson()]);

    expect(find.text('rosa@manostachira.org'), findsOneWidget);
    expect(find.text('Invitación'), findsOneWidget);
    expect(find.text('Rebotó'), findsOneWidget);
    // The provider's reason is evidence and is shown unedited.
    expect(find.text('Mailbox does not exist'), findsOneWidget);
    expect(find.text('Reenviar'), findsOneWidget);
  });

  testWidgets('a type this build does not know is shown by its key', (
    tester,
  ) async {
    await pumpFailures(
      tester,
      failures: [failureJson(emailType: 'weekly_digest', eventType: 'odd')],
    );

    expect(find.text('weekly_digest'), findsOneWidget);
    expect(find.text('odd'), findsOneWidget);
  });

  testWidgets('a resolved failure offers no resend', (tester) async {
    await pumpFailures(
      tester,
      failures: [failureJson(resolvedAt: '2026-11-28T09:00:00Z')],
    );

    expect(find.text('Reenviar'), findsNothing);
    expect(find.textContaining('Resuelto'), findsOneWidget);
  });

  testWidgets('resending an invitation warns about the password first', (
    tester,
  ) async {
    // The server issues a new temporary password; the old one stops working.
    await pumpFailures(tester, failures: [failureJson()]);

    await tester.tap(find.text('Reenviar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('otra contraseña temporal'), findsOneWidget);
    expect(resends(), isEmpty);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(resends(), isEmpty);
  });

  testWidgets('confirming resends that failure and reads the list again', (
    tester,
  ) async {
    await pumpFailures(tester, failures: [failureJson()]);
    final readsBefore = sent.where((r) => r.method == 'GET').length;

    await tester.tap(find.text('Reenviar'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Reenviar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(resends().single.path, '/v1/email-failures/f-1/resend');
    expect(find.text('Reenviado a rosa@manostachira.org.'), findsOneWidget);
    expect(
      sent.where((r) => r.method == 'GET').length,
      greaterThan(readsBefore),
    );
  });

  testWidgets('a type the server does not resend is explained', (tester) async {
    await pumpFailures(
      tester,
      failures: [failureJson(emailType: 'weekly_digest')],
      resendResponse: const FakeResponse(400, {
        'error': {
          'code': 'NOT_RESENDABLE',
          'message': "This email type can't be resent from here",
          'field': 'email_type',
        },
      }),
    );

    await tester.tap(find.text('Reenviar'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Reenviar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Este tipo de correo no se puede reenviar desde aquí.'),
      findsOneWidget,
    );
  });

  testWidgets('somebody who is not superadmin is told so', (tester) async {
    await pumpFailures(
      tester,
      listResponse: const FakeResponse(403, {
        'error': {'code': 'FORBIDDEN', 'message': 'Superadmin only'},
      }),
    );

    expect(find.textContaining('superadministración'), findsOneWidget);
  });

  testWidgets('an empty list says so', (tester) async {
    await pumpFailures(tester);

    expect(find.text('No hay correos sin entregar.'), findsOneWidget);
  });
}
