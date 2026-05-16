import 'package:flutter/material.dart';
import '../../main.dart';
import '../../theme/wave_header.dart';
import '../primary_button.dart';

class LectureTab extends StatelessWidget {
  const LectureTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundLight,
      appBar: AppBar(
        backgroundColor: kCrimson,
        elevation: 0,
        title: const Text('Résultat OCR', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          const WaveHeader(
            height: 80,
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Analyse automatiquement...',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: kBorder),
                    ),
                    child: Column(
                      children: [
                        const Text('MONTANT TOTAL', style: TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text('1 340,00 DT', style: TextStyle(color: kCrimson, fontSize: 32, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('3 articles - TVA incluse', style: TextStyle(color: kTextDark.withOpacity(0.6), fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('ARTICLES DÉTECTÉS', style: TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildArticleItem('Écran 24" Full HD', 'Qté: 1', '890 DT'),
                        _buildArticleItem('Souris sans fil', 'Qté: 2', '150 DT'),
                        _buildArticleItem('Clavier mécanique', 'Qté: 1', '300 DT'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kTextDark,
                            side: const BorderSide(color: kBorder),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Rejeter'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Valider',
                          onTap: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Facture validée avec succès!')),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleItem(String name, String qty, String price) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: kCrimson.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.inventory_2, color: kCrimson, size: 20),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: kTextDark)),
                  Text(qty, style: const TextStyle(color: kTextGrey, fontSize: 12)),
                ],
              ),
            ],
          ),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold, color: kTextDark)),
        ],
      ),
    );
  }
}
