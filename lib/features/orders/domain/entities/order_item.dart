import 'product.dart';

class OrderItem {
  final Product product;
  final int quantity;
  final double? customDiscountPercent;

  const OrderItem({
    required this.product,
    required this.quantity,
    this.customDiscountPercent,
  });

  double get discountPercent =>
      customDiscountPercent ?? product.discountPercent;

  double get unitPrice =>
      product.nominalPrice * (1 - discountPercent / 100);

  double get subtotal => unitPrice * quantity;

  double get discountTotal =>
      (product.nominalPrice * discountPercent / 100) * quantity;

  OrderItem copyWith({
    int? quantity,
    double? customDiscountPercent,
  }) {
    return OrderItem(
      product: product,
      quantity: quantity ?? this.quantity,
      customDiscountPercent:
          customDiscountPercent ?? this.customDiscountPercent,
    );
  }
}
