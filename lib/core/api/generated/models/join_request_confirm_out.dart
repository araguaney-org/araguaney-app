// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'join_request_confirm_out.g.dart';

@JsonSerializable()
class JoinRequestConfirmOut {
  const JoinRequestConfirmOut({required this.centerName, required this.status});

  factory JoinRequestConfirmOut.fromJson(Map<String, Object?> json) =>
      _$JoinRequestConfirmOutFromJson(json);

  @JsonKey(name: 'center_name')
  final String centerName;
  final String status;

  Map<String, Object?> toJson() => _$JoinRequestConfirmOutToJson(this);
}
