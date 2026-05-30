import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../theme/language_provider.dart';
import '../../theme/wave_header.dart';
import '../translated_text.dart';

class StockTab extends StatefulWidget {
  const StockTab({super.key});

  @override
  State<StockTab> createState() => _StockTabState();
}

class _StockTabState extends State<StockTab> {
  final TextEditingController _searchController = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference? get _stockCollection {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('stock');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openScanner() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => BarcodeScannerModal(
        onScanned: (barcode) => Navigator.pop(context, barcode),
      ),
    );
    if (result != null) _handleScannedBarcode(result);
  }

  Future<void> _handleScannedBarcode(String barcode) async {
    final collection = _stockCollection;
    if (collection == null) return;
    final query = await collection
        .where('ref', isEqualTo: barcode)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final currentQty = doc['quantity'] as int;
      await collection.doc(doc.id).update({'quantity': currentQty + 1});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: TranslatedText('✓ ${doc['name']} - Quantité: ${currentQty + 1}'),
        backgroundColor: kSuccess,
        duration: const Duration(seconds: 2),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const TranslatedText('❌ Produit non trouvé — ajoutez-le manuellement'),
        backgroundColor: kCrimson,
        duration: const Duration(seconds: 3),
      ));
    }
  }

  void _showAddProductDialog({String barcode = ''}) {
    final nameCtrl = TextEditingController();
    final refCtrl = TextEditingController(text: barcode);
    final qtyCtrl = TextEditingController(text: '1');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TranslatedText('Nouveau produit',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kTextDark)),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: Provider.of<LanguageProvider>(context, listen: false).translateSync('Nom du produit'),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: refCtrl,
              decoration: InputDecoration(
                labelText: Provider.of<LanguageProvider>(context, listen: false).translateSync('Référence'),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: Provider.of<LanguageProvider>(context, listen: false).translateSync('Quantité initiale'),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kCrimson,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  if (nameCtrl.text.isEmpty || refCtrl.text.isEmpty) return;

                  // Vérifier si la ref existe déjà
                  final collection = _stockCollection;
                  if (collection == null) return;
                  final existing = await collection
                      .where('ref', isEqualTo: refCtrl.text.trim())
                      .limit(1)
                      .get();

                  if (existing.docs.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: const TranslatedText('❌ Cette référence existe déjà'),
                      backgroundColor: kCrimson,
                    ));
                    return;
                  }

                  await collection.add({
                    'name': nameCtrl.text.trim(),
                    'ref': refCtrl.text.trim(),
                    'quantity': int.tryParse(qtyCtrl.text) ?? 1,
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: TranslatedText('✓ ${nameCtrl.text} ajouté au stock'),
                    backgroundColor: kSuccess,
                  ));
                },
                child: const TranslatedText('Ajouter au stock',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQrCode(String name, String ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(name,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kTextDark)),
            const SizedBox(height: 4),
            Text(ref,
                style: const TextStyle(color: kTextGrey, fontSize: 14)),
            const SizedBox(height: 24),
            QrImageView(
              data: ref,
              size: 220,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 8),
            const TranslatedText(
              'Ce QR code contient la référence du produit',
              style: TextStyle(color: kTextGrey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kCrimson,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const TranslatedText('Fermer',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(int quantity) {
    if (quantity == 0) return kCrimson;
    if (quantity < 10) return kWarning;
    return kSuccess;
  }

  List<QueryDocumentSnapshot> _filterItems(
      List<QueryDocumentSnapshot> docs, String query) {
    if (query.isEmpty) return docs;
    return docs.where((doc) {
      final name = (doc['name'] as String).toLowerCase();
      final ref = (doc['ref'] as String).toLowerCase();
      return name.contains(query.toLowerCase()) ||
          ref.contains(query.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final collection = _stockCollection;
    if (collection == null) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: kCrimson,
        onPressed: () => _showAddProductDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          WaveHeader(
            height: 220,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TranslatedText('Gérer votre Stock',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: Provider.of<LanguageProvider>(context).translateSync('Rechercher un produit...'),
                              hintStyle: const TextStyle(color: kTextGrey),
                              prefixIcon: const Icon(Icons.search, color: kTextGrey),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(vertical: 0),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide.none),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _openScanner,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2))],
                            ),
                            child: const Icon(Icons.qr_code_2,
                                color: kCrimson, size: 24),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: collection.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erreur: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 64, color: kTextGrey),
                        SizedBox(height: 16),
                        TranslatedText('Aucun produit en stock',
                            style: TextStyle(color: kTextGrey, fontSize: 16)),
                        SizedBox(height: 8),
                        TranslatedText('Appuyez sur + pour ajouter',
                            style: TextStyle(color: kTextGrey, fontSize: 13)),
                      ],
                    ),
                  );
                }
                final filtered = _filterItems(
                    snapshot.data!.docs, _searchController.text);
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final quantity = item['quantity'] as int;
                    return _buildStockItem(
                        item['name'], item['ref'], quantity,
                        _getStatusColor(quantity));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockItem(
      String name, String ref, int stock, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _showQrCode(name, ref),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: kBackgroundLight,
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.qr_code, color: kTextDark),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: kTextDark)),
                const SizedBox(height: 4),
                Text(ref,
                    style: const TextStyle(color: kTextGrey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$stock',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: statusColor)),
              TranslatedText('en stock',
                  style: TextStyle(
                      color: statusColor.withOpacity(0.8), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

class BarcodeScannerModal extends StatefulWidget {
  final Function(String) onScanned;
  const BarcodeScannerModal({super.key, required this.onScanned});

  @override
  State<BarcodeScannerModal> createState() => _BarcodeScannerModalState();
}

class _BarcodeScannerModalState extends State<BarcodeScannerModal> {
  CameraController? _cameraController;
  final BarcodeScanner _barcodeScanner = BarcodeScanner();
  bool _isScanning = false;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();
      if (mounted) setState(() => _isCameraInitialized = true);
      _scanLoop();
    } catch (e) {
      print('Camera init error: $e');
    }
  }

  Future<void> _scanLoop() async {
    while (mounted && !_isScanning) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted || _isScanning) break;
      await _scanOnce();
    }
  }

  Future<void> _scanOnce() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized) return;
    if (_isScanning) return;

    try {
      final file = await _cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(file.path);
      final barcodes = await _barcodeScanner.processImage(inputImage);
      File(file.path).deleteSync();

      if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
        _isScanning = true;
        widget.onScanned(barcodes.first.rawValue!);
      }
    } catch (e) {
      print('Scan error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _barcodeScanner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: const Center(
            child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const TranslatedText('Scanner un produit',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 28),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                CameraPreview(_cameraController!),
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(color: kCrimson, width: 3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: TranslatedText(
                      'Alignez le code-barres ou QR code',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7), fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}