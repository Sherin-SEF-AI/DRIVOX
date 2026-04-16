import 'package:flutter/material.dart';
import '../theme/drivox_theme.dart';

enum AlertLevel { warning, critical }

class AlertBanner extends StatelessWidget {
  final AlertLevel level;
  final String message;

  const AlertBanner({
    super.key,
    required this.level,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = level == AlertLevel.critical ? DrivoxTheme.red : DrivoxTheme.amber;
    
    return Container(
      width: double.infinity,
      color: bgColor,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Center(
        child: Text(
          message.toUpperCase(),
          style: DrivoxTheme.sansStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ).copyWith(letterSpacing: 2.0),
        ),
      ),
    );
  }
}
