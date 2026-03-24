import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF0A0F1C);
  static const Color surface = Color(0xFF141C2E);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color neonBlue = Color(0xFF4DA3FF);
  static const Color neonPink = Color(0xFFFF4FD8);
  static const Color neonPurple = Color(0xFF8D5CFF);
  static const Color neonOrange = Color(0xFFFF8A3D);

  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: base.colorScheme.copyWith(
        surface: surface,
        primary: neonBlue,
        secondary: neonPink,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
    );
  }
}
