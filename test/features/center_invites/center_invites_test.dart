import 'dart:convert';

import 'package:araguaney_app/core/api/api_providers.dart';
import 'package:araguaney_app/core/api/generated/rest_client.dart';
import 'package:araguaney_app/core/auth/auth_providers.dart';
import 'package:araguaney_app/core/center/center_providers.dart';
import 'package:araguaney_app/core/i18n/generated/app_localizations.dart';
import 'package:araguaney_app/core/platform/share_text.dart';
import 'package:araguaney_app/core/riverpod/no_retry.dart';
import 'package:araguaney_app/features/center_invites/data/center_invites_providers.dart';
import 'package:araguaney_app/features/center_invites/ui/center_invites_view.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../support/fake_api.dart';
import '../../support/fake_http_adapter.dart';

const joinUrl = 'https://www.araguaney.org/unirse?t=tok';

Map<String, Object?> inviteJson({
  String id = 'i-1',
  String? label = 'Cartel de la entrada',
  String status = 'ACTIVE',
  int useCount = 3,
  int? maxUses,
  bool requiresApproval = true,
}) => {
  'id': id,
  'center_id': 'c-1',
  'label': label,
  'requires_approval': requiresApproval,
  // Only a link without approval expires; the server refuses the other way.
  'expires_at': requiresApproval ? null : '2026-12-28T00:00:00Z',
  'max_uses': maxUses,
  'use_count': useCount,
  'revoked_at': status == 'REVOKED' ? '2026-11-28T00:00:00Z' : null,
  'created_at': '2026-11-28T00:00:00Z',
  'status': status,
};

Map<String, Object?> requestJson({
  String id = 'r-1',
  String fullName = 'Luisa Pérez',
}) => {
  'id': id,
  'center_id': 'c-1',
  'invite_id': 'i-1',
  'full_name': fullName,
  'email': 'luisa@example.org',
  'status': 'PENDING_REVIEW',
  'email_verified_at': '2026-11-28T00:00:00Z',
  'created_at': '2026-11-28T00:00:00Z',
};

