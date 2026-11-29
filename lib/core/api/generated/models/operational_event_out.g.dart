// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operational_event_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationalEventOut _$OperationalEventOutFromJson(Map<String, dynamic> json) =>
    OperationalEventOut(
      fromStatus: json['from_status'] as String?,
      note: json['note'] as String?,
      toStatus: json['to_status'] as String,
      ts: DateTime.parse(json['ts'] as String),
      actorName: json['actor_name'] as String?,
      milestone: json['milestone'] as String?,
    );

Map<String, dynamic> _$OperationalEventOutToJson(
  OperationalEventOut instance,
) => <String, dynamic>{
  'actor_name': instance.actorName,
  'from_status': instance.fromStatus,
  'milestone': instance.milestone,
  'note': instance.note,
  'to_status': instance.toStatus,
  'ts': instance.ts.toIso8601String(),
};
