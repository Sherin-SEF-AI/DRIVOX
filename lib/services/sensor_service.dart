import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

class GpsPoint {
  final double latitude;
  final double longitude;
  final double speed;
  final DateTime timestamp;

  GpsPoint({
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.timestamp,
  });
}

class ImuSample {
  final double ax;
  final double ay;
  final double az;
  final DateTime timestamp;

  ImuSample({
    required this.ax,
    required this.ay,
    required this.az,
    required this.timestamp,
  });
}

class SensorService {
  final _gpsController = StreamController<GpsPoint>.broadcast();
  final _imuController = StreamController<ImuSample>.broadcast();

  Stream<GpsPoint> get gpsStream => _gpsController.stream;
  Stream<ImuSample> get imuStream => _imuController.stream;

  double _lastSpeedKmh = 0.0;
  double get currentSpeedKmh => _lastSpeedKmh;

  StreamSubscription? _gpsSub;
  StreamSubscription? _imuSub;

  Future<void> start() async {
    _gpsSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1,
      ),
    ).listen((Position position) {
      _lastSpeedKmh = position.speed * 3.6; // m/s to km/h
      _gpsController.add(GpsPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        speed: _lastSpeedKmh,
        timestamp: position.timestamp,
      ));
    });

    _imuSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      _imuController.add(ImuSample(
        ax: event.x,
        ay: event.y,
        az: event.z,
        timestamp: DateTime.now(),
      ));
    });
  }

  void stop() {
    _gpsSub?.cancel();
    _imuSub?.cancel();
  }
}
