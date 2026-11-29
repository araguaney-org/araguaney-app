// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'join_request_create.g.dart';

@JsonSerializable()
class JoinRequestCreate {
  const JoinRequestCreate({
    required this.acceptedTermsVersion,
    required this.email,
    required this.fullName,
    required this.token,
  });

  factory JoinRequestCreate.fromJson(Map<String, Object?> json) =>
      _$JoinRequestCreateFromJson(json);

  @JsonKey(name: 'accepted_terms_version')
  final String acceptedTermsVersion;
  final String email;
  @JsonKey(name: 'full_name')
  final String fullName;
  final String token;

  Map<String, Object?> toJson() => _$JoinRequestCreateToJson(this);
}
