import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/invoice_data.dart';

class OcrService {
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  Future<InvoiceData> processImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final RecognizedText recognizedText =
        await _textRecognizer.processImage(inputImage);

    final String fullText = recognizedText.text;

    return _parseInvoiceText(fullText);
  }

  void dispose() {
    _textRecognizer.close();
  }

  InvoiceData _parseInvoiceText(String rawText) {
    print('Raw OCR Text:\n$rawText');
    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    String supplier = _extractSupplier(lines);
    String date = _extractDate(rawText);
    String totalAmount = _extractTotal(rawText, lines);
    List<InvoiceItem> items = _extractItems(lines);

    return InvoiceData(
      supplier: supplier,
      date: date,
      totalAmount: totalAmount,
      items: items,
      rawText: rawText,
    );
  }

  String _extractSupplier(List<String> lines) {
    final skipPatterns = RegExp(
      r'(facture|invoice|reçu|receipt|date|total|tva|ht|ttc|n°|numero|qte|qty|montant|prix|unitaire|désignation)',
      caseSensitive: false,
    );
    final datePattern = RegExp(r'\d{1,2}[/\-.]\d{1,2}[/\-.]\d{2,4}');
    final amountPattern = RegExp(r'^\d+[\.,]\d{2,3}$');

    for (final line in lines) {
      if (line.length < 3) continue;
      if (skipPatterns.hasMatch(line)) continue;
      if (datePattern.hasMatch(line)) continue;
      if (amountPattern.hasMatch(line)) continue;
      return line;
    }
    return 'Fournisseur inconnu';
  }

  String _extractDate(String text) {
    final dateRegex = RegExp(r'(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})');
    final match = dateRegex.firstMatch(text);
    if (match != null) {
      return match.group(0) ?? '';
    }
    return '';
  }

  String _extractTotal(String rawText, List<String> lines) {

    // Ajoute ce debug
for (int i = 0; i < lines.length; i++) {
  print('[$i] ${lines[i]}');
}
    final totalLineRegex = RegExp(
      r'total\s*:?\s*([\d\s]+[\.,]\d{2,3})',
      caseSensitive: false,
    );
    final totalMatch = totalLineRegex.firstMatch(rawText);
    if (totalMatch != null) {
      return _cleanAmount(totalMatch.group(1) ?? '');
    }

    final amountRegex = RegExp(r'(\d[\d\s]*[\.,]\d{2,3})');
    double maxAmount = 0;
    String maxStr = '';
    for (final match in amountRegex.allMatches(rawText)) {
      final raw = match.group(1) ?? '';
      final cleaned = raw.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
      final value = double.tryParse(cleaned) ?? 0;
      if (value > maxAmount) {
        maxAmount = value;
        maxStr = raw.trim();
      }
    }
    return maxStr.isNotEmpty ? _cleanAmount(maxStr) : '';
  }

  String _cleanAmount(String raw) {
    return raw.replaceAll(RegExp(r'\s'), '').trim();
  }

 List<InvoiceItem> _extractItems(List<String> lines) {
  final items = <InvoiceItem>[];

  final skipRegex = RegExp(
    r'(tva|bht|ht|ttc|timbre|net|montant|p\.u|durée|heure|unité|facture|arrêtée|sfax|rc\.|téléphone|télécopie|e-mail|m\.f|date|reçu|{|@|n°|quatre|deux|trois|cinq|six|sept|huit|neuf|dix|mille|dinars|millimes)',
    caseSensitive: false,
  );

  // 1. Extraire le nom (lignes après Désignation jusqu'à un keyword)
  int designationIndex = lines.indexWhere((l) =>
      l.toLowerCase().contains('désignation'));
  if (designationIndex == -1) return items;

  String name = '';
  for (int i = designationIndex + 1; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    if (skipRegex.hasMatch(line)) break; // stop au premier mot clé
    if (RegExp(r'^\d').hasMatch(line)) break; // stop si commence par un chiffre
    name += (name.isEmpty ? '' : ' ') + line;
  }

  // 2. Extraire la quantité (ligne après Durée si elle existe)
  String quantity = '1';
  int dureeIndex = lines.indexWhere((l) =>
      l.toLowerCase().trim() == 'durée', designationIndex);
  if (dureeIndex != -1 && dureeIndex + 1 < lines.length) {
    final nextLine = lines[dureeIndex + 1].trim();
    if (RegExp(r'^\d+$').hasMatch(nextLine)) {
      quantity = nextLine;
    }
  }

  // 3. Extraire le prix (ligne après P.U HT)
  String price = '';
  int puIndex = lines.indexWhere((l) =>
      RegExp(r'p\.u\s*ht', caseSensitive: false).hasMatch(l), designationIndex);
  if (puIndex != -1 && puIndex + 1 < lines.length) {
    price = lines[puIndex + 1].trim();
  }

  if (name.isNotEmpty && price.isNotEmpty) {
    items.add(InvoiceItem(name: name, quantity: quantity, price: price));
  }

  return items;
}
}