void main() {
  late List<RequestOptions> sent;
  late List<String> shared;

  setUp(() {
    sent = [];
    shared = [];
  });

  Future<ProviderContainer> pumpInvites(
    WidgetTester tester, {
    List<Map<String, Object?>> invites = const [],
    List<Map<String, Object?>> requests = const [],
    FakeResponse? actionResponse,
  }) async {
    final adapter = FakeHttpAdapter((options) {
      sent.add(options);
      final path = options.path;
      if (options.method == 'POST') {
        if (actionResponse != null) return actionResponse;
        if (path.endsWith('/invites')) {
          return FakeResponse(201, {
            ...inviteJson(id: 'i-new', useCount: 0),
            'token': 'tok',
            'join_url': joinUrl,
            'center_name': 'Centro Chacao',
          });
        }
        if (path.endsWith('/revoke')) {
          return FakeResponse(200, inviteJson(status: 'REVOKED'));
        }
        if (path.endsWith('/reactivate')) {
          return FakeResponse(200, inviteJson());
        }
        return FakeResponse(200, requestJson());
      }
      if (path.endsWith('/join-requests')) return FakeResponse(200, requests);
      return FakeResponse(200, invites);
    });

    final container = ProviderContainer(
      retry: noRetry,
      overrides: [
        restClientProvider.overrideWithValue(RestClient(fakeDio(adapter))),
        actingCenterIdProvider.overrideWithValue('c-1'),
        isCenterCoordinatorProvider.overrideWithValue(true),
        shareTextProvider.overrideWithValue(
          (text, {subject}) async => shared.add(text),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CenterInvitesView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Iterable<RequestOptions> posts() => sent.where((r) => r.method == 'POST');

  group('who can reach it', () {
    ProviderContainer containerFor({
      required String? center,
      bool coordinates = false,
    }) {
      final container = ProviderContainer(
        retry: noRetry,
        overrides: [
          actingCenterIdProvider.overrideWithValue(center),
          isCenterCoordinatorProvider.overrideWithValue(coordinates),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('coordination of a centre can', () {
      final container = containerFor(center: 'c-1', coordinates: true);
      expect(container.read(canManageInvitesProvider), isTrue);
    });

    test('a volunteer cannot', () {
      final container = containerFor(center: 'c-1');
      expect(container.read(canManageInvitesProvider), isFalse);
    });

    test('nobody can without a centre to act on', () {
      final container = containerFor(center: null, coordinates: true);
      expect(container.read(canManageInvitesProvider), isFalse);
    });
  });

  testWidgets('the people waiting come before the links', (tester) async {
    await pumpInvites(
      tester,
      invites: [inviteJson()],
      requests: [requestJson()],
    );

    final person = tester.getTopLeft(find.text('Luisa Pérez'));
    final link = tester.getTopLeft(find.text('Cartel de la entrada'));
    expect(person.dy, lessThan(link.dy));
    expect(find.textContaining('luisa@example.org'), findsOneWidget);
  });

  testWidgets('approving answers the request and says who joined', (
    tester,
  ) async {
    await pumpInvites(tester, requests: [requestJson()]);

    await tester.tap(find.text('Aprobar'));
    await tester.pumpAndSettle();

    expect(
      posts().single.path,
      endsWith('/v1/centers/c-1/join-requests/r-1/approve'),
    );
    expect(find.text('Luisa Pérez ya es parte del centro.'), findsOneWidget);
  });

  testWidgets('rejecting asks first, and cancelling sends nothing', (
    tester,
  ) async {
    await pumpInvites(tester, requests: [requestJson()]);

    await tester.tap(find.text('Rechazar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Rechazar a Luisa Pérez?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(posts(), isEmpty);
  });

  testWidgets('a link says its state, its uses and whether it is approved', (
    tester,
  ) async {
    await pumpInvites(
      tester,
      invites: [
        inviteJson(),
        inviteJson(
          id: 'i-2',
          label: null,
          status: 'EXHAUSTED',
          useCount: 10,
          maxUses: 10,
          requiresApproval: false,
        ),
      ],
    );

    expect(
      find.text('Activo · Usado 3 veces · Se aprueba a cada persona'),
      findsOneWidget,
    );
    expect(find.text('Link sin nombre'), findsOneWidget);
    expect(
      find.text('Agotado · 10 de 10 usos · Entra directo'),
      findsOneWidget,
    );
    // Only a working link can be deactivated.
    expect(find.text('Desactivar'), findsOneWidget);
  });

  testWidgets('deactivating a link asks first, then stops it', (tester) async {
    await pumpInvites(tester, invites: [inviteJson()]);

    await tester.tap(find.text('Desactivar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Desactivar este link?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Desactivar'));
    await tester.pumpAndSettle();

    expect(posts().single.path, endsWith('/v1/centers/c-1/invites/i-1/revoke'));
    expect(find.text('Link desactivado.'), findsOneWidget);
  });

  testWidgets('a deactivated link can be turned back on, same code', (
    tester,
  ) async {
    await pumpInvites(tester, invites: [inviteJson(status: 'REVOKED')]);

    expect(find.textContaining('Desactivado'), findsOneWidget);
    await tester.tap(find.text('Reactivar'));
    await tester.pumpAndSettle();

    expect(
      posts().single.path,
      endsWith('/v1/centers/c-1/invites/i-1/reactivate'),
    );
    expect(find.textContaining('el mismo código'), findsOneWidget);
  });

  testWidgets('reactivating what a higher rank deactivated says why not', (
    tester,
  ) async {
    // The list cannot tell who deactivated a link, so the button is offered
    // and the refusal is where it is said.
    await pumpInvites(
      tester,
      invites: [inviteJson(status: 'REVOKED')],
      actionResponse: FakeResponse(403, {
        'error': {'code': 'DECIDED_BY_HIGHER_ROLE', 'message': 'Forbidden'},
      }),
    );

    await tester.tap(find.text('Reactivar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('rol superior'), findsOneWidget);
  });

  testWidgets('a link without approval says when it expires', (tester) async {
    await pumpInvites(
      tester,
      invites: [
        inviteJson(requiresApproval: false),
        inviteJson(id: 'i-2', label: 'Puerta'),
      ],
    );

    expect(find.textContaining('Vence el'), findsOneWidget);
  });

  testWidgets('a new link asks no duration and approves by default', (
    tester,
  ) async {
    await pumpInvites(tester);

    await tester.tap(find.text('Nuevo link'));
    await tester.pumpAndSettle();
    // Two fields, name and use limit: no duration is asked for.
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.tap(find.text('Crear link'));
    await tester.pumpAndSettle();

    final body = jsonDecode(jsonEncode(posts().single.data)) as Map;
    expect(posts().single.path, endsWith('/v1/centers/c-1/invites'));
    expect(body['requires_approval'], isTrue);
    expect(body['max_uses'], isNull);
    // Sent as null on purpose: leaving it out means the server's thirty days.
    expect(body.containsKey('expires_in_days'), isTrue);
    expect(body['expires_in_days'], isNull);
  });

  testWidgets('a link without approval is made to expire', (tester) async {
    // The server refuses an open-ended link that lets people in unseen.
    await pumpInvites(tester);

    await tester.tap(find.text('Nuevo link'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crear link'));
    await tester.pumpAndSettle();

    final body = jsonDecode(jsonEncode(posts().single.data)) as Map;
    expect(body['requires_approval'], isFalse);
    expect(body['expires_in_days'], 30);
  });

  testWidgets('the new link is shown once, as a QR, and can be shared', (
    tester,
  ) async {
    await pumpInvites(tester);

    await tester.tap(find.text('Nuevo link'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crear link'));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(joinUrl), findsOneWidget);
    expect(find.textContaining('no se puede volver a mostrar'), findsOneWidget);

    await tester.tap(find.text('Compartir'));
    await tester.pumpAndSettle();
    expect(shared.single, 'Únete a Centro Chacao en Araguaney: $joinUrl');
  });

  testWidgets('a use limit outside the server bounds is not sent', (
    tester,
  ) async {
    await pumpInvites(tester);

    await tester.tap(find.text('Nuevo link'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Límite de usos (opcional)'),
      '0',
    );
    await tester.tap(find.text('Crear link'));
    await tester.pumpAndSettle();

    expect(find.text('Escribe un número entre 1 y 10000.'), findsOneWidget);
    expect(posts(), isEmpty);
  });

  testWidgets('a request answered elsewhere says so in words', (tester) async {
    await pumpInvites(
      tester,
      requests: [requestJson()],
      actionResponse: FakeResponse(404, {
        'error': {'code': 'JOIN_REQUEST_NOT_FOUND', 'message': 'Not found'},
      }),
    );

    await tester.tap(find.text('Aprobar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Esa solicitud ya no existe: alguien más pudo responderla.'),
      findsOneWidget,
    );
  });

  testWidgets('a refused link says why and shows no QR', (tester) async {
    await pumpInvites(
      tester,
      actionResponse: FakeResponse(400, {
        'error': {
          'code': 'EXPIRY_REQUIRED',
          'message': 'Expiry required',
          'field': 'expires_in_days',
        },
      }),
    );

    await tester.tap(find.text('Nuevo link'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crear link'));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsNothing);
    expect(
      find.text('Un link sin aprobación tiene que vencer.'),
      findsOneWidget,
    );
  });
}
