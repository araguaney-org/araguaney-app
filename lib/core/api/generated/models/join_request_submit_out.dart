// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'join_request_submit_out.g.dart';

@JsonSerializable()
class JoinRequestSubmitOut {
  const JoinRequestSubmitOut({required this.status});

  factory JoinRequestSubmitOut.fromJson(Map<String, Object?> json) =>
      _$JoinRequestSubmitOutFromJson(json);

  final String status;

  Map<String, Object?> toJson() => _$JoinRequestSubmitOutToJson(this);
}
