import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _keyLoopDuration = 'loop_duration_min';
  static const String _keyResolution = 'video_resolution';
  static const String _keyBitrate = 'video_bitrate_kbps';
  static const String _keyFcwThreshold = 'fcw_threshold_s';
  static const String _keyStorageLimit = 'storage_limit_gb';
  static const String _keyHapticFeedback = 'haptic_feedback';

  late SharedPreferences _prefs;
  bool _initialized = false;
  bool get initialized => _initialized;

  // Defaults
  int _loopDuration = 5;
  String _resolution = '1080p';
  int _bitrate = 4000;
  double _fcwThreshold = 2.5;
  double _storageLimit = 2.0;
  bool _hapticFeedback = true;

  int get loopDuration => _loopDuration;
  String get resolution => _resolution;
  int get bitrate => _bitrate;
  double get fcwThreshold => _fcwThreshold;
  double get storageLimit => _storageLimit;
  bool get hapticFeedback => _hapticFeedback;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loopDuration = _prefs.getInt(_keyLoopDuration) ?? 5;
    _resolution = _prefs.getString(_keyResolution) ?? '1080p';
    _bitrate = _prefs.getInt(_keyBitrate) ?? 4000;
    _fcwThreshold = _prefs.getDouble(_keyFcwThreshold) ?? 2.5;
    _storageLimit = _prefs.getDouble(_keyStorageLimit) ?? 2.0;
    _hapticFeedback = _prefs.getBool(_keyHapticFeedback) ?? true;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setLoopDuration(int value) async {
    _loopDuration = value;
    await _prefs.setInt(_keyLoopDuration, value);
    notifyListeners();
  }

  Future<void> setResolution(String value) async {
    _resolution = value;
    await _prefs.setString(_keyResolution, value);
    notifyListeners();
  }

  Future<void> setBitrate(int value) async {
    _bitrate = value;
    await _prefs.setInt(_keyBitrate, value);
    notifyListeners();
  }

  Future<void> setFcwThreshold(double value) async {
    _fcwThreshold = value;
    await _prefs.setDouble(_keyFcwThreshold, value);
    notifyListeners();
  }

  Future<void> setStorageLimit(double value) async {
    _storageLimit = value;
    await _prefs.setDouble(_keyStorageLimit, value);
    notifyListeners();
  }

  Future<void> setHapticFeedback(bool value) async {
    _hapticFeedback = value;
    await _prefs.setBool(_keyHapticFeedback, value);
    notifyListeners();
  }
}
