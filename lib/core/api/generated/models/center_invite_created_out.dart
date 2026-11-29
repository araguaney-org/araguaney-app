// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'center_invite_created_out.g.dart';

/// Lo que responde la creación: la única vez que viaja el token en claro.
@JsonSerializable()
class CenterInviteCreatedOut {
  const CenterInviteCreatedOut({
    required this.centerId,
    required this.centerName,
    required this.createdAt,
    required this.expiresAt,
    required this.id,
    required this.joinUrl,
    required this.label,
    required this.maxUses,
    required this.requiresApproval,
    required this.revokedAt,
    required this.status,
    required this.token,
    required this.useCount,
  });

  factory CenterInviteCreatedOut.fromJson(Map<String, Object?> json) =>
      _$CenterInviteCreatedOutFromJson(json);

  @JsonKey(name: 'center_id')
  final String centerId;
  @JsonKey(name: 'center_name')
  final String centerName;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;
  final String id;
  @JsonKey(name: 'join_url')
  final String joinUrl;
  final String? label;
  @JsonKey(name: 'max_uses')
  final int? maxUses;
  @JsonKey(name: 'requires_approval')
  final bool requiresApproval;
  @JsonKey(name: 'revoked_at')
  final DateTime? revokedAt;
  final String status;
  final String token;
  @JsonKey(name: 'use_count')
  final int useCount;

  Map<String, Object?> toJson() => _$CenterInviteCreatedOutToJson(this);
}
