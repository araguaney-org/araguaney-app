// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'center_invite_create.g.dart';

@JsonSerializable()
class CenterInviteCreate {
  const CenterInviteCreate({
    this.label,
    this.maxUses,
    this.expiresInDays = 30,
    this.requiresApproval = true,
  });

  factory CenterInviteCreate.fromJson(Map<String, Object?> json) =>
      _$CenterInviteCreateFromJson(json);

  @JsonKey(name: 'expires_in_days')
  final int? expiresInDays;
  final String? label;
  @JsonKey(name: 'max_uses')
  final int? maxUses;
  @JsonKey(name: 'requires_approval')
  final bool requiresApproval;

  Map<String, Object?> toJson() => _$CenterInviteCreateToJson(this);
}
