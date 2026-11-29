// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'join_request_confirm_in.g.dart';

/// La contraseña llega aquí, con el correo ya probado, y no en el.
/// formulario público: ver `CenterInviteService.confirm`.
@JsonSerializable()
class JoinRequestConfirmIn {
  const JoinRequestConfirmIn({required this.password, required this.token});

  factory JoinRequestConfirmIn.fromJson(Map<String, Object?> json) =>
      _$JoinRequestConfirmInFromJson(json);

  final String password;
  final String token;

  Map<String, Object?> toJson() => _$JoinRequestConfirmInToJson(this);
}
