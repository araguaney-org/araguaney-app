import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/generated/clients/center_invites_api.dart';
import '../../../core/api/generated/models/center_invite_create.dart';
import '../../../core/api/generated/models/center_invite_created_out.dart';
import '../../../core/api/generated/models/center_invite_out.dart';
import '../../../core/api/generated/models/center_join_request_out.dart';
import '../../../core/api/generated/models/center_join_request_reject.dart';

/// How a read or a change about a centre's invitations ended.
sealed class InvitesOutcome<T> {
  const InvitesOutcome();
}

final class InvitesRead<T> extends InvitesOutcome<T> {
  const InvitesRead(this.value);

  final T value;
}

final class InvitesRefused<T> extends InvitesOutcome<T> {
  const InvitesRefused(this.failure);

  final ApiFailure failure;
}

/// What a coordinator asks for when making a link.
///
/// There is no duration to choose: a link lasts until somebody pauses it. A
/// printed QR taped to the centre's door is the case this exists for, and a
/// code that quietly stops working one morning is a volunteer turned away at
/// the door. The one exception is a link without approval, below.
typedef InviteDraft = ({String? label, int? maxUses, bool requiresApproval});

/// A centre's invitation links and the requests they produce.
///
/// A link lets somebody ask to join this centre without a coordinator typing
/// their email. Whoever opens it signs up **on the web**, where the anti-bot
/// check lives, and confirms from their inbox; this only makes, lists and
/// pauses links, and answers what they bring.
///
/// Everything is online and decided by the server, which checks on every call
/// that whoever asks coordinates this centre.
class CenterInvitesRepository {
  CenterInvitesRepository(this._api);

  final CenterInvitesApi _api;

  /// A link that lets people in without anybody approving them cannot be
  /// open-ended: the server refuses that combination, and the owner agreed.
  /// So such a link lasts this long, and every other one lasts until somebody
  /// pauses it.
  static const directJoinDurationDays = 30;

  Future<InvitesOutcome<List<CenterInviteOut>>> invites(String centerId) =>
      _guard(
        () => _api.listInvitesV1CentersCenterIdInvitesGet(centerId: centerId),
      );

  /// Making a link. **The answer is the only time the token is seen**: the
  /// server keeps a hash of it and no list returns it again, so the screen that
  /// shows the QR is the moment to print or share it.
  Future<InvitesOutcome<CenterInviteCreatedOut>> create(
    String centerId,
    InviteDraft draft,
  ) => _guard(
    () => _api.createInviteV1CentersCenterIdInvitesPost(
      centerId: centerId,
      body: CenterInviteCreate(
        // `null` sent on purpose: omitting it means the server's default of
        // thirty days, which is what an old client gets.
        expiresInDays: draft.requiresApproval ? null : directJoinDurationDays,
        label: draft.label,
        maxUses: draft.maxUses,
        requiresApproval: draft.requiresApproval,
      ),
    ),
  );

  Future<InvitesOutcome<CenterInviteOut>> pause(
    String centerId,
    String inviteId,
  ) => _guard(
    () => _api.revokeInviteV1CentersCenterIdInvitesInviteIdRevokePost(
      centerId: centerId,
      inviteId: inviteId,
    ),
  );

  /// Turning a paused link back on. **Same token, same QR**: whatever was
  /// printed works again. Refused when a higher rank paused it, which the list
  /// cannot tell.
  Future<InvitesOutcome<CenterInviteOut>> reactivate(
    String centerId,
    String inviteId,
  ) => _guard(
    () => _api.reactivateInviteV1CentersCenterIdInvitesInviteIdReactivatePost(
      centerId: centerId,
      inviteId: inviteId,
    ),
  );

  /// Requests whose email is confirmed and that wait for a coordinator. A
  /// request still waiting on its email is not shown: nobody has proved yet
  /// that the address is theirs.
  Future<InvitesOutcome<List<CenterJoinRequestOut>>> pendingRequests(
    String centerId,
  ) => _guard(
    () => _api.listJoinRequestsV1CentersCenterIdJoinRequestsGet(
      centerId: centerId,
    ),
  );

  /// Approving creates the account, as a volunteer, and nothing else: no role
  /// above that is reachable through a link.
  Future<InvitesOutcome<CenterJoinRequestOut>> approve(
    String centerId,
    String requestId,
  ) => _guard(
    () => _api
        .approveJoinRequestV1CentersCenterIdJoinRequestsRequestIdApprovePost(
          centerId: centerId,
          requestId: requestId,
        ),
  );

  Future<InvitesOutcome<CenterJoinRequestOut>> reject(
    String centerId,
    String requestId,
  ) => _guard(
    () =>
        _api.rejectJoinRequestV1CentersCenterIdJoinRequestsRequestIdRejectPost(
          centerId: centerId,
          requestId: requestId,
          body: const CenterJoinRequestReject(),
        ),
  );

  Future<InvitesOutcome<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return InvitesRead(await call());
    } on Object catch (error) {
      return InvitesRefused(ApiErrorMapper.fromAny(error));
    }
  }
}
