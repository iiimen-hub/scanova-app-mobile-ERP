import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/language_provider.dart';

class TranslatedText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TranslatedText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  State<TranslatedText> createState() => _TranslatedTextState();
}

class _TranslatedTextState extends State<TranslatedText> {
  String _translatedText = '';
  String _lastLanguage = '';
  String _lastOriginalText = '';

  @override
  void initState() {
    super.initState();
    _translatedText = widget.text;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTranslation(listen: true);
  }

  @override
  void didUpdateWidget(TranslatedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _updateTranslation(listen: false);
    }
  }

  void _updateTranslation({required bool listen}) {
    final provider = Provider.of<LanguageProvider>(context, listen: listen);
    if (provider.currentLanguage == _lastLanguage && widget.text == _lastOriginalText) {
      return;
    }

    _lastLanguage = provider.currentLanguage;
    _lastOriginalText = widget.text;

    if (provider.currentLanguage == 'fr') {
      _translatedText = widget.text;
      return;
    }

    provider.translate(widget.text).then((translated) {
      if (mounted) {
        setState(() {
          _translatedText = translated;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _translatedText,
      style: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
    );
  }
}
