// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/center_invite_create.dart';
import '../models/center_invite_created_out.dart';
import '../models/center_invite_out.dart';
import '../models/center_join_request_out.dart';
import '../models/center_join_request_reject.dart';
import '../models/invite_public_out.dart';
import '../models/invite_token_in.dart';
import '../models/join_request_confirm_in.dart';
import '../models/join_request_confirm_out.dart';
import '../models/join_request_create.dart';
import '../models/join_request_submit_out.dart';

part 'center_invites_api.g.dart';

@RestApi()
abstract class CenterInvitesApi {
  factory CenterInvitesApi(Dio dio, {String? baseUrl}) = _CenterInvitesApi;

  /// List Invites
  @GET('/v1/centers/{center_id}/invites')
  Future<List<CenterInviteOut>> listInvitesV1CentersCenterIdInvitesGet({
    @Path('center_id') required String centerId,
  });

  /// Create Invite
  @POST('/v1/centers/{center_id}/invites')
  Future<CenterInviteCreatedOut> createInviteV1CentersCenterIdInvitesPost({
    @Path('center_id') required String centerId,
    @Body() required CenterInviteCreate body,
  });

  /// Reactivate Invite
  @POST('/v1/centers/{center_id}/invites/{invite_id}/reactivate')
  Future<CenterInviteOut>
  reactivateInviteV1CentersCenterIdInvitesInviteIdReactivatePost({
    @Path('center_id') required String centerId,
    @Path('invite_id') required String inviteId,
  });

  /// Revoke Invite
  @POST('/v1/centers/{center_id}/invites/{invite_id}/revoke')
  Future<CenterInviteOut>
  revokeInviteV1CentersCenterIdInvitesInviteIdRevokePost({
    @Path('center_id') required String centerId,
    @Path('invite_id') required String inviteId,
  });

  /// List Join Requests
  @GET('/v1/centers/{center_id}/join-requests')
  Future<List<CenterJoinRequestOut>>
  listJoinRequestsV1CentersCenterIdJoinRequestsGet({
    @Path('center_id') required String centerId,
  });

  /// Approve Join Request
  @POST('/v1/centers/{center_id}/join-requests/{request_id}/approve')
  Future<CenterJoinRequestOut>
  approveJoinRequestV1CentersCenterIdJoinRequestsRequestIdApprovePost({
    @Path('center_id') required String centerId,
    @Path('request_id') required String requestId,
  });

  /// Reject Join Request
  @POST('/v1/centers/{center_id}/join-requests/{request_id}/reject')
  Future<CenterJoinRequestOut>
  rejectJoinRequestV1CentersCenterIdJoinRequestsRequestIdRejectPost({
    @Path('center_id') required String centerId,
    @Path('request_id') required String requestId,
    @Body() required CenterJoinRequestReject body,
  });

  /// Accept Invite
  @POST('/v1/public/center-invites/accept')
  Future<JoinRequestSubmitOut> acceptInviteV1PublicCenterInvitesAcceptPost({
    @Body() required JoinRequestCreate body,
  });

  /// Lookup Invite
  @POST('/v1/public/center-invites/lookup')
  Future<InvitePublicOut> lookupInviteV1PublicCenterInvitesLookupPost({
    @Body() required InviteTokenIn body,
  });

  /// Confirm Join Request
  @POST('/v1/public/center-join-requests/confirm')
  Future<JoinRequestConfirmOut>
  confirmJoinRequestV1PublicCenterJoinRequestsConfirmPost({
    @Body() required JoinRequestConfirmIn body,
  });
}
