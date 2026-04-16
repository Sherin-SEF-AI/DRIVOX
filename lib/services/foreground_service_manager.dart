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
    _incidentManager = IncidentManager(_storageManager!, null);
    
    _sensorService = SensorService();
    await _sensorService!.start();
    _sensorService!.imuStream.listen((sample) {
      _incidentManager?.processImuSample(sample);
    });
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Background health checks
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isUserAction) async {
    _sensorService?.stop();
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
