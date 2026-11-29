// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_match_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestMatchOut _$RequestMatchOutFromJson(Map<String, dynamic> json) =>
    RequestMatchOut(
      boxCount: (json['box_count'] as num).toInt(),
      category: json['category'] as String,
      totalUnits: (json['total_units'] as num).toInt(),
    );

Map<String, dynamic> _$RequestMatchOutToJson(RequestMatchOut instance) =>
    <String, dynamic>{
      'box_count': instance.boxCount,
      'category': instance.category,
      'total_units': instance.totalUnits,
    };
