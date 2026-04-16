import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/drivox_state.dart';
import '../theme/drivox_theme.dart';

class DrivoxStatusBar extends StatelessWidget {
  const DrivoxStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildRecordingIndicator(context),
          const Spacer(),
          _buildGpsIndicator(context),
          const SizedBox(width: 16),
          _buildSpeedLimitChip(context),
        ],
      ),
    );
  }

  Widget _buildRecordingIndicator(BuildContext context) {
    final isRecording = context.watch<DrivoxState>().isRecording;
    return Row(
      children: [
        Icon(
          Icons.circle,
          size: 10,
          color: isRecording ? DrivoxTheme.red : DrivoxTheme.textTertiary,
        ),
        const SizedBox(width: 8),
        Text(
          isRecording ? '● REC 00:00:00' : '● IDLE',
          style: DrivoxTheme.monoStyle(
            fontSize: 12,
            color: isRecording ? DrivoxTheme.textPrimary : DrivoxTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildGpsIndicator(BuildContext context) {
    final hasGps = context.watch<DrivoxState>().hasGpsLock;
    return Text(
      '[GPS ◆]',
      style: DrivoxTheme.monoStyle(
        fontSize: 12,
        color: hasGps ? DrivoxTheme.green : DrivoxTheme.textTertiary,
      ),
    );
  }

  Widget _buildSpeedLimitChip(BuildContext context) {
    final limit = context.watch<DrivoxState>().speedLimit;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: DrivoxTheme.surface,
        border: Border.all(color: DrivoxTheme.border),
      ),
      child: Text(
        'SPEED LIMIT ${limit ?? "--"}',
        style: DrivoxTheme.sansStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
