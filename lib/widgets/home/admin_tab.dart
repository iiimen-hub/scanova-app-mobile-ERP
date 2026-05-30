import 'package:flutter/material.dart';
import '../../main.dart';
import '../../theme/wave_header.dart';
import '../translated_text.dart';

class AdminTab extends StatelessWidget {
  const AdminTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const WaveHeader(
          height: 140,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: TranslatedText('Gestion Utilisateurs', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const TranslatedText('UTILISATEURS ACTIFS', style: TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildUserItem('Emna Abbes', 'Admin', 'EA', kCrimson, true),
              _buildUserItem('Imen Fatnassi', 'Admin', 'IF', kCrimson, true),
              const SizedBox(height: 32),
              const TranslatedText('PERMISSIONS & RÔLES', style: TextStyle(color: kTextGrey, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildRoleCard('Admin', 'Accès total', Icons.admin_panel_settings, kCrimson)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildRoleCard('Employé', 'Scan & Stock', Icons.person, Colors.blue)),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserItem(String name, String role, String initials, Color avatarColor, bool isAdmin) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: avatarColor.withOpacity(0.2), child: Text(initials, style: TextStyle(color: avatarColor, fontWeight: FontWeight.bold))),
              const SizedBox(width: 16),
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kTextDark)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: isAdmin ? kCrimson : kBackgroundLight, borderRadius: BorderRadius.circular(20)),
            child: TranslatedText(role, style: TextStyle(color: isAdmin ? Colors.white : kTextGrey, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          TranslatedText(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          TranslatedText(subtitle, style: const TextStyle(color: kTextGrey, fontSize: 12)),
        ],
      ),
    );
  }
}
