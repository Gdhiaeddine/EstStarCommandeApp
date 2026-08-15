import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/order.dart';
import '../../data/datasources/mock_orders.dart';

// Orders list provider with pagination
final ordersProvider =
    StateNotifierProvider<OrdersNotifier, OrdersState>((ref) {
  return OrdersNotifier();
});

class OrdersState {
  final List<Order> orders;
  final bool isLoading;
  final bool hasMore;
  final int page;
  final String? error;

  const OrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.page = 0,
    this.error,
  });

  OrdersState copyWith({
    List<Order>? orders,
    bool? isLoading,
    bool? hasMore,
    int? page,
    String? error,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      error: error,
    );
  }
}

class OrdersNotifier extends StateNotifier<OrdersState> {
  OrdersNotifier() : super(const OrdersState()) {
    loadOrders();
  }

  static const int _pageSize = 20;

  Future<void> loadOrders() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    await Future.delayed(const Duration(milliseconds: 800));

    final allOrders = mockOrders;
    final start = state.page * _pageSize;
    final end = (start + _pageSize).clamp(0, allOrders.length);
    final newOrders = allOrders.sublist(start, end);

    state = state.copyWith(
      orders: [...state.orders, ...newOrders],
      isLoading: false,
      hasMore: end < allOrders.length,
      page: state.page + 1,
    );
  }

  Future<void> refresh() async {
    state = const OrdersState();
    await loadOrders();
  }
}

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Active status filter provider
final activeStatusFilterProvider = StateProvider<OrderStatus?>((ref) => null);

// Filtered orders provider
final filteredOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(ordersProvider).orders;
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(activeStatusFilterProvider);

  var filtered = orders;

  if (statusFilter != null) {
    filtered = filtered.where((o) => o.status == statusFilter).toList();
  }

  if (query.isNotEmpty) {
    filtered = filtered.where((o) {
      return o.orderNumber.toLowerCase().contains(query) ||
          o.client.name.toLowerCase().contains(query) ||
          o.client.wilaya.toLowerCase().contains(query) ||
          o.client.region.toLowerCase().contains(query) ||
          o.items.any((i) => i.product.name.toLowerCase().contains(query));
    }).toList();
  }

  return filtered;
});

// Statistics provider
final ordersStatisticsProvider = Provider<OrdersStatsData>((ref) {
  final orders = ref.watch(ordersProvider).orders;

  final total = orders.length;
  final pending = orders.where((o) => o.status == OrderStatus.pending).length;
  final approved = orders.where((o) => o.status == OrderStatus.approved).length;
  final totalAmount = orders.fold(0.0, (sum, o) => sum + o.totalAmount);

  return OrdersStatsData(
    total: total,
    pending: pending,
    approved: approved,
    totalAmount: totalAmount,
  );
});

class OrdersStatsData {
  final int total;
  final int pending;
  final int approved;
  final double totalAmount;

  const OrdersStatsData({
    required this.total,
    required this.pending,
    required this.approved,
    required this.totalAmount,
  });
}
