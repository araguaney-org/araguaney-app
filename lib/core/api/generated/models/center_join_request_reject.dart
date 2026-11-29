// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'center_join_request_reject.g.dart';

@JsonSerializable()
class CenterJoinRequestReject {
  const CenterJoinRequestReject({this.reason});

  factory CenterJoinRequestReject.fromJson(Map<String, Object?> json) =>
      _$CenterJoinRequestRejectFromJson(json);

  final String? reason;

  Map<String, Object?> toJson() => _$CenterJoinRequestRejectToJson(this);
}
