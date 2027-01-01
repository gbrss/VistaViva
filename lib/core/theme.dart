import 'package:flutter/material.dart';

class Brand {
  static const night = Color(0xFF090B16);
  static const panel = Color(0xFF141830);
  static const violet = Color(0xFF7C5CFF);
  static const coral = Color(0xFFFF6B8B);
  static const aqua = Color(0xFF3CE0C8);
  static const gradient = LinearGradient(colors: [violet, coral]);
}

ThemeData buildTheme() => ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: Brand.night,
      colorScheme: ColorScheme.fromSeed(
          seedColor: Brand.violet,
          brightness: Brightness.dark,
          surface: Brand.panel),
    );
