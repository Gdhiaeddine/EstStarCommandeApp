import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/mock_clients.dart';
import '../../domain/entities/client.dart';

// All clients
final clientsProvider = Provider<List<Client>>((ref) {
  return mockClients;
});

// Favorites
final favoritesProvider = Provider<List<Client>>((ref) {
  final clients = ref.watch(clientsProvider);
  return clients.where((c) => c.isFavorite).toList();
});

// Search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// Active filter
final clientsFilterProvider = StateProvider<ClientsFilter>((ref) {
  return const ClientsFilter();
});

class ClientsFilter {
  final String? wilaya;
  final BusinessType? businessType;
  final ClientStatus? status;
  final bool? hasDebt;
  final ClientSortBy sortBy;

  const ClientsFilter({
    this.wilaya,
    this.businessType,
    this.status,
    this.hasDebt,
    this.sortBy = ClientSortBy.name,
  });

  ClientsFilter copyWith({
    String? wilaya,
    BusinessType? businessType,
    ClientStatus? status,
    bool? hasDebt,
    ClientSortBy? sortBy,
    bool clearWilaya = false,
    bool clearBusinessType = false,
    bool clearStatus = false,
    bool clearHasDebt = false,
  }) {
    return ClientsFilter(
      wilaya: clearWilaya ? null : (wilaya ?? this.wilaya),
      businessType:
          clearBusinessType ? null : (businessType ?? this.businessType),
      status: clearStatus ? null : (status ?? this.status),
      hasDebt: clearHasDebt ? null : (hasDebt ?? this.hasDebt),
      sortBy: sortBy ?? this.sortBy,
    );
  }

  bool get hasActiveFilters =>
      wilaya != null ||
      businessType != null ||
      status != null ||
      hasDebt != null;
}

enum ClientSortBy { name, recent, orders, revenue }

// Filtered clients
final filteredClientsProvider = Provider<List<Client>>((ref) {
  final clients = ref.watch(clientsProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final filter = ref.watch(clientsFilterProvider);

  var result = clients;

  // Search
  if (query.isNotEmpty) {
    result = result.where((c) {
      return c.name.toLowerCase().contains(query) ||
          c.code.toLowerCase().contains(query) ||
          c.phone.contains(query) ||
          c.wilaya.toLowerCase().contains(query);
    }).toList();
  }

  // Filters
  if (filter.wilaya != null) {
    result = result.where((c) => c.wilaya == filter.wilaya).toList();
  }
  if (filter.businessType != null) {
    result =
        result.where((c) => c.businessType == filter.businessType).toList();
  }
  if (filter.status != null) {
    result = result.where((c) => c.status == filter.status).toList();
  }
  if (filter.hasDebt != null) {
    result = result.where((c) => c.hasDebt == filter.hasDebt).toList();
  }

  // Sort
  switch (filter.sortBy) {
    case ClientSortBy.name:
      result.sort((a, b) => a.name.compareTo(b.name));
      break;
    case ClientSortBy.recent:
      result.sort((a, b) =>
          (b.lastOrderDate ?? DateTime(0))
              .compareTo(a.lastOrderDate ?? DateTime(0)));
      break;
    case ClientSortBy.orders:
      result.sort((a, b) => b.totalOrders.compareTo(a.totalOrders));
      break;
    case ClientSortBy.revenue:
      result.sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));
      break;
  }

  return result;
});

// Statistics
final clientsStatisticsProvider = Provider<ClientsStatistics>((ref) {
  final clients = ref.watch(clientsProvider);

  final total = clients.length;
  final active = clients.where((c) => c.status == ClientStatus.active).length;
  final todayOrders = clients
      .where((c) =>
          c.lastOrderDate != null &&
          c.lastOrderDate!.isAfter(DateTime.now().subtract(const Duration(days: 1))))
      .length;
  final totalRevenue =
      clients.fold(0.0, (sum, c) => sum + c.totalRevenue);

  return ClientsStatistics(
    total: total,
    active: active,
    todayOrders: todayOrders,
    totalRevenue: totalRevenue,
  );
});

class ClientsStatistics {
  final int total;
  final int active;
  final int todayOrders;
  final double totalRevenue;

  const ClientsStatistics({
    required this.total,
    required this.active,
    required this.todayOrders,
    required this.totalRevenue,
  });
}
