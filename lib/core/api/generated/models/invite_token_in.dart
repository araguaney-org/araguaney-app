// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'invite_token_in.g.dart';

@JsonSerializable()
class InviteTokenIn {
  const InviteTokenIn({required this.token});

  factory InviteTokenIn.fromJson(Map<String, Object?> json) =>
      _$InviteTokenInFromJson(json);

  final String token;

  Map<String, Object?> toJson() => _$InviteTokenInToJson(this);
}
