import 'dart:async';
import 'package:uuid/uuid.dart';
import 'package:vibration/vibration.dart';
import '../models/detection_result.dart';
import '../models/clip_metadata.dart';
import 'storage_manager.dart';
import 'loop_recorder.dart';
import 'sensor_service.dart';

class IncidentManager {
  final StorageManager _storageManager;
  final LoopRecorder? _loopRecorder;
  
  final List<IncidentEvent> _pendingEvents = [];
  bool _isIncidentActive = false;
  Timer? _incidentTimer;
  DateTime? _lastBrakingEvent;

  IncidentManager(this._storageManager, [this._loopRecorder]);

  void processDetection(DetectionResult result) {
    if (result.ttcMs > 0 && result.ttcMs < 1200) { // Critical FCW
      _triggerIncident('fcw_critical', 1.0);
    } else if (result.ttcMs > 0 && result.ttcMs < 2500) { // Warning FCW
      _triggerIncident('fcw_warning', 0.8);
    }

    if (result.lateralOffset.abs() > 0.6) {
      _triggerIncident('ldw', 0.9);
    }
  }

  void processImuSample(ImuSample sample) {
    // Check for hard braking: > 8 m/s^2 deceleration
    // Check all axes as orientation may vary
    if (sample.ax.abs() > 8.0 || sample.ay.abs() > 8.0 || sample.az.abs() > 8.0) {
      final now = DateTime.now();
      if (_lastBrakingEvent == null || now.difference(_lastBrakingEvent!).inSeconds > 5) {
        _lastBrakingEvent = now;
        _triggerIncident('hard_braking', 1.0);
      }
    }
  }

  void _triggerIncident(String type, double confidence) async {
    final event = IncidentEvent(
      tOffsetMs: 0, // Placeholder
      type: type,
      confidence: confidence,
      frameIndex: 0,
    );
    _pendingEvents.add(event);

    // Haptic feedback
    if (await Vibration.hasVibrator() ?? false) {
      if (type == 'fcw_critical') {
        Vibration.vibrate(pattern: [0, 500, 100, 500]);
      } else {
        Vibration.vibrate(duration: 500);
      }
    }

    if (!_isIncidentActive) {
      _isIncidentActive = true;
      _incidentTimer?.cancel();
      _incidentTimer = Timer(const Duration(seconds: 30), _finalizeIncident);
    } else {
      _incidentTimer?.cancel();
      _incidentTimer = Timer(const Duration(seconds: 30), _finalizeIncident);
    }
  }

  Future<void> _finalizeIncident() async {
    if (_pendingEvents.isEmpty) return;

    final metadata = ClipMetadata(
      clipId: const Uuid().v4(),
      timestampStart: DateTime.now().subtract(const Duration(minutes: 1)).toIso8601String(),
      timestampEnd: DateTime.now().toIso8601String(),
      gpsTrack: [], 
      events: List.from(_pendingEvents),
      meta: ClipTechnicalMeta(
        deviceModel: 'Android Device',
        resolution: '1920x1080',
        fps: 30,
        modelVersions: {'detection': 'yolov8n_int8_v1'},
        appVersion: '1.0.0',
      ),
    );

    // Lock current + previous segments
    if (_loopRecorder != null) {
      if (_loopRecorder!.currentSegmentPath != null) {
        await _storageManager.lockIncident(
          segmentPath: _loopRecorder!.currentSegmentPath!,
          metadata: metadata,
        );
      }
      if (_loopRecorder!.previousSegmentPath != null) {
        // Optionally lock previous too for context
      }
    }

    _pendingEvents.clear();
    _isIncidentActive = false;
  }
}
