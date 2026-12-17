import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class ThemeController extends ChangeNotifier {
  AppThemeData _current = AppThemeData.dark;
  AppThemeData get current => _current;

  double _textScale = 1.0; // مقدار پیش‌فرض (۱۰۰٪)
  double get textScale => _textScale;

  ThemeController() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_mode') ?? true;
    _current = isDark ? AppThemeData.dark : AppThemeData.dark;
    
    // بارگذاری ضریب فونت
    _textScale = prefs.getDouble('text_scale') ?? 1.0;
    
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    bool isDark = _current == AppThemeData.dark;
    await prefs.setBool('is_dark_mode', !isDark);
    _current = !isDark ? AppThemeData.dark : AppThemeData.dark;
    notifyListeners();
  }

  // متد جدید برای تغییر سایز فونت
  Future<void> updateTextScale(double scale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('text_scale', scale);
    _textScale = scale;
    notifyListeners();
  }
}