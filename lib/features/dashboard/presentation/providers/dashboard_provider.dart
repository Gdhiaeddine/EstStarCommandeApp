import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/dashboard_models.dart';

class DashboardState {
  final double balance;
  final double creditLimit;
  final DashboardStats stats;
  final List<Order> recentOrders;
  final bool isLoading;
  final bool balanceVisible;

  const DashboardState({
    this.balance = 245700,
    this.creditLimit = 500000,
    required this.stats,
    required this.recentOrders,
    this.isLoading = false,
    this.balanceVisible = true,
  });

  DashboardState copyWith({
    double? balance,
    double? creditLimit,
    DashboardStats? stats,
    List<Order>? recentOrders,
    bool? isLoading,
    bool? balanceVisible,
  }) {
    return DashboardState(
      balance: balance ?? this.balance,
      creditLimit: creditLimit ?? this.creditLimit,
      stats: stats ?? this.stats,
      recentOrders: recentOrders ?? this.recentOrders,
      isLoading: isLoading ?? this.isLoading,
      balanceVisible: balanceVisible ?? this.balanceVisible,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier()
      : super(
          const DashboardState(
            stats: DashboardStats(
              pendingOrders: 12,
              validatedOrders: 5,
              deliveringOrders: 3,
              productsOrdered: 20,
            ),
            recentOrders: [],
          ),
        ) {
    _loadMockData();
  }

  void _loadMockData() {
    state = state.copyWith(
      recentOrders: [
        Order(
          id: 'CMD-250527-001',
          clientName: 'Boutique El Wafa',
          date: DateTime(2026, 5, 27),
          time: '09:15',
          amount: 45000,
          status: OrderStatus.pending,
        ),
        Order(
          id: 'CMD-250527-002',
          clientName: 'CyberTech Plus',
          date: DateTime(2026, 5, 27),
          time: '08:42',
          amount: 120000,
          status: OrderStatus.validated,
        ),
        Order(
          id: 'CMD-250526-015',
          clientName: 'Phone Center',
          date: DateTime(2026, 5, 26),
          time: '17:30',
          amount: 78500,
          status: OrderStatus.delivered,
        ),
        Order(
          id: 'CMD-250526-012',
          clientName: 'Digital World',
          date: DateTime(2026, 5, 26),
          time: '14:20',
          amount: 33000,
          status: OrderStatus.rejected,
        ),
      ],
    );
  }

  void toggleBalanceVisibility() {
    state = state.copyWith(balanceVisible: !state.balanceVisible);
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
