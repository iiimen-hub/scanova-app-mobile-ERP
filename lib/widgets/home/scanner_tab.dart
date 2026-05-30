import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../main.dart';
import '../../models/invoice_data.dart';
import '../../service/ocr_service.dart';
import '../../theme/wave_header.dart';
import '../translated_text.dart';
import 'lecture_tab.dart';

class ScannerTab extends StatefulWidget {
  const ScannerTab({super.key});

  @override
  State<ScannerTab> createState() => _ScannerTabState();
}

class _ScannerTabState extends State<ScannerTab> {
  final ImagePicker _picker = ImagePicker();
  final OcrService _ocrService = OcrService();
  bool _isProcessing = false;
  File? _previewImage;

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (photo != null) {
      _processImage(File(photo.path));
    }
  }

  Future<void> _pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (image != null) {
      _processImage(File(image.path));
    }
  }

  Future<void> _processImage(File imageFile) async {
    setState(() {
      _isProcessing = true;
      _previewImage = imageFile;
    });

    try {
      final InvoiceData data = await _ocrService.processImage(imageFile);


      if (!mounted) return;
      setState(() => _isProcessing = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LectureTab(
            invoiceData: data,
            imageFile: imageFile,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TranslatedText('Erreur OCR : ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundLight,
      body: Column(
        children: [
          const WaveHeader(
            height: 140,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                child: Row(
                  children: [
                    Icon(Icons.document_scanner, color: Colors.white, size: 28),
                    SizedBox(width: 12),
                    TranslatedText(
                      'Scanner une facture',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _isProcessing ? _buildProcessingView() : _buildScannerView(),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_previewImage != null)
            Container(
              width: 260,
              height: 340,
              margin: const EdgeInsets.only(bottom: 32),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kCrimson, width: 2),
                image: DecorationImage(
                  image: FileImage(_previewImage!),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.black.withOpacity(0.4),
                ),
              ),
            ),
          const SizedBox(height: 16),
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              color: kCrimson,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 24),
          const TranslatedText(
            'Analyse en cours...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: kTextDark,
            ),
          ),
          const SizedBox(height: 8),
          const TranslatedText(
            'Extraction des données de la facture',
            style: TextStyle(color: kTextGrey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerView() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 32),
          // ── Viewfinder frame ──
          Container(
            width: 300,
            height: 400,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kCrimson, width: 2),
            ),
            child: Stack(
              children: [
                if (_previewImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      _previewImage!,
                      width: 300,
                      height: 400,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, color: Colors.white54, size: 48),
                        SizedBox(height: 16),
                        TranslatedText(
                          'Prenez une photo\nou choisissez une image',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                Positioned(top: 20, left: 20, child: _buildCorner(top: true, left: true)),
                Positioned(top: 20, right: 20, child: _buildCorner(top: true, left: false)),
                Positioned(bottom: 20, left: 20, child: _buildCorner(top: false, left: true)),
                Positioned(bottom: 20, right: 20, child: _buildCorner(top: false, left: false)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const TranslatedText(
            'Pointez vers la facture',
            style: TextStyle(
              color: kTextDark,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: TranslatedText(
              'Prenez une photo nette de la facture ou du reçu pour extraire automatiquement les données',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 13, height: 1.4),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCircleButton(
                icon: Icons.photo_library,
                label: 'Galerie',
                onTap: _pickFromGallery,
                isPrimary: false,
              ),
              const SizedBox(width: 24),
              _buildCircleButton(
                icon: Icons.camera_alt,
                label: 'Photo',
                onTap: _takePhoto,
                isPrimary: true,
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: isPrimary ? 72 : 56,
            height: isPrimary ? 72 : 56,
            decoration: BoxDecoration(
              color: isPrimary ? kCrimson : Colors.white,
              shape: BoxShape.circle,
              border: isPrimary ? null : Border.all(color: kBorder, width: 2),
              boxShadow: [
                BoxShadow(
                  color: (isPrimary ? kCrimson : Colors.black).withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: isPrimary ? Colors.white : kTextDark,
              size: isPrimary ? 32 : 24,
            ),
          ),
        ),
        const SizedBox(height: 8),
        TranslatedText(
          label,
          style: TextStyle(
            color: isPrimary ? kCrimson : kTextGrey,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
          bottom: !top ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
          left: left ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
          right: !left ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
        ),
      ),
    );
  }
}
