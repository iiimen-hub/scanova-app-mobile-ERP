import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../service/translation_service.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'fr'; // Default language
  bool _isLoading = false;

  String get currentLanguage => _currentLanguage;
  bool get isLoading => _isLoading;

  LanguageProvider() {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('language_code') ?? 'fr';
    notifyListeners();
  }

  Future<void> changeLanguage(String languageCode) async {
    if (_currentLanguage == languageCode) return;

    _isLoading = true;
    notifyListeners();

    if (languageCode != 'fr') {
      await TranslationService.downloadModel(languageCode);
    }

    _currentLanguage = languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', languageCode);

    _isLoading = false;
    notifyListeners();
  }

  final Map<String, String> _cache = {};

  Future<String> translate(String text) async {
    if (_currentLanguage == 'fr') return text;
    
    final cacheKey = '${_currentLanguage}_$text';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    final translated = await TranslationService.translate(text, _currentLanguage);
    _cache[cacheKey] = translated;
    return translated;
  }

  String translateSync(String text) {
    if (_currentLanguage == 'fr') return text;

    final cacheKey = '${_currentLanguage}_$text';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    // Trigger translation and notify listeners when it's done to rebuild with new translation
    translate(text).then((translated) {
      notifyListeners();
    });

    return text; // Fallback to original text until translated
  }
}
