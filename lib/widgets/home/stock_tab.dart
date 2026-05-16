import 'package:flutter/material.dart';
import '../../main.dart';
import '../../theme/wave_header.dart';

class StockTab extends StatelessWidget {
  const StockTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        WaveHeader(
          height: 180,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Gérer votre Stock', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Rechercher un produit...',
                      hintStyle: const TextStyle(color: kTextGrey),
                      prefixIcon: const Icon(Icons.search, color: kTextGrey),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
   
      ],
    );
  }

  Widget _buildStockItem(String name, String ref, int stock, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: kBackgroundLight, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.qr_code, color: kTextDark),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kTextDark)),
                  const SizedBox(height: 4),
                  Text(ref, style: const TextStyle(color: kTextGrey, fontSize: 12)),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$stock', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: statusColor)),
              Text('en stock', style: TextStyle(color: statusColor.withOpacity(0.8), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}
