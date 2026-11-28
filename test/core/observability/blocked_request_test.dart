import 'package:araguaney_app/core/observability/blocked_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the path that is reported', () {
    test('ids, codes and tokens become placeholders', () {
      expect(pathTemplate('/v1/boxes/BX-AB12CD/label'), '/v1/boxes/:id/label');
      expect(
        pathTemplate('/v1/intakes/3f2b8c1e-9a4d-4e6f-8b2a-1c3d5e7f9a0b'),
        '/v1/intakes/:id',
      );
      expect(
        pathTemplate('/v1/auth/reset/abcdefghijklmnopqrstuvwxyz012345'),
        '/v1/auth/reset/:id',
      );
    });

    test('barcodes and letter-only codes are replaced too', () {
      // Each scan during a block would otherwise be its own Sentry issue,
      // carrying the barcode with it.
      expect(
        pathTemplate('/v1/catalog/barcode/7501234567890'),
        '/v1/catalog/barcode/:id',
      );
      expect(pathTemplate('/v1/donations/DN-ABCDEF'), '/v1/donations/:id');
      expect(pathTemplate('/v1/intakes'), '/v1/intakes');
    });

    test('the query string never leaves the phone', () {
      // It can carry a search for a donor's name.
      expect(
        pathTemplate('/v1/intakes/donors/search?q=Ana'),
        '/v1/intakes/donors/search',
      );
    });
  });

  group('how often it is reported', () {
    test('the same operation is reported once per run', () {
      final sent = <BlockedRequest>[];
      final reporter = BlockedRequestReporter(send: sent.add);

      for (var i = 0; i < 3; i++) {
        reporter.report(status: 403, method: 'post', path: '/v1/intakes');
      }
      reporter.report(status: 403, method: 'GET', path: '/v1/boxes/BX-AB12CD');
      reporter.report(status: 403, method: 'GET', path: '/v1/boxes/BX-ZZ99XX');

      expect(sent.map((b) => '${b.method} ${b.path}'), [
        'POST /v1/intakes',
        'GET /v1/boxes/:id',
      ]);
    });
  });
}
