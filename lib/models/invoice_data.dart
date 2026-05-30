class InvoiceData {
  String supplier;
  String date;
  String totalAmount;
  List<InvoiceItem> items;
  String rawText; 

  InvoiceData({
    this.supplier = '',
    this.date = '',
    this.totalAmount = '',
    List<InvoiceItem>? items,
    this.rawText = '',
  }) : items = items ?? [];
}

class InvoiceItem {
  String name;
  String quantity;
  String price;

  InvoiceItem({
    required this.name,
    this.quantity = '1',
    this.price = '',
  });
}
