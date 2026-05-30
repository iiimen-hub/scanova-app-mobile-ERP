import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationService {
  // Translate from French (base language of the app) to target language
  static Future<String> translate(String text, String targetLanguageCode) async {
    if (targetLanguageCode == 'fr') return text; // Default language

    final targetLanguage = _getLanguageFromCode(targetLanguageCode);
    if (targetLanguage == null) return text; // Fallback to original

    final translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.french,
      targetLanguage: targetLanguage,
    );

    try {
      final translatedText = await translator.translateText(text);
      translator.close();
      return translatedText;
    } catch (e) {
      print('Translation error: $e');
      translator.close();
      return text;
    }
  }

  static Future<void> downloadModel(String languageCode) async {
    final language = _getLanguageFromCode(languageCode);
    if (language == null) return;
    
    final modelManager = OnDeviceTranslatorModelManager();
    final bool isDownloaded = await modelManager.isModelDownloaded(language.bcpCode);
    
    if (!isDownloaded) {
      await modelManager.downloadModel(language.bcpCode);
    }
  }
  
  static Future<bool> isModelDownloaded(String languageCode) async {
    final language = _getLanguageFromCode(languageCode);
    if (language == null) return true; 
    
    final modelManager = OnDeviceTranslatorModelManager();
    return await modelManager.isModelDownloaded(language.bcpCode);
  }

  static TranslateLanguage? _getLanguageFromCode(String code) {
    switch (code) {
      case 'fr':
        return TranslateLanguage.french;
      case 'en':
        return TranslateLanguage.english;
      case 'ar':
        return TranslateLanguage.arabic;
      default:
        return null;
    }
  }
}
