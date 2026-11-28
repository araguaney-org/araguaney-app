import 'push_service.dart';

// The `foss` variant's notice engine. `tool/foss/apply.sh` copies it over
// `lib/core/push/push_engine.dart` and deletes `fcm_push_service.dart`, the
// only file that imports Firebase. A `foss` build has no notices.

/// The notice service for a build that has notices: none, in this variant.
PushService createPushService() => const NoopPushService();
