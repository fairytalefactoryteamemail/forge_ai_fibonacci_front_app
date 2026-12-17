import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends ChangeNotifier {
  String _languageCode = 'en'; // فقط برای متن‌ها، نه برای locale
  String get languageCode => _languageCode;

  LanguageController() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = prefs.getString('language') ?? 'en';
    notifyListeners();
  }

  Future<void> setLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);
    _languageCode = langCode;
    notifyListeners();
  }

  void toggleLanguage() {
    final newLang = _languageCode == 'en' ? 'fa' : 'en';
    setLanguage(newLang);
  }
}