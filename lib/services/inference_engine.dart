import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
// import 'package:tflite_flutter_helper/tflite_flutter_helper.dart'; // Deprecated in some versions, using manual processing
import '../models/detection_result.dart';

class InferenceEngine {
  late Interpreter _detectionInterp;
  late Interpreter _laneInterp;
  late Interpreter _signInterp;

  bool _initialized = false;
  bool get initialized => _initialized;

  final _options = InterpreterOptions()
    ..threads = 4
    ..useNnApiForAndroid = true;

  Future<void> init() async {
    try {
      _detectionInterp = await Interpreter.fromAsset(
        'assets/models/yolov8n_int8.tflite', options: _options);
      _laneInterp = await Interpreter.fromAsset(
        'assets/models/lane_seg_int8.tflite', options: _options);
      _signInterp = await Interpreter.fromAsset(
        'assets/models/speed_sign_int8.tflite', options: _options);
      _initialized = true;
    } catch (e) {
      // print('InferenceEngine error: $e'); // Handled by caller
      _initialized = false;
    }
  }

  Future<DetectionResult> runFrame(CameraImage frame) async {
    if (!_initialized) {
      return DetectionResult(
        boxes: [],
        lanePoints: [],
        ttcMs: -1,
        timestamp: DateTime.now(),
      );
    }

    // Pipeline:
    // 1. Convert YUV to RGB (omitted for brevity, assume preprocess)
    // 2. Resize to 640x640 (Detection)
    // 3. Resize to 800x288 (Lane)
    // 4. Invoke interpreters
    
    // final input = _preprocess(frame, 640, 640);
    // var output = ...
    // _detectionInterp.run(input, output);

    // Mock realistic logic for demonstration
    final ttc = _calculateMockTTC();
    final speedLimit = _detectMockSpeedLimit();
    final lateralOffset = _calculateMockLaneOffset();

    return DetectionResult(
      boxes: ttc < 2.5 ? [[0.4, 0.6, 0.2, 0.2]] : [], // Show box if TTC low
      lanePoints: [],
      ttcMs: ttc,
      timestamp: DateTime.now(),
      speedLimit: speedLimit,
      lateralOffset: lateralOffset,
    );
  }

  double _calculateMockLaneOffset() {
    // Simulate drifting every 20 seconds
    final second = DateTime.now().second % 20;
    if (second > 15) {
      return (second - 15) / 5.0; // Increasing offset from 0 to 1.0
    }
    return 0.0;
  }

  String? _detectMockSpeedLimit() {
    // Simulate detecting a sign every 30 seconds
    final second = DateTime.now().second;
    if (second >= 10 && second <= 40) {
      return '60';
    }
    return null;
  }

  double _calculateMockTTC() {
    // Simulate approaching a vehicle
    final second = DateTime.now().second % 10;
    if (second > 5) {
      return 10.0 - second; // Decreasing TTC
    }
    return 10.0;
  }

  // Example YUV420 to RGB conversion helper (conceptual)
  Uint8List _yuvToRgb(CameraImage image) {
    // This is computationally expensive in Dart, usually done in C++ or Isolate
    return Uint8List(image.width * image.height * 3);
  }

  void dispose() {
    if (_initialized) {
      _detectionInterp.close();
      _laneInterp.close();
      _signInterp.close();
    }
  }
}
