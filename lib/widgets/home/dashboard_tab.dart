import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../main.dart';
import '../../theme/wave_header.dart';
import '../settings/settings_screen.dart';
import '../translated_text.dart';
import '../auth/login_screen.dart';
import 'home_screen.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  
  // Stock statistics
  int _totalProducts = 0;
  int _lowStockCount = 0;
  int _outOfStockCount = 0;
  int _totalQuantity = 0;
  
  // Invoice statistics
  int _totalInvoices = 0;
  double _totalRevenue = 0.0;
  double _averageInvoiceValue = 0.0;
  int _pendingInvoices = 0;
  int _paidInvoices = 0;
  
  // Sales statistics
  int _totalSalesThisMonth = 0;
  double _revenueThisMonth = 0.0;
  double _revenueLastMonth = 0.0;
  double _revenueGrowth = 0.0;
  
  // User info
  String _userName = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadStockStats();
    _loadInvoiceStats();
    _loadSalesStats();
  }

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          final data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            _userName = data['name'] ?? user.displayName ?? user.email?.split('@').first ?? 'Utilisateur';
          });
        } else {
          setState(() {
            _userName = user.displayName ?? user.email?.split('@').first ?? 'Utilisateur';
          });
        }
      } catch (e) {
        setState(() {
          _userName = user.displayName ?? user.email?.split('@').first ?? 'Utilisateur';
        });
      }
    }
  }

  void _loadStockStats() {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }
    
    final stockCollection = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('stock');
    
    stockCollection.snapshots().listen((snapshot) {
      int totalProducts = snapshot.docs.length;
      int lowStock = 0;
      int outOfStock = 0;
      int totalQty = 0;
      
      for (var doc in snapshot.docs) {
        final quantity = doc['quantity'] as int;
        totalQty += quantity;
        
        if (quantity == 0) {
          outOfStock++;
        } else if (quantity < 10) {
          lowStock++;
        }
      }
      
      setState(() {
        _totalProducts = totalProducts;
        _lowStockCount = lowStock;
        _outOfStockCount = outOfStock;
        _totalQuantity = totalQty;
      });
    });
  }

  void _loadInvoiceStats() {
    final user = _auth.currentUser;
    if (user == null) return;
    
    final invoicesCollection = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('invoices');
    
    invoicesCollection.snapshots().listen((snapshot) {
      int total = snapshot.docs.length;
      int pending = 0;
      int paid = 0;
      double totalRevenue = 0.0;
      
      for (var doc in snapshot.docs) {
        final status = doc['status'] as String? ?? 'pending';
        final amount = (doc['total'] ?? doc['amount'] ?? 0).toDouble();
        
        if (status == 'paid') {
          paid++;
          totalRevenue += amount;
        } else if (status == 'pending') {
          pending++;
        }
      }
      
      setState(() {
        _totalInvoices = total;
        _pendingInvoices = pending;
        _paidInvoices = paid;
        _totalRevenue = totalRevenue;
        _averageInvoiceValue = total > 0 ? totalRevenue / total : 0.0;
      });
    });
  }

  void _loadSalesStats() {
    final user = _auth.currentUser;
    if (user == null) return;
    
    final salesCollection = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('sales');
    
    salesCollection.snapshots().listen((snapshot) {
      final now = DateTime.now();
      final firstDayThisMonth = DateTime(now.year, now.month, 1);
      final firstDayLastMonth = DateTime(now.year, now.month - 1, 1);
      final lastDayLastMonth = DateTime(now.year, now.month, 0);
      
      int salesThisMonth = 0;
      double revenueThisMonth = 0.0;
      double revenueLastMonth = 0.0;
      
      for (var doc in snapshot.docs) {
        final date = (doc['date'] as Timestamp?)?.toDate();
        final amount = (doc['amount'] ?? doc['total'] ?? 0).toDouble();
        
        if (date != null) {
          if (date.isAfter(firstDayThisMonth)) {
            salesThisMonth++;
            revenueThisMonth += amount;
          } else if (date.isAfter(firstDayLastMonth) && date.isBefore(lastDayLastMonth)) {
            revenueLastMonth += amount;
          }
        }
      }
      
      double revenueGrowth = 0.0;
      if (revenueLastMonth > 0) {
        revenueGrowth = ((revenueThisMonth - revenueLastMonth) / revenueLastMonth) * 100;
      }
      
      setState(() {
        _totalSalesThisMonth = salesThisMonth;
        _revenueThisMonth = revenueThisMonth;
        _revenueLastMonth = revenueLastMonth;
        _revenueGrowth = revenueGrowth;
        _isLoading = false;
      });
    });
  }

  String _getInitials() {
    if (_userName.isEmpty) return '?';
    final parts = _userName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return _userName[0].toUpperCase();
  }

  void _navigateToScanner(BuildContext context) {
    final homeState = context.findAncestorStateOfType<HomeScreenState>();
    if (homeState != null) {
      homeState.setIndex(1);
    }
  }

  void _navigateToStock(BuildContext context) {
    final homeState = context.findAncestorStateOfType<HomeScreenState>();
    if (homeState != null) {
      homeState.setIndex(2);
    }
  }

  void _navigateToInvoices(BuildContext context) {
    // Navigate to invoices tab if exists
    final homeState = context.findAncestorStateOfType<HomeScreenState>();
    if (homeState != null) {
      // Adjust index based on your navigation
      // homeState.setIndex(3);
    }
  }

  void _showLowStockItems(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const TranslatedText('Produits en Stock Critique'),
        content: _lowStockCount == 0
            ? const TranslatedText('Aucun produit en stock critique.')
            : TranslatedText('Vous avez $_lowStockCount produit(s) avec moins de 10 unités en stock.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const TranslatedText('Fermer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToStock(context);
            },
            child: const TranslatedText('Voir les produits'),
          ),
        ],
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const SettingsScreen()),
      );
    }
  }

  void _showUserMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: kCrimson.withOpacity(0.1),
                    child: Text(
                      _getInitials(),
                      style: const TextStyle(
                        color: kCrimson,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          _auth.currentUser?.email ?? 'email@example.com',
                          style: const TextStyle(
                            color: kTextGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const TranslatedText('Mon profil'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const TranslatedText('Paramètres'),
              onTap: () {
                Navigator.pop(context);
                _navigateToSettings(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: kCrimson),
              title: const TranslatedText('Déconnexion', style: TextStyle(color: kCrimson)),
              onTap: () async {
                Navigator.pop(context);
                await _auth.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WaveHeader(
            height: 200,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              child: Text(
                                _getInitials(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const TranslatedText(
                                    'Bonjour,',
                                    style: TextStyle(color: Colors.white70, fontSize: 14),
                                  ),
                                  Text(
                                    _userName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showUserMenu(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.more_vert, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TranslatedText(
                  'STATISTIQUES DU STOCK',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: kTextGrey,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  // Row 1: Stock Overview
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'PRODUITS',
                          '$_totalProducts',
                          'Articles au total',
                          Icons.inventory,
                          kCrimson,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'QUANTITÉ TOTALE',
                          '$_totalQuantity',
                          'Articles en stock',
                          Icons.production_quantity_limits,
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Row 2: Stock Alerts
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'STOCK FAIBLE',
                          '$_lowStockCount',
                          'Moins de 10 unités',
                          Icons.warning_amber,
                          kWarning,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'RUPTURE',
                          '$_outOfStockCount',
                          'Articles épuisés',
                          Icons.error_outline,
                          kCrimson,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Row 3: Invoice Overview
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'FACTURES',
                          '$_totalInvoices',
                          'Factures totales',
                          Icons.receipt_long,
                          Colors.deepPurple,
                        ),
                      )
              
                    ],
                  )
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title, 
    String value, 
    String subtitle, 
    IconData icon, 
    Color color
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24, 
              fontWeight: FontWeight.bold, 
              color: kTextDark
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11, 
              fontWeight: FontWeight.bold, 
              color: kTextGrey
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: color),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, 
    String title, 
    IconData icon, 
    VoidCallback onTap
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: kCrimson.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kCrimson.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: kCrimson, size: 24),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                color: kCrimson,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}