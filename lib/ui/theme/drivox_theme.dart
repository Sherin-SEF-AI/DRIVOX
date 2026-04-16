import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DrivoxTheme {
  // Surfaces
  static const bg        = Color(0xFF0A0A0A);
  static const surface   = Color(0xFF111111);
  static const surfaceHi = Color(0xFF1A1A1A);
  static const border    = Color(0xFF2A2A2A);

  // Text
  static const textPrimary   = Color(0xFFE8E8E8);
  static const textSecondary = Color(0xFF888888);
  static const textTertiary  = Color(0xFF444444);

  // Signal colors — used sparingly, earned
  static const amber  = Color(0xFFF5A623);  // WARNING
  static const red    = Color(0xFFE53935);  // CRITICAL
  static const green  = Color(0xFF1DB954);  // GPS lock / recording active
  static const blue   = Color(0xFF378ADD);  // Informational chip

  // Motion — binary snaps, no easing curves
  static const snapDuration = Duration(milliseconds: 80);
  static const revealDuration = Duration(milliseconds: 120);
  // No AnimationCurve.easeInOut — use Curves.linear only

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      primaryColor: green,
      colorScheme: const ColorScheme.dark(
        primary: green,
        surface: surface,
        secondary: blue,
        error: red,
      ),
      textTheme: GoogleFonts.ibmPlexSansTextTheme().apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static TextStyle monoStyle({double fontSize = 12, Color? color}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      color: color ?? textPrimary,
      letterSpacing: 0.5,
    );
  }

  static TextStyle sansStyle({double fontSize = 12, Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.ibmPlexSans(
      fontSize: fontSize,
      color: color ?? textPrimary,
      fontWeight: fontWeight,
    );
  }
}
