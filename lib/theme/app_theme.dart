import 'package:flutter/material.dart';

abstract final class VeloceTheme {
  static const Color background = Color(0xFF0C0D10);
  static const Color surface = Color(0xFF17191E);
  static const Color surfaceRaised = Color(0xFF202228);
  static const Color line = Color(0xFF31343C);
  static const Color primary = Color(0xFFF04E51);
  static const Color text = Color(0xFFF4F4F6);
  static const Color muted = Color(0xFFA5A8B2);

  static ThemeData get dark {
    final colors = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: text,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32, height: 1.06, letterSpacing: -1.2,
          fontWeight: FontWeight.w700, color: text,
        ),
        titleLarge: TextStyle(
          fontSize: 21, height: 1.15, letterSpacing: -.35,
          fontWeight: FontWeight.w700, color: text,
        ),
        titleMedium: TextStyle(
          fontSize: 16, height: 1.2, fontWeight: FontWeight.w600, color: text,
        ),
        bodyMedium: TextStyle(fontSize: 14, height: 1.35, color: muted),
        bodySmall: TextStyle(fontSize: 12, height: 1.35, color: muted),
        labelMedium: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .25, color: muted,
        ),
      ),
      iconTheme: const IconThemeData(color: text),
    );
  }
}
