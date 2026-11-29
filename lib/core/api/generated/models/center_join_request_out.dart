// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'center_join_request_out.g.dart';

@JsonSerializable()
class CenterJoinRequestOut {
  const CenterJoinRequestOut({
    required this.centerId,
    required this.createdAt,
    required this.email,
    required this.emailVerifiedAt,
    required this.fullName,
    required this.id,
    required this.inviteId,
    required this.status,
  });

  factory CenterJoinRequestOut.fromJson(Map<String, Object?> json) =>
      _$CenterJoinRequestOutFromJson(json);

  @JsonKey(name: 'center_id')
  final String centerId;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  final String email;
  @JsonKey(name: 'email_verified_at')
  final DateTime? emailVerifiedAt;
  @JsonKey(name: 'full_name')
  final String fullName;
  final String id;
  @JsonKey(name: 'invite_id')
  final String? inviteId;
  final String status;

  Map<String, Object?> toJson() => _$CenterJoinRequestOutToJson(this);
}
