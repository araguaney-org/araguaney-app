// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'invite_public_out.g.dart';

/// Lo mínimo para que quien abre el enlace sepa a dónde está entrando.
@JsonSerializable()
class InvitePublicOut {
  const InvitePublicOut({
    required this.centerName,
    required this.expiresAt,
    required this.requiresApproval,
  });

  factory InvitePublicOut.fromJson(Map<String, Object?> json) =>
      _$InvitePublicOutFromJson(json);

  @JsonKey(name: 'center_name')
  final String centerName;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;
  @JsonKey(name: 'requires_approval')
  final bool requiresApproval;

  Map<String, Object?> toJson() => _$InvitePublicOutToJson(this);
}
