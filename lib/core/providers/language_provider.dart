import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  Locale _locale = const Locale('en'); // English as default

  Locale get locale => _locale;

  bool get isEnglish => _locale.languageCode == 'en';

  bool get isArabic => _locale.languageCode == 'ar';

  LanguageProvider() {
    _loadSavedLanguage();
  }

  // Load saved language from SharedPreferences
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString('language_code') ?? 'en';
      _locale = Locale(languageCode);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading language: $e');
    }
  }

  // Change language
  Future<void> changeLanguage(String languageCode) async {
    try {
      if (languageCode == _locale.languageCode) return;

      _locale = Locale(languageCode);

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', languageCode);

      notifyListeners();
    } catch (e) {
      debugPrint('Error changing language: $e');
    }
  }

  // Toggle between English and Arabic
  Future<void> toggleLanguage() async {
    final newLanguage = isEnglish ? 'ar' : 'en';
    await changeLanguage(newLanguage);
  }
}
