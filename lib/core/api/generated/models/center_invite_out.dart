// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'center_invite_out.g.dart';

@JsonSerializable()
class CenterInviteOut {
  const CenterInviteOut({
    required this.centerId,
    required this.createdAt,
    required this.expiresAt,
    required this.id,
    required this.label,
    required this.maxUses,
    required this.requiresApproval,
    required this.revokedAt,
    required this.status,
    required this.useCount,
  });

  factory CenterInviteOut.fromJson(Map<String, Object?> json) =>
      _$CenterInviteOutFromJson(json);

  @JsonKey(name: 'center_id')
  final String centerId;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;
  final String id;
  final String? label;
  @JsonKey(name: 'max_uses')
  final int? maxUses;
  @JsonKey(name: 'requires_approval')
  final bool requiresApproval;
  @JsonKey(name: 'revoked_at')
  final DateTime? revokedAt;
  final String status;
  @JsonKey(name: 'use_count')
  final int useCount;

  Map<String, Object?> toJson() => _$CenterInviteOutToJson(this);
}
