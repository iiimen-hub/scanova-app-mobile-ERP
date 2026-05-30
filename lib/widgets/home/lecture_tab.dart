import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../models/invoice_data.dart';
import '../../theme/language_provider.dart';
import '../primary_button.dart';
import '../translated_text.dart';

class LectureTab extends StatefulWidget {
  final InvoiceData invoiceData;
  final File? imageFile;

  const LectureTab({
    super.key,
    required this.invoiceData,
    this.imageFile,
  });

  @override
  State<LectureTab> createState() => _LectureTabState();
}

class _LectureTabState extends State<LectureTab>
    with SingleTickerProviderStateMixin {
  late TextEditingController _supplierCtrl;
  late TextEditingController _dateCtrl;
  late TextEditingController _totalCtrl;
  late TextEditingController _rawTextCtrl;
  late List<_ItemControllers> _itemControllers;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final d = widget.invoiceData;
    _supplierCtrl = TextEditingController(text: d.supplier);
    _dateCtrl = TextEditingController(text: d.date);
    _totalCtrl = TextEditingController(text: d.totalAmount);
    _rawTextCtrl = TextEditingController(text: d.rawText);
    _itemControllers = d.items
        .map((i) => _ItemControllers(
              name: TextEditingController(text: i.name),
              qty: TextEditingController(text: i.quantity),
              price: TextEditingController(text: i.price),
            ))
        .toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _supplierCtrl.dispose();
    _dateCtrl.dispose();
    _totalCtrl.dispose();
    _rawTextCtrl.dispose();
    for (final c in _itemControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _itemControllers.add(_ItemControllers(
        name: TextEditingController(),
        qty: TextEditingController(text: '1'),
        price: TextEditingController(),
      ));
    });
  }

  void _removeItem(int index) {
    setState(() {
      _itemControllers[index].dispose();
      _itemControllers.removeAt(index);
    });
  }

  void _validate() async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('invoices')
        .add({
      'supplier': widget.invoiceData.supplier,
      'date': widget.invoiceData.date,
      'total': widget.invoiceData.totalAmount,
      'items': widget.invoiceData.items
          .map((e) => {
                'designation': e.name,
                'quantity': e.quantity,
                'price': e.price,
              })
          .toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TranslatedText('Facture validée avec succès !'),
        backgroundColor: kSuccess,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundLight,
      appBar: AppBar(
        backgroundColor: kCrimson,
        elevation: 0,
        title:
            const TranslatedText('Résultat OCR', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: Provider.of<LanguageProvider>(context).translateSync('Données extraites')),
            Tab(text: Provider.of<LanguageProvider>(context).translateSync('Texte brut')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildExtractedDataTab(),
          _buildRawTextTab(),
        ],
      ),
    );
  }

  Widget _buildExtractedDataTab() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (widget.imageFile != null)
                Container(
                  height: 160,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kBorder),
                    image: DecorationImage(
                      image: FileImage(widget.imageFile!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              _buildSectionTitle(context, 'INFORMATIONS FACTURE'),
              const SizedBox(height: 12),
              _buildCard([
                _buildEditableField(
                  context: context,
                  icon: Icons.store,
                  label: 'Fournisseur',
                  controller: _supplierCtrl,
                ),
                const Divider(height: 1, color: kBorder),
                _buildEditableField(
                  context: context,
                  icon: Icons.calendar_today,
                  label: 'Date',
                  controller: _dateCtrl,
                ),
                const Divider(height: 1, color: kBorder),
                _buildEditableField(
                  context: context,
                  icon: Icons.money,
                  label: 'Montant Total',
                  controller: _totalCtrl,
                  suffix: 'DT',
                ),
              ]),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle(
                      context, 'ARTICLES DÉTECTÉS (${_itemControllers.length})'),
                  IconButton(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add_circle, color: kCrimson),
                    tooltip: Provider.of<LanguageProvider>(context, listen: false).translateSync('Ajouter un article'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_itemControllers.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kBorder),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.info_outline, color: kTextGrey, size: 32),
                      SizedBox(height: 12),
                      TranslatedText(
                        'Aucun article détecté.\nAppuyez sur + pour en ajouter manuellement.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: kTextGrey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ...List.generate(_itemControllers.length, (index) {
                return _buildItemCard(index);
              }),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kTextDark,
                    side: const BorderSide(color: kBorder),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const TranslatedText('Rejeter'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: PrimaryButton(
                  label: Provider.of<LanguageProvider>(context).translateSync('Valider'),
                  onTap: _validate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRawTextTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, 'TEXTE RECONNU PAR OCR'),
          const SizedBox(height: 8),
          const TranslatedText(
            'Vous pouvez corriger le texte ci-dessous, puis re-parser.',
            style: TextStyle(color: kTextGrey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder),
              ),
              child: TextField(
                controller: _rawTextCtrl,
                maxLines: null,
                expands: true,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  fontFamily: 'monospace',
                  color: kTextDark,
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.all(16),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return TranslatedText(
      title,
      style: const TextStyle(
        color: kTextGrey,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildEditableField({
    required BuildContext context,
    required IconData icon,
    required String label,
    required TextEditingController controller,
    String? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kCrimson.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: kCrimson, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TranslatedText(label,
                    style: const TextStyle(
                        color: kTextGrey,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
                TextField(
                  controller: controller,
                  style: const TextStyle(
                    color: kTextDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                    suffixText: suffix,
                    suffixStyle: const TextStyle(
                      color: kTextGrey,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.edit, color: kTextGrey, size: 16),
        ],
      ),
    );
  }

  Widget _buildItemCard(int index) {
    final c = _itemControllers[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: kCrimson.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TranslatedText(
                  'Article ${index + 1}',
                  style: const TextStyle(
                    color: kCrimson,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _removeItem(index),
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInlineField(context, 'Nom', c.name),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInlineField(context, 'Qté', c.qty)),
              const SizedBox(width: 16),
              Expanded(child: _buildInlineField(context, 'Prix', c.price, suffix: 'DT')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInlineField(BuildContext context, String label, TextEditingController controller,
      {String? suffix}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: kTextDark, fontSize: 14),
      decoration: InputDecoration(
        labelText: Provider.of<LanguageProvider>(context, listen: false).translateSync(label),
        labelStyle: const TextStyle(color: kTextGrey, fontSize: 12),
        suffixText: suffix,
        suffixStyle: const TextStyle(color: kTextGrey, fontSize: 12),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kCrimson, width: 1.5),
        ),
        filled: true,
        fillColor: kBackgroundLight,
      ),
    );
  }
}

class _ItemControllers {
  final TextEditingController name;
  final TextEditingController qty;
  final TextEditingController price;

  _ItemControllers({
    required this.name,
    required this.qty,
    required this.price,
  });

  void dispose() {
    name.dispose();
    qty.dispose();
    price.dispose();
  }
}
