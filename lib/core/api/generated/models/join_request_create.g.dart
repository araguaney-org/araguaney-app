// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_request_create.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinRequestCreate _$JoinRequestCreateFromJson(Map<String, dynamic> json) =>
    JoinRequestCreate(
      acceptedTermsVersion: json['accepted_terms_version'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      token: json['token'] as String,
    );

Map<String, dynamic> _$JoinRequestCreateToJson(JoinRequestCreate instance) =>
    <String, dynamic>{
      'accepted_terms_version': instance.acceptedTermsVersion,
      'email': instance.email,
      'full_name': instance.fullName,
      'token': instance.token,
    };
