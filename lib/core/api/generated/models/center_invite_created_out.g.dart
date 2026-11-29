// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_invite_created_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterInviteCreatedOut _$CenterInviteCreatedOutFromJson(
  Map<String, dynamic> json,
) => CenterInviteCreatedOut(
  centerId: json['center_id'] as String,
  centerName: json['center_name'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
  id: json['id'] as String,
  joinUrl: json['join_url'] as String,
  label: json['label'] as String?,
  maxUses: (json['max_uses'] as num?)?.toInt(),
  requiresApproval: json['requires_approval'] as bool,
  revokedAt: json['revoked_at'] == null
      ? null
      : DateTime.parse(json['revoked_at'] as String),
  status: json['status'] as String,
  token: json['token'] as String,
  useCount: (json['use_count'] as num).toInt(),
);

Map<String, dynamic> _$CenterInviteCreatedOutToJson(
  CenterInviteCreatedOut instance,
) => <String, dynamic>{
  'center_id': instance.centerId,
  'center_name': instance.centerName,
  'created_at': instance.createdAt.toIso8601String(),
  'expires_at': instance.expiresAt?.toIso8601String(),
  'id': instance.id,
  'join_url': instance.joinUrl,
  'label': instance.label,
  'max_uses': instance.maxUses,
  'requires_approval': instance.requiresApproval,
  'revoked_at': instance.revokedAt?.toIso8601String(),
  'status': instance.status,
  'token': instance.token,
  'use_count': instance.useCount,
};
