import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/order_item.dart';
import '../../domain/entities/product.dart';

import '../../data/datasources/mock_data.dart';

// Selected client (default to mockClients.first for testing)
final selectedClientProvider = StateProvider<Client?>((ref) => mockClients.first);

// Current step (0=client, 1=products, 2=confirmation)
final currentStepProvider = StateProvider<int>((ref) => 1);

// Order items
final orderItemsProvider =
    StateNotifierProvider<OrderItemsNotifier, List<OrderItem>>((ref) {
  return OrderItemsNotifier();
});

class OrderItemsNotifier extends StateNotifier<List<OrderItem>> {
  OrderItemsNotifier()
      : super([
          OrderItem(product: mockProducts[0], quantity: 50, customDiscountPercent: 5.0),
          OrderItem(product: mockProducts[1], quantity: 20, customDiscountPercent: 4.0),
          OrderItem(product: mockProducts[2], quantity: 100, customDiscountPercent: 2.75),
        ]);

  void addProduct(Product product, int quantity, {double? customDiscountPercent}) {
    final existing = state.indexWhere((i) => i.product.id == product.id);
    if (existing >= 0) return;
    state = [
      ...state,
      OrderItem(
        product: product,
        quantity: quantity,
        customDiscountPercent: customDiscountPercent,
      ),
    ];
  }

  void removeProduct(String productId) {
    state = state.where((i) => i.product.id != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    state = state.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();
  }

  void updateDiscount(String productId, double discountPercent) {
    state = state.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(customDiscountPercent: discountPercent);
      }
      return item;
    }).toList();
  }

  void duplicateProduct(String productId) {
    final item = state.firstWhere((i) => i.product.id == productId);
    final maxQty = item.product.stockQuantity;
    final newQty = (item.quantity * 2).clamp(1, maxQty);
    state = [
      ...state,
      OrderItem(
        product: item.product,
        quantity: newQty,
        customDiscountPercent: item.customDiscountPercent,
      ),
    ];
  }

  void clear() => state = [];
}

// Notes
final orderNotesProvider = StateProvider<String>((ref) => '');

// Summary computed
final orderSummaryProvider = Provider<OrderSummary>((ref) {
  final items = ref.watch(orderItemsProvider);
  final subtotal =
      items.fold(0.0, (sum, item) => sum + item.subtotal);
  final discount =
      items.fold(0.0, (sum, item) => sum + item.discountTotal);
  final totalQuantity =
      items.fold(0, (sum, item) => sum + item.quantity);

  return OrderSummary(
    productCount: items.length,
    totalQuantity: totalQuantity,
    subtotal: subtotal,
    discount: discount,
    totalAmount: subtotal,
  );
});

class OrderSummary {
  final int productCount;
  final int totalQuantity;
  final double subtotal;
  final double discount;
  final double totalAmount;

  const OrderSummary({
    required this.productCount,
    required this.totalQuantity,
    required this.subtotal,
    required this.discount,
    required this.totalAmount,
  });
}

// Validation
final orderValidationProvider = Provider<OrderValidation>((ref) {
  final client = ref.watch(selectedClientProvider);
  final items = ref.watch(orderItemsProvider);

  final hasClient = client != null;
  final hasProducts = items.isNotEmpty;
  final allQuantitiesValid =
      items.every((i) => i.quantity > 0 && i.quantity <= i.product.stockQuantity);
  final noDuplicates = items.length ==
      items.map((i) => i.product.id).toSet().length;

  return OrderValidation(
    hasClient: hasClient,
    hasProducts: hasProducts,
    allQuantitiesValid: allQuantitiesValid,
    noDuplicates: noDuplicates,
    isValid: hasClient && hasProducts && allQuantitiesValid && noDuplicates,
  );
});

class OrderValidation {
  final bool hasClient;
  final bool hasProducts;
  final bool allQuantitiesValid;
  final bool noDuplicates;
  final bool isValid;

  const OrderValidation({
    required this.hasClient,
    required this.hasProducts,
    required this.allQuantitiesValid,
    required this.noDuplicates,
    required this.isValid,
  });
}

// Loading / submission
final orderSubmittingProvider = StateProvider<bool>((ref) => false);
