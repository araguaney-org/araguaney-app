import 'package:sentry_flutter/sentry_flutter.dart';

/// Reports when a real session runs into Cloudflare instead of the API.
///
/// Cloudflare's own dashboards count blocks, but they cannot tell somebody
/// probing for `.env` from a volunteer capturing a donation. A report that
/// comes from the application can: a signed-in phone sent it. It is the same
/// signal the web sends from `blocked-request.ts`, so both clients land in the
/// same place in Sentry.
///
/// Only edge blocks are reported. A 403 from the API is an ordinary permission
/// refusal, and a 429 from the API is its own rate limit doing its job.
class BlockedRequestReporter {
  BlockedRequestReporter({void Function(BlockedRequest block)? send})
    : _send = send ?? _sendToSentry;

  final void Function(BlockedRequest block) _send;

  /// One report per operation and run: a retry, or a queue passing the same
  /// capture again, must not turn one block into a hundred events.
  final Set<String> _reported = {};

  void report({
    required int status,
    required String method,
    required String path,
  }) {
    final block = BlockedRequest(
      status: status,
      method: method.toUpperCase(),
      path: pathTemplate(path),
    );
    if (_reported.add(block.key)) _send(block);
  }

  static void _sendToSentry(BlockedRequest block) {
    // With no DSN Sentry was never initialised and this does nothing, which is
    // what a fork or a local build should do.
    Sentry.captureMessage(
      'Blocked request (edge): ${block.method} ${block.path}',
      level: SentryLevel.warning,
      withScope: (scope) {
        scope.fingerprint = [
          'blocked-request',
          'edge',
          '${block.status}',
          block.method,
          block.path,
        ];
        scope
          ..setTag('blocked_request', 'edge')
          ..setTag('blocked_status', '${block.status}');
      },
    );
  }
}

/// A block, with the path already stripped of anything that identifies a
/// record.
final class BlockedRequest {
  const BlockedRequest({
    required this.status,
    required this.method,
    required this.path,
  });

  final int status;
  final String method;
  final String path;

  String get key => '$status:$method:$path';
}

final _uuid = RegExp(
  r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}',
  caseSensitive: false,
);
// Box, pallet, shipment or donation codes ("BX-AB12CD", "DN-7K2Q9").
final _entityCode = RegExp(r'/[A-Z]{2,3}-[A-Z0-9-]{3,}');
final _longSegment = RegExp(r'/[A-Za-z0-9_-]{20,}(?=/|$)');

/// The path as a template: no query string, ids, codes or tokens.
///
/// It groups every block of the same operation into one Sentry issue, and it
/// does not hand a third party an identifier it has no use for.
String pathTemplate(String path) {
  final withoutQuery = path.split('?').first.split('#').first;
  return withoutQuery
      .replaceAll(_uuid, ':id')
      .replaceAllMapped(_entityCode, (_) => '/:code')
      .replaceAllMapped(_longSegment, (_) => '/:token');
}
