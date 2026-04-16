import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'storage_manager.dart';

class LoopRecorder {
  final CameraController controller;
  final StorageManager storageManager;
  
  bool _isLooping = false;
  Timer? _segmentTimer;
  String? _currentSegmentPath;
  String? _previousSegmentPath;

  LoopRecorder({
    required this.controller,
    required this.storageManager,
  });

  String? get currentSegmentPath => _currentSegmentPath;
  String? get previousSegmentPath => _previousSegmentPath;

  Future<void> startLooping({int segmentDurationSec = 60}) async {
    if (_isLooping) return;
    _isLooping = true;
    await _startNewSegment();
    
    _segmentTimer = Timer.periodic(Duration(seconds: segmentDurationSec), (timer) async {
      await _rotateSegment();
    });
  }

  Future<void> stopLooping() async {
    _isLooping = false;
    _segmentTimer?.cancel();
    if (controller.value.isRecordingVideo) {
      await controller.stopVideoRecording();
    }
  }

  Future<void> _startNewSegment() async {
    try {
      await controller.startVideoRecording();
      final loopDir = await storageManager.getDir('loop');
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      _currentSegmentPath = p.join(loopDir.path, 'seg_$timestamp.mp4');
    } catch (e) {
      print('Error starting video recording: $e');
    }
  }

  Future<void> _rotateSegment() async {
    if (!controller.value.isRecordingVideo) return;

    try {
      final file = await controller.stopVideoRecording();
      _previousSegmentPath = _currentSegmentPath;
      
      // Move recorded file to loop directory with our naming
      if (_currentSegmentPath != null) {
        await File(file.path).rename(_currentSegmentPath!);
      }

      // Start next segment immediately
      await controller.startVideoRecording();
      final loopDir = await storageManager.getDir('loop');
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      _currentSegmentPath = p.join(loopDir.path, 'seg_$timestamp.mp4');
      
      // Cleanup old files
      await storageManager.enforceStorageLimit(2.0); // 2GB limit from spec
    } catch (e) {
      print('Error rotating segment: $e');
    }
  }
}
