import 'package:json_annotation/json_annotation.dart';

part 'clip_metadata.g.dart';

@JsonSerializable()
class ClipMetadata {
  final String clipId;           // UUID v4
  final String timestampStart;   // ISO 8601
  final String timestampEnd;
  final List<GpsPointData> gpsTrack; // 1Hz GPS samples
  final List<IncidentEvent> events;
  final ClipTechnicalMeta meta;

  const ClipMetadata({
    required this.clipId,
    required this.timestampStart,
    required this.timestampEnd,
    required this.gpsTrack,
    required this.events,
    required this.meta,
  });

  factory ClipMetadata.fromJson(Map<String, dynamic> json) => _$ClipMetadataFromJson(json);
  Map<String, dynamic> toJson() => _$ClipMetadataToJson(this);
}

@JsonSerializable()
class GpsPointData {
  final double latitude;
  final double longitude;
  final double speed;
  final String timestamp;

  GpsPointData({
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.timestamp,
  });

  factory GpsPointData.fromJson(Map<String, dynamic> json) => _$GpsPointDataFromJson(json);
  Map<String, dynamic> toJson() => _$GpsPointDataToJson(this);
}

@JsonSerializable()
class IncidentEvent {
  final int tOffsetMs;           // ms from clip start
  final String type;             // fcw | ldw | speed_sign | pedestrian
  final double confidence;
  final List<double>? bbox;      // [x, y, w, h] normalized 0..1
  final int frameIndex;
  final Map<String, dynamic>? extra; // speed limit value, departure side, etc.

  IncidentEvent({
    required this.tOffsetMs,
    required this.type,
    required this.confidence,
    this.bbox,
    required this.frameIndex,
    this.extra,
  });

  factory IncidentEvent.fromJson(Map<String, dynamic> json) => _$IncidentEventFromJson(json);
  Map<String, dynamic> toJson() => _$IncidentEventToJson(this);
}

@JsonSerializable()
class ClipTechnicalMeta {
  final String deviceModel;
  final String resolution;        // "1920x1080"
  final int fps;
  final Map<String, String> modelVersions;  // {"detection": "yolov8n_int8_v1"}
  final String appVersion;

  ClipTechnicalMeta({
    required this.deviceModel,
    required this.resolution,
    required this.fps,
    required this.modelVersions,
    required this.appVersion,
  });

  factory ClipTechnicalMeta.fromJson(Map<String, dynamic> json) => _$ClipTechnicalMetaFromJson(json);
  Map<String, dynamic> toJson() => _$ClipTechnicalMetaToJson(this);
}
