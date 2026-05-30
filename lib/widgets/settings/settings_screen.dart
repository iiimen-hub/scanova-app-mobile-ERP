import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/language_provider.dart';
import '../translated_text.dart';
import '../../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const TranslatedText(
          'Paramètres',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: kCrimson,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: TranslatedText(
                  'Langue de l\'application',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kCrimson,
                  ),
                ),
              ),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: kBorder),
                ),
                child: Column(
                  children: [
                    _buildLanguageTile(
                      context,
                      'Français',
                      'fr',
                      '🇫🇷',
                      languageProvider,
                    ),
                    const Divider(height: 1),
                    _buildLanguageTile(
                      context,
                      'Anglais',
                      'en',
                      '🇺🇸',
                      languageProvider,
                    ),
                    const Divider(height: 1),
                    _buildLanguageTile(
                      context,
                      'Arabe',
                      'ar',
                      '🇹🇳',
                      languageProvider,
                    ),
                  ],
                ),
              )
            ],
          ),
          
          if (languageProvider.isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: kCrimson),
                        SizedBox(height: 16),
                        TranslatedText(
                          'Téléchargement du modèle de langue en cours...',
                          style: TextStyle(fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    String title,
    String code,
    String flag,
    LanguageProvider provider,
  ) {
    final isSelected = provider.currentLanguage == code;
    
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: TranslatedText(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? kCrimson : kTextDark,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: kCrimson)
          : null,
      onTap: () {
        provider.changeLanguage(code);
      },
    );
  }
}
