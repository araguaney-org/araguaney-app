import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/models/email_failure_out.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/auth/session.dart';
import 'email_failures_repository.dart';

final emailFailuresRepositoryProvider = Provider<EmailFailuresRepository>(
  (ref) => EmailFailuresRepository(ref.watch(restClientProvider).emailFailures),
);

final emailFailuresProvider =
    FutureProvider<EmailFailuresOutcome<List<EmailFailureOut>>>(
      (ref) => ref.watch(emailFailuresRepositoryProvider).list(),
    );

/// Whether this session can see failed emails.
///
/// The backend opens them to the platform's superadministration only. This
/// keeps the menu from offering a screen that would answer 403; the server
/// still decides.
final canSeeEmailFailuresProvider = Provider<bool>((ref) {
  final state = ref.watch(sessionControllerProvider);
  return state is SessionActive && state.session.role == 'superadmin';
});
