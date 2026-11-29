// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_join_request_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterJoinRequestOut _$CenterJoinRequestOutFromJson(
  Map<String, dynamic> json,
) => CenterJoinRequestOut(
  centerId: json['center_id'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  email: json['email'] as String,
  emailVerifiedAt: json['email_verified_at'] == null
      ? null
      : DateTime.parse(json['email_verified_at'] as String),
  fullName: json['full_name'] as String,
  id: json['id'] as String,
  inviteId: json['invite_id'] as String?,
  status: json['status'] as String,
);

Map<String, dynamic> _$CenterJoinRequestOutToJson(
  CenterJoinRequestOut instance,
) => <String, dynamic>{
  'center_id': instance.centerId,
  'created_at': instance.createdAt.toIso8601String(),
  'email': instance.email,
  'email_verified_at': instance.emailVerifiedAt?.toIso8601String(),
  'full_name': instance.fullName,
  'id': instance.id,
  'invite_id': instance.inviteId,
  'status': instance.status,
};
