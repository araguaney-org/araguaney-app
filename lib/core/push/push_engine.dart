import 'fcm_push_service.dart';
import 'push_service.dart';

// The only file that decides which notice service backs the application when
// notices are on. The `foss` variant replaces it with
// `tool/foss/push_engine.dart`, which returns [NoopPushService] and imports
// nothing from Firebase; see `docs/release/foss.md`. Swapping a whole file is
// what keeps that variant from depending on how `push_providers.dart` is
// written.

/// The notice service for a build that has notices.
PushService createPushService() => FcmPushService();
