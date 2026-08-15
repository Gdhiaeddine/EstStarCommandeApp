import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/client.dart';
import '../../data/datasources/mock_clients.dart';
import '../../../orders/data/datasources/mock_orders.dart' as orders_data;
import 'client_details_entity.dart';

final clientsProvider = Provider<List<Client>>((ref) {
  return mockClients;
});

final clientDetailsProvider =
    Provider.family<ClientDetailsData, String>((ref, clientId) {
  final clients = ref.watch(clientsProvider);
  Client? client = clients.where((c) => c.id == clientId || c.code == clientId).firstOrNull;
  client ??= clients.isNotEmpty ? clients.first : mockClients.first;

  final allOrders = orders_data.mockOrders;
  final clientOrders = allOrders
      .where((o) => o.client.id == client!.id)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final products = _buildFrequentProducts();

  return ClientDetailsData(
    client: client,
    recentOrders: clientOrders.take(5).toList(),
    frequentProducts: products,
    delegateNote:
        'Le client préfère les livraisons après 14h. Paie généralement sous 24h.',
    noteUpdatedAt: DateTime.now().subtract(const Duration(days: 1)),
  );
});

final clientStatisticsProvider =
    Provider.family<ClientStatistics, String>((ref, clientId) {
  final details = ref.watch(clientDetailsProvider(clientId));
  final client = details.client;
  final avgOrder = client.totalOrders > 0
      ? client.totalRevenue / client.totalOrders
      : 0.0;

  return ClientStatistics(
    totalOrders: client.totalOrders,
    totalRevenue: client.totalRevenue,
    averageOrder: avgOrder,
    successRate: 96,
  );
});

List<ClientProduct> _buildFrequentProducts() {
  final now = DateTime.now();
  return [
    ClientProduct(
      name: 'Crédit Mobilis 1000 DA',
      code: 'MOB-1000',
      operator: 'Mobilis',
      quantityPurchased: 14,
      lastPurchased: now.subtract(const Duration(days: 2)),
      averagePrice: 960,
    ),
    ClientProduct(
      name: 'Crédit Djezzy 500 DA',
      code: 'DJZ-500',
      operator: 'Djezzy',
      quantityPurchased: 9,
      lastPurchased: now.subtract(const Duration(days: 4)),
      averagePrice: 480,
    ),
    ClientProduct(
      name: 'SIM Ooredoo 4G',
      code: 'OOD-SIM-4G',
      operator: 'Ooredoo',
      quantityPurchased: 6,
      lastPurchased: now.subtract(const Duration(days: 7)),
      averagePrice: 10000,
    ),
    ClientProduct(
      name: 'Forfait Internet 10 Go',
      code: 'PKG-10GO',
      operator: 'Mobilis',
      quantityPurchased: 5,
      lastPurchased: now.subtract(const Duration(days: 10)),
      averagePrice: 2450,
    ),
    ClientProduct(
      name: 'Crédit Ooredoo 2000 DA',
      code: 'OOD-2000',
      operator: 'Ooredoo',
      quantityPurchased: 4,
      lastPurchased: now.subtract(const Duration(days: 12)),
      averagePrice: 1920,
    ),
  ];
}
