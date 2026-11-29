// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_invite_create.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterInviteCreate _$CenterInviteCreateFromJson(Map<String, dynamic> json) =>
    CenterInviteCreate(
      label: json['label'] as String?,
      maxUses: (json['max_uses'] as num?)?.toInt(),
      expiresInDays: (json['expires_in_days'] as num?)?.toInt() ?? 30,
      requiresApproval: json['requires_approval'] as bool? ?? true,
    );

Map<String, dynamic> _$CenterInviteCreateToJson(CenterInviteCreate instance) =>
    <String, dynamic>{
      'expires_in_days': instance.expiresInDays,
      'label': instance.label,
      'max_uses': instance.maxUses,
      'requires_approval': instance.requiresApproval,
    };
