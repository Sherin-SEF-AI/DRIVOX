class DetectionResult {
  final List<dynamic> boxes;
  final List<dynamic> lanePoints;
  final double ttcMs;
  final DateTime timestamp;
  final String? speedLimit;
  final double lateralOffset;

  DetectionResult({
    required this.boxes,
    required this.lanePoints,
    required this.ttcMs,
    required this.timestamp,
    this.speedLimit,
    this.lateralOffset = 0.0,
  });
}
