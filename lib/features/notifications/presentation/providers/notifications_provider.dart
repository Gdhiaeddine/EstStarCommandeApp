import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/notification.dart';
import '../../data/datasources/mock_notifications.dart';

// All notifications
final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
        NotificationsNotifier.new);

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => List.from(mockNotifications);

  void markAsRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
  }

  void markAllAsRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }

  void togglePin(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isPinned: !n.isPinned) else n,
    ];
  }

  void deleteNotification(String id) {
    state = state.where((n) => n.id != id).toList();
  }
}

// Unread count
final unreadCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.where((n) => !n.isRead).length;
});

// Today count
final todayCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  final today = DateTime.now();
  return notifications
      .where((n) =>
          n.createdAt.year == today.year &&
          n.createdAt.month == today.month &&
          n.createdAt.day == today.day)
      .length;
});

// This week count
final weekCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));
  return notifications.where((n) => n.createdAt.isAfter(weekAgo)).length;
});

// Search
final notificationSearchProvider = StateProvider<String>((ref) => '');

// Filter
final notificationFilterProvider =
    StateProvider<NotificationFilter>((ref) => NotificationFilter.all);

// Grouped notifications
final groupedNotificationsProvider = Provider<Map<String, List<AppNotification>>>((ref) {
  final notifications = ref.watch(notificationsProvider);
  final query = ref.watch(notificationSearchProvider).toLowerCase();
  final filter = ref.watch(notificationFilterProvider);

  var filtered = notifications;

  // Filter by category
  if (filter != NotificationFilter.all) {
    filtered = filtered.where((n) {
      switch (filter) {
        case NotificationFilter.unread:
          return !n.isRead;
        case NotificationFilter.orders:
          return n.category == NotificationCategory.orders;
        case NotificationFilter.clients:
          return n.category == NotificationCategory.clients;
        case NotificationFilter.inventory:
          return n.category == NotificationCategory.inventory;
        case NotificationFilter.system:
          return n.category == NotificationCategory.system;
        case NotificationFilter.security:
          return n.category == NotificationCategory.security;
        case NotificationFilter.all:
          return true;
      }
    }).toList();
  }

  // Search
  if (query.isNotEmpty) {
    filtered = filtered.where((n) {
      return n.title.toLowerCase().contains(query) ||
          n.description.toLowerCase().contains(query) ||
          (n.referenceNumber?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  // Sort: pinned first, then by date
  filtered.sort((a, b) {
    if (a.isPinned && !b.isPinned) return -1;
    if (!a.isPinned && b.isPinned) return 1;
    return b.createdAt.compareTo(a.createdAt);
  });

  // Group by date
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final weekAgo = today.subtract(const Duration(days: 7));

  final groups = <String, List<AppNotification>>{};

  for (final n in filtered) {
    final date = DateTime(n.createdAt.year, n.createdAt.month, n.createdAt.day);
    String key;

    if (!date.isBefore(today)) {
      key = 'Aujourd\'hui';
    } else if (!date.isBefore(yesterday)) {
      key = 'Hier';
    } else if (!date.isBefore(weekAgo)) {
      key = 'Il y a 7 jours';
    } else {
      key = 'Plus tôt';
    }

    groups.putIfAbsent(key, () => []).add(n);
  }

  return groups;
});
