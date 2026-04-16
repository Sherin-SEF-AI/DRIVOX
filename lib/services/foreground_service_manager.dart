import 'dart:isolate';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'camera_service.dart';
import 'inference_engine.dart';
import 'loop_recorder.dart';
import 'storage_manager.dart';
import 'incident_manager.dart';
import 'sensor_service.dart';

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(DrivoxTaskHandler());
}

class DrivoxTaskHandler extends TaskHandler {
  CameraService? _cameraService;
  InferenceEngine? _inferenceEngine;
  LoopRecorder? _loopRecorder;
  StorageManager? _storageManager;
  IncidentManager? _incidentManager;
  SensorService? _sensorService;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _storageManager = StorageManager();
    _cameraService = CameraService();
    await _cameraService!.init();
    
    if (_cameraService!.controller != null) {
      _loopRecorder = LoopRecorder(
        controller: _cameraService!.controller!,
        storageManager: _storageManager!,
      );
      await _loopRecorder!.startLooping();
      
      _inferenceEngine = InferenceEngine();
      await _inferenceEngine!.init();
      
      _incidentManager = IncidentManager(_storageManager!, _loopRecorder);
      
      _sensorService = SensorService();
      await _sensorService!.start();
      _sensorService!.imuStream.listen((sample) {
        _incidentManager?.processImuSample(sample);
      });
      
      // Start inference loop
      _startInferenceLoop();
    }
  }

  void _startInferenceLoop() {
    _cameraService!.controller!.startImageStream((image) async {
      final result = await _inferenceEngine!.runFrame(image);
      _incidentManager!.processDetection(result);
      
      // Send result back to UI isolate
      FlutterForegroundTask.sendDataToMain({
        'ttc': result.ttcMs,
        'speedLimit': result.speedLimit,
        'lateralOffset': result.lateralOffset,
        'boxes': result.boxes,
      });

      // Update notification
      FlutterForegroundTask.updateService(
        notificationTitle: 'DRIVOX Recording',
        notificationText: 'TTC: ${result.ttcMs.toStringAsFixed(1)}s | Limit: ${result.speedLimit ?? "--"}',
      );
    });
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Periodic tasks if any
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isUserAction) async {
    await _loopRecorder?.stopLooping();
    _cameraService?.dispose();
    _inferenceEngine?.dispose();
  }
}

class ForegroundServiceManager {
  static Future<void> init() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'drivox_recording',
        channelName: 'DRIVOX Recording',
        channelDescription: 'Maintains dashcam recording in background',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static Future<ServiceRequestResult> start() async {
    if (await FlutterForegroundTask.isRunningService) {
      return FlutterForegroundTask.restartService();
    } else {
      return FlutterForegroundTask.startService(
        notificationTitle: 'DRIVOX',
        notificationText: 'Dashcam is active',
        callback: startCallback,
      );
    }
  }

  static Future<ServiceRequestResult> stop() {
    return FlutterForegroundTask.stopService();
  }
}
