// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'request_match_out.g.dart';

/// Una categoría que pide la solicitud y el stock que hay de ella.
///
/// Las cifras salen de un `GROUP BY` sobre las cajas, nunca del modelo de IA:.
/// la IA solo interpreta qué categorías pide el texto.
@JsonSerializable()
class RequestMatchOut {
  const RequestMatchOut({
    required this.boxCount,
    required this.category,
    required this.totalUnits,
  });

  factory RequestMatchOut.fromJson(Map<String, Object?> json) =>
      _$RequestMatchOutFromJson(json);

  @JsonKey(name: 'box_count')
  final int boxCount;
  final String category;
  @JsonKey(name: 'total_units')
  final int totalUnits;

  Map<String, Object?> toJson() => _$RequestMatchOutToJson(this);
}
