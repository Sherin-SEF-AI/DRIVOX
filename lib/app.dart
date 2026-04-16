import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/drivox_state.dart';
import 'state/settings_provider.dart';
import 'ui/theme/drivox_theme.dart';
import 'ui/screens/hud_screen.dart';

class DrivoxApp extends StatelessWidget {
  const DrivoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DrivoxState()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..init()),
      ],
      child: MaterialApp(
        title: 'DRIVOX',
        theme: DrivoxTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const HUDScreen(),
      ),
    );
  }
}
