import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/language_provider.dart';
import '../../main.dart';
import 'dashboard_tab.dart';
import 'scanner_tab.dart';
import 'stock_tab.dart';
import 'admin_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void setIndex(int index) {
    setState(() => _currentIndex = index);
  }

  final List<Widget> _tabs = [
    const DashboardTab(),
    const ScannerTab(),
    const StockTab(),
    const AdminTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() => _currentIndex = index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: kCrimson,
          unselectedItemColor: kTextGrey,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              activeIcon: const Icon(Icons.dashboard),
              label: languageProvider.translateSync('Dashboard'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.document_scanner_outlined),
              activeIcon: const Icon(Icons.document_scanner),
              label: languageProvider.translateSync('Scanner'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.inventory_2_outlined),
              activeIcon: const Icon(Icons.inventory_2),
              label: languageProvider.translateSync('Stock'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.people_outline),
              activeIcon: const Icon(Icons.people),
              label: languageProvider.translateSync('Admin'),
            ),
          ],
        ),
      ),
    );
  }
}
