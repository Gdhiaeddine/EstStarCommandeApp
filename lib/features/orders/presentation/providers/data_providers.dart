import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/mock_data.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/product.dart';

final clientsProvider = FutureProvider<List<Client>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return mockClients;
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return mockProducts;
});

final productSearchProvider =
    Provider.family<List<Product>, String>((ref, query) {
  final products = ref.watch(productsProvider).valueOrNull ?? [];
  if (query.isEmpty) return products;
  final lower = query.toLowerCase();
  return products.where((p) {
    return p.name.toLowerCase().contains(lower) ||
        p.code.toLowerCase().contains(lower) ||
        (p.barcode?.toLowerCase().contains(lower) ?? false);
  }).toList();
});

final clientSearchProvider =
    Provider.family<List<Client>, String>((ref, query) {
  final clients = ref.watch(clientsProvider).valueOrNull ?? [];
  if (query.isEmpty) return clients;
  final lower = query.toLowerCase();
  return clients.where((c) {
    return c.name.toLowerCase().contains(lower) ||
        c.code.toLowerCase().contains(lower) ||
        c.wilaya.toLowerCase().contains(lower);
  }).toList();
});
