// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_invite_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterInviteOut _$CenterInviteOutFromJson(Map<String, dynamic> json) =>
    CenterInviteOut(
      centerId: json['center_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
      id: json['id'] as String,
      label: json['label'] as String?,
      maxUses: (json['max_uses'] as num?)?.toInt(),
      requiresApproval: json['requires_approval'] as bool,
      revokedAt: json['revoked_at'] == null
          ? null
          : DateTime.parse(json['revoked_at'] as String),
      status: json['status'] as String,
      useCount: (json['use_count'] as num).toInt(),
    );

Map<String, dynamic> _$CenterInviteOutToJson(CenterInviteOut instance) =>
    <String, dynamic>{
      'center_id': instance.centerId,
      'created_at': instance.createdAt.toIso8601String(),
      'expires_at': instance.expiresAt?.toIso8601String(),
      'id': instance.id,
      'label': instance.label,
      'max_uses': instance.maxUses,
      'requires_approval': instance.requiresApproval,
      'revoked_at': instance.revokedAt?.toIso8601String(),
      'status': instance.status,
      'use_count': instance.useCount,
    };
