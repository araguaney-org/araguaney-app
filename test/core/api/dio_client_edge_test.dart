import 'package:araguaney_app/core/api/api_failure.dart';
import 'package:araguaney_app/core/api/dio_client.dart';
import 'package:araguaney_app/core/observability/blocked_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  Future<(Object?, List<BlockedRequest>)> call(FakeResponse response) async {
    final sent = <BlockedRequest>[];
    final dio = DioClient.create(
      appVersion: '1.3.0',
      blockedRequests: BlockedRequestReporter(send: sent.add),
    )..httpClientAdapter = FakeHttpAdapter((_) => response);
    try {
      await dio.post<Object?>('/v1/intakes/BX-AB12CD');
      return (null, sent);
    } on DioException catch (error) {
      return (error.error, sent);
    }
  }

  test('a block at the edge is translated and reported', () async {
    final (failure, sent) = await call(
      const FakeResponse.html(403, '<html>Cloudflare</html>'),
    );

    expect(failure, isA<EdgeBlockedFailure>());
    expect(sent.single.method, 'POST');
    expect(sent.single.path, '/v1/intakes/:code');
    expect(sent.single.status, 403);
  });

  test('a permission refusal from the API is not reported', () async {
    final (failure, sent) = await call(
      const FakeResponse(403, {
        'error': {'code': 'FORBIDDEN', 'message': 'No'},
      }),
    );

    expect(failure, isA<ForbiddenFailure>());
    expect(sent, isEmpty);
  });
}
