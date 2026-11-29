// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'operational_event_out.g.dart';

/// Un evento de caja, tarima o envío visto desde el panel: dice quién lo hizo.
///
/// Solo el nombre visible, nunca el correo. Es un esquema aparte de.
/// `QrEventOut` a propósito: ese también responde en la ficha pública del QR,.
/// y el nombre de quien selló una caja no es algo que un desconocido con el.
/// código deba ver. `None` si la cuenta ya no existe o se anonimizó.
@JsonSerializable()
class OperationalEventOut {
  const OperationalEventOut({
    required this.fromStatus,
    required this.note,
    required this.toStatus,
    required this.ts,
    this.actorName,
    this.milestone,
  });

  factory OperationalEventOut.fromJson(Map<String, Object?> json) =>
      _$OperationalEventOutFromJson(json);

  @JsonKey(name: 'actor_name')
  final String? actorName;
  @JsonKey(name: 'from_status')
  final String? fromStatus;
  final String? milestone;
  final String? note;
  @JsonKey(name: 'to_status')
  final String toStatus;
  final DateTime ts;

  Map<String, Object?> toJson() => _$OperationalEventOutToJson(this);
}
