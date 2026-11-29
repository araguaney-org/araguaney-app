import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/models/center_invite_out.dart';
import '../../../core/api/generated/models/center_join_request_out.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/center/center_providers.dart';
import 'center_invites_repository.dart';

final centerInvitesRepositoryProvider = Provider<CenterInvitesRepository>(
  (ref) => CenterInvitesRepository(ref.watch(restClientProvider).centerInvites),
);

/// Whether this session can make links and answer requests for the centre it
/// is acting on: coordination of that centre, or a national administration
/// working on it. The server also lets the platform's superadministration in,
/// and still decides every call; this only avoids a screen that answers 403.
final canManageInvitesProvider = Provider<bool>(
  (ref) =>
      ref.watch(actingCenterIdProvider) != null &&
      ref.watch(isCenterCoordinatorProvider),
);

final centerInvitesProvider =
    FutureProvider<InvitesOutcome<List<CenterInviteOut>>>((ref) {
      final centerId = ref.watch(actingCenterIdProvider);
      if (centerId == null) return const InvitesRead([]);
      return ref.watch(centerInvitesRepositoryProvider).invites(centerId);
    });

final pendingJoinRequestsProvider =
    FutureProvider<InvitesOutcome<List<CenterJoinRequestOut>>>((ref) {
      final centerId = ref.watch(actingCenterIdProvider);
      if (centerId == null) return const InvitesRead([]);
      return ref
          .watch(centerInvitesRepositoryProvider)
          .pendingRequests(centerId);
    });
