import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/drivox_state.dart';
import '../theme/drivox_theme.dart';

class SpeedReadout extends StatelessWidget {
  const SpeedReadout({super.key});

  @override
  Widget build(BuildContext context) {
    final speed = context.watch<DrivoxState>().currentSpeed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              speed.toInt().toString().padLeft(2, '0'),
              style: DrivoxTheme.monoStyle(
                fontSize: 96,
                color: DrivoxTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'km/h',
              style: DrivoxTheme.monoStyle(
                fontSize: 24,
                color: DrivoxTheme.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
