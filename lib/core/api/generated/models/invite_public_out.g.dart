// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_public_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvitePublicOut _$InvitePublicOutFromJson(Map<String, dynamic> json) =>
    InvitePublicOut(
      centerName: json['center_name'] as String,
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
      requiresApproval: json['requires_approval'] as bool,
    );

Map<String, dynamic> _$InvitePublicOutToJson(InvitePublicOut instance) =>
    <String, dynamic>{
      'center_name': instance.centerName,
      'expires_at': instance.expiresAt?.toIso8601String(),
      'requires_approval': instance.requiresApproval,
    };
