import 'package:flutter/material.dart';

enum OrderStatus { pending, validated, rejected, delivered }

class Order {
  final String id;
  final String clientName;
  final DateTime date;
  final String time;
  final double amount;
  final OrderStatus status;

  const Order({
    required this.id,
    required this.clientName,
    required this.date,
    required this.time,
    required this.amount,
    required this.status,
  });

  String get statusLabel {
    switch (status) {
      case OrderStatus.pending:
        return 'En attente';
      case OrderStatus.validated:
        return 'Validée';
      case OrderStatus.rejected:
        return 'Rejetée';
      case OrderStatus.delivered:
        return 'Livrée';
    }
  }

  Color get statusColor {
    switch (status) {
      case OrderStatus.pending:
        return const Color(0xFFF59E0B);
      case OrderStatus.validated:
        return const Color(0xFF22C55E);
      case OrderStatus.rejected:
        return const Color(0xFFEF4444);
      case OrderStatus.delivered:
        return const Color(0xFF3B82F6);
    }
  }
}

class DashboardStats {
  final int pendingOrders;
  final int validatedOrders;
  final int deliveringOrders;
  final int productsOrdered;

  const DashboardStats({
    required this.pendingOrders,
    required this.validatedOrders,
    required this.deliveringOrders,
    required this.productsOrdered,
  });
}

class QuickAction {
  final String label;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const QuickAction({
    required this.label,
    this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });
}
