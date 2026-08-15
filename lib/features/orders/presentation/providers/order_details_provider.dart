import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/order.dart';
import '../../data/datasources/mock_orders.dart';
import 'order_details_entity.dart';

// Find order by ID or orderNumber from mock data with safe fallback
final orderDetailsProvider =
    Provider.family<OrderDetailsData, String>((ref, orderId) {
  final orders = ref.watch(ordersHistoryProvider);
  Order? order = orders.where((o) =>
      o.id == orderId ||
      o.orderNumber == orderId ||
      o.orderNumber.replaceAll('-', '').contains(orderId.replaceAll('-', ''))).firstOrNull;
  
  // Safe fallback to prevent LocalDataException or null errors
  order ??= orders.isNotEmpty ? orders.first : mockOrders.first;

  final now = order.createdAt;
  final timeline = _buildTimeline(order, now);
  final payment = _buildPayment(order);

  return OrderDetailsData(
    order: order,
    timeline: timeline,
    payment: payment,
    delegateName: 'Ahmed Benali',
    delegateRegion: 'Région Est',
    delegateWilaya: 'Sétif',
    rejectionReason:
        order.status == OrderStatus.rejected ? 'Informations de livraison incomplètes.' : null,
  );
});

List<TimelineStep> _buildTimeline(Order order, DateTime base) {
  final steps = <TimelineStep>[];

  steps.add(TimelineStep(
    title: 'Commande créée',
    date:
        '${base.day.toString().padLeft(2, '0')} ${_monthName(base.month)} ${base.year}',
    time:
        '${base.hour.toString().padLeft(2, '0')}:${base.minute.toString().padLeft(2, '0')}',
    status: TimelineStepStatus.completed,
  ));

  steps.add(TimelineStep(
    title: 'En attente',
    date:
        '${base.day.toString().padLeft(2, '0')} ${_monthName(base.month)} ${base.year}',
    time:
        '${base.hour.toString().padLeft(2, '0')}:${base.minute.toString().padLeft(2, '0')}',
    status: order.status.index >= OrderStatus.pending.index
        ? TimelineStepStatus.completed
        : TimelineStepStatus.upcoming,
  ));

  final approved = order.status == OrderStatus.approved ||
      order.status == OrderStatus.preparing ||
      order.status == OrderStatus.delivered;
  final approvedDate = base.add(const Duration(hours: 2));
  steps.add(TimelineStep(
    title: 'Validée',
    date: approved
        ? '${approvedDate.day.toString().padLeft(2, '0')} ${_monthName(approvedDate.month)} ${approvedDate.year}'
        : null,
    time: approved
        ? '${approvedDate.hour.toString().padLeft(2, '0')}:${approvedDate.minute.toString().padLeft(2, '0')}'
        : null,
    status: approved
        ? TimelineStepStatus.completed
        : order.status == OrderStatus.rejected
            ? TimelineStepStatus.upcoming
            : order.status == OrderStatus.pending
                ? TimelineStepStatus.current
                : TimelineStepStatus.upcoming,
  ));

  final preparing = order.status == OrderStatus.preparing ||
      order.status == OrderStatus.delivered;
  final preparingDate = base.add(const Duration(hours: 5));
  steps.add(TimelineStep(
    title: 'Préparation',
    date: preparing
        ? '${preparingDate.day.toString().padLeft(2, '0')} ${_monthName(preparingDate.month)} ${preparingDate.year}'
        : null,
    time: preparing
        ? '${preparingDate.hour.toString().padLeft(2, '0')}:${preparingDate.minute.toString().padLeft(2, '0')}'
        : null,
    status: preparing
        ? order.status == OrderStatus.preparing
            ? TimelineStepStatus.current
            : TimelineStepStatus.completed
        : TimelineStepStatus.upcoming,
  ));

  final delivered = order.status == OrderStatus.delivered;
  final deliveredDate = base.add(const Duration(days: 1, hours: 3));
  steps.add(TimelineStep(
    title: 'Livrée',
    date: delivered
        ? '${deliveredDate.day.toString().padLeft(2, '0')} ${_monthName(deliveredDate.month)} ${deliveredDate.year}'
        : null,
    time: delivered
        ? '${deliveredDate.hour.toString().padLeft(2, '0')}:${deliveredDate.minute.toString().padLeft(2, '0')}'
        : null,
    status: delivered ? TimelineStepStatus.current : TimelineStepStatus.upcoming,
  ));

  return steps;
}

OrderPaymentSummary _buildPayment(Order order) {
  final subtotal = order.subtotal;
  final discount = order.totalDiscount;
  return OrderPaymentSummary(
    subtotal: subtotal + discount,
    discount: discount,
    vat: 0,
    delivery: 0,
    total: subtotal,
  );
}

String _monthName(int month) {
  const names = [
    '', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];
  return names[month];
}

// Re-use the existing orders provider from history
final ordersHistoryProvider = Provider<List<Order>>((ref) {
  return mockOrders;
});
