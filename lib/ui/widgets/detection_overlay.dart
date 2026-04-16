import 'package:flutter/material.dart';
import '../theme/drivox_theme.dart';
import '../../models/detection_result.dart';

class DetectionOverlay extends StatelessWidget {
  final DetectionResult? result;

  const DetectionOverlay({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: DetectionPainter(result: result),
    );
  }
}

class DetectionPainter extends CustomPainter {
  final DetectionResult? result;

  DetectionPainter({this.result});

  @override
  void paint(Canvas canvas, Size size) {
    if (result == null) return;

    final boxPaint = Paint()
      ..color = DrivoxTheme.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final lanePaint = Paint()
      ..color = DrivoxTheme.blue.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    // Draw mock bounding boxes for visualization
    for (var box in result!.boxes) {
      // In a real app, boxes would contain [x, y, w, h] normalized
      final rect = Rect.fromLTWH(
        box[0] * size.width,
        box[1] * size.height,
        box[2] * size.width,
        box[3] * size.height,
      );
      canvas.drawRect(rect, boxPaint);
    }

    // Draw mock lanes
    // In a real app, lanePoints would contain polynomial coefficients or points
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
