import 'package:flutter/material.dart';

class AppThemeData {
  final Color background;
  final Color surface;
  final Color primary;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;

  const AppThemeData({
    required this.background,
    required this.surface,
    required this.primary,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
  });

  static const dark = AppThemeData(
    background: Color(0xFF0D1117),
    surface: Color(0xFF161B22),
    primary: Color(0xFF58A6FF),
    textPrimary: Color(0xFFC9D1D9),
    textSecondary: Color(0xFF8B949E),
    border: Color(0xFF30363D),
  );
}