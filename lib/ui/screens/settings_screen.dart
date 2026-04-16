import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/settings_provider.dart';
import '../theme/drivox_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: DrivoxTheme.bg,
      appBar: AppBar(
        backgroundColor: DrivoxTheme.surface,
        title: Text('SETTINGS', style: DrivoxTheme.monoStyle(fontSize: 18)),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('RECORDING'),
          _buildSettingTile(
            context,
            'Loop duration',
            '${settings.loopDuration} minutes',
            onTap: () => _showPicker(
              context,
              'Loop duration',
              [1, 3, 5, 10],
              (val) => settings.setLoopDuration(val),
            ),
          ),
          _buildSettingTile(
            context,
            'Video resolution',
            settings.resolution,
            onTap: () => _showPicker(
              context,
              'Video resolution',
              ['720p', '1080p'],
              (val) => settings.setResolution(val),
            ),
          ),
          _buildSettingTile(
            context,
            'Bitrate',
            '${settings.bitrate} kbps',
            onTap: () => _showPicker(
              context,
              'Bitrate',
              [2000, 4000, 8000],
              (val) => settings.setBitrate(val),
            ),
          ),
          const Divider(),
          _buildSectionHeader('ALERTS'),
          _buildSettingTile(
            context,
            'FCW Threshold',
            '${settings.fcwThreshold}s',
            onTap: () => _showPicker(
              context,
              'FCW Threshold',
              [1.5, 2.0, 2.5, 3.0],
              (val) => settings.setFcwThreshold(val),
            ),
          ),
          SwitchListTile(
            title: Text('Haptic feedback', style: DrivoxTheme.sansStyle(fontSize: 14)),
            value: settings.hapticFeedback,
            onChanged: (val) => settings.setHapticFeedback(val),
            activeColor: DrivoxTheme.green,
          ),
          const Divider(),
          _buildSectionHeader('SYSTEM'),
          _buildSettingTile(
            context,
            'Storage limit',
            '${settings.storageLimit} GB',
            onTap: () => _showPicker(
              context,
              'Storage limit',
              [1.0, 2.0, 5.0, 10.0],
              (val) => settings.setStorageLimit(val),
            ),
          ),
          ListTile(
            title: Text('App version', style: DrivoxTheme.sansStyle(fontSize: 14)),
            trailing: Text('1.0.0', style: DrivoxTheme.monoStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: DrivoxTheme.monoStyle(fontSize: 12, color: DrivoxTheme.textSecondary),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, String title, String value, {VoidCallback? onTap}) {
    return ListTile(
      title: Text(title, style: DrivoxTheme.sansStyle(fontSize: 14)),
      trailing: Text(value, style: DrivoxTheme.monoStyle(fontSize: 12, color: DrivoxTheme.blue)),
      onTap: onTap,
    );
  }

  void _showPicker<T>(BuildContext context, String title, List<T> options, Function(T) onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: DrivoxTheme.surface,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(title.toUpperCase(), style: DrivoxTheme.monoStyle(fontSize: 14)),
              ),
              const Divider(),
              ...options.map((opt) => ListTile(
                title: Center(
                  child: Text(opt.toString(), style: DrivoxTheme.sansStyle(fontSize: 16)),
                ),
                onTap: () {
                  onSelected(opt);
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }
}
