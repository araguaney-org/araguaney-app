import 'package:araguaney_app/core/api/generated/models/operational_event_out.dart';
import 'package:araguaney_app/core/i18n/generated/app_localizations.dart';
import 'package:araguaney_app/core/ui/event_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  Future<void> pumpTimeline(
    WidgetTester tester,
    List<OperationalEventOut> events,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: EventTimeline(events: events, statusLabel: (status) => status),
        ),
      ),
    );
  }

  testWidgets('a step says who did it', (tester) async {
    // «¿Quién selló esta caja?» is asked by whoever is holding it (backend
    // request 11): the name, never the email.
    await pumpTimeline(tester, [
      OperationalEventOut.fromJson(
        qrEventJson(
          fromStatus: 'DRAFT',
          toStatus: 'SEALED',
          actorName: 'Luisa Pérez',
        ),
      ),
    ]);

    expect(find.textContaining('por Luisa Pérez'), findsOneWidget);
  });

  testWidgets('a step whose account is gone says nothing about who', (
    tester,
  ) async {
    await pumpTimeline(tester, [
      OperationalEventOut.fromJson(
        qrEventJson(fromStatus: 'DRAFT', toStatus: 'SEALED'),
      ),
    ]);

    expect(find.textContaining('por '), findsNothing);
  });
}
