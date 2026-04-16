import 'package:flutter/material.dart';

class DrivoxState extends ChangeNotifier {
  bool _isRecording = false;
  bool get isRecording => _isRecording;

  void setRecording(bool recording) {
    _isRecording = recording;
    notifyListeners();
  }

  double _currentSpeed = 0.0;
  double get currentSpeed => _currentSpeed;

  void setSpeed(double speed) {
    _currentSpeed = speed;
    notifyListeners();
  }

  bool _hasGpsLock = false;
  bool get hasGpsLock => _hasGpsLock;

  void setGpsLock(bool lock) {
    _hasGpsLock = lock;
    notifyListeners();
  }

  String? _speedLimit;
  String? get speedLimit => _speedLimit;

  void setSpeedLimit(String? limit) {
    _speedLimit = limit;
    notifyListeners();
  }
}
