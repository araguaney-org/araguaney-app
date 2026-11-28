import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A fake HTTP adapter for testing interceptors without a network.
///
/// It is preferred over a double of the whole `Dio` because it leaves the real
/// interceptor chain intact: what is tested is dio's behaviour with our code
/// inside it, not an imitation of dio.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  /// Receives the request and decides what to answer with.
  final FakeResponse Function(RequestOptions options) handler;

  /// Every request that went through, in order.
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = handler(options);
    if (response.delay case final delay?) {
      await Future<void>.delayed(delay);
    }
    // Only a non-JSON type sends the body as it is; a JSON variant such as
    // `application/problem+json` is still encoded.
    final raw = !(response.contentType ?? 'json').contains('json');
    return ResponseBody.fromString(
      raw ? '${response.body}' : jsonEncode(response.body),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [
          response.contentType ?? Headers.jsonContentType,
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeResponse {
  const FakeResponse(
    this.statusCode,
    this.body, {
    this.delay,
    this.contentType,
  });

  /// A page from something in front of the API rather than the API itself.
  /// Cloudflare's block page is the case that needs it.
  const FakeResponse.html(this.statusCode, String page)
    : body = page,
      delay = null,
      contentType = 'text/html; charset=UTF-8';

  final int statusCode;
  final Object? body;

  /// Overrides the JSON content type. A non-JSON type sends [body] as it is.
  final String? contentType;

  /// Allows concurrent requests to overlap in the single-renewal tests.
  final Duration? delay;
}
