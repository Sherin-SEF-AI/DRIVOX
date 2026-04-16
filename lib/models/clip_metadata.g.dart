// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clip_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClipMetadata _$ClipMetadataFromJson(Map<String, dynamic> json) => ClipMetadata(
      clipId: json['clipId'] as String,
      timestampStart: json['timestampStart'] as String,
      timestampEnd: json['timestampEnd'] as String,
      gpsTrack: (json['gpsTrack'] as List<dynamic>)
          .map((e) => GpsPointData.fromJson(e as Map<String, dynamic>))
          .toList(),
      events: (json['events'] as List<dynamic>)
          .map((e) => IncidentEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: ClipTechnicalMeta.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ClipMetadataToJson(ClipMetadata instance) =>
    <String, dynamic>{
      'clipId': instance.clipId,
      'timestampStart': instance.timestampStart,
      'timestampEnd': instance.timestampEnd,
      'gpsTrack': instance.gpsTrack,
      'events': instance.events,
      'meta': instance.meta,
    };

GpsPointData _$GpsPointDataFromJson(Map<String, dynamic> json) => GpsPointData(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      speed: (json['speed'] as num).toDouble(),
      timestamp: json['timestamp'] as String,
    );

Map<String, dynamic> _$GpsPointDataToJson(GpsPointData instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'speed': instance.speed,
      'timestamp': instance.timestamp,
    };

IncidentEvent _$IncidentEventFromJson(Map<String, dynamic> json) =>
    IncidentEvent(
      tOffsetMs: (json['tOffsetMs'] as num).toInt(),
      type: json['type'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      bbox: (json['bbox'] as List<dynamic>?)
          ?.map((e) => (e as num).toDouble())
          .toList(),
      frameIndex: (json['frameIndex'] as num).toInt(),
      extra: json['extra'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$IncidentEventToJson(IncidentEvent instance) =>
    <String, dynamic>{
      'tOffsetMs': instance.tOffsetMs,
      'type': instance.type,
      'confidence': instance.confidence,
      'bbox': instance.bbox,
      'frameIndex': instance.frameIndex,
      'extra': instance.extra,
    };

ClipTechnicalMeta _$ClipTechnicalMetaFromJson(Map<String, dynamic> json) =>
    ClipTechnicalMeta(
      deviceModel: json['deviceModel'] as String,
      resolution: json['resolution'] as String,
      fps: (json['fps'] as num).toInt(),
      modelVersions: Map<String, String>.from(json['modelVersions'] as Map),
      appVersion: json['appVersion'] as String,
    );

Map<String, dynamic> _$ClipTechnicalMetaToJson(ClipTechnicalMeta instance) =>
    <String, dynamic>{
      'deviceModel': instance.deviceModel,
      'resolution': instance.resolution,
      'fps': instance.fps,
      'modelVersions': instance.modelVersions,
      'appVersion': instance.appVersion,
    };
