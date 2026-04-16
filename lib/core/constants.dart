class DrivoxConstants {
  static const String appName = 'DRIVOX';
  static const String package = 'ai.deepmost.drivox';
  
  // Storage
  static const double storageLimitGb = 2.0;
  static const int loopSegmentDurationSec = 60;
  static const int incidentBufferDurationSec = 30;

  // Inference
  static const int inferenceFps = 10;
  static const double fcwThresholdSec = 2.5;
  static const double fcwCriticalThresholdSec = 1.2;
  static const double ldwOffsetThreshold = 0.6;

  // Models
  static const String modelDetection = 'assets/models/yolov8n_int8.tflite';
  static const String modelLane = 'assets/models/lane_seg_int8.tflite';
  static const String modelSign = 'assets/models/speed_sign_int8.tflite';
  static const String labelsCoco = 'assets/models/labels_coco.txt';
  static const String labelsSigns = 'assets/models/labels_speed_signs.txt';
}
