class Product {
  final String id;
  final String code;
  final String name;
  final String? barcode;
  final double nominalPrice;
  final double discountPercent;
  final int stockQuantity;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.code,
    required this.name,
    this.barcode,
    required this.nominalPrice,
    this.discountPercent = 0,
    required this.stockQuantity,
    this.imageUrl,
  });

  double get sellingPrice =>
      nominalPrice * (1 - discountPercent / 100);

  double get discountAmount =>
      nominalPrice * discountPercent / 100;
}
