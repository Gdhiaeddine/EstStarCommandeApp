enum NotificationType {
  orderApproved,
  orderRejected,
  orderDelivered,
  orderPreparing,
  stockAvailable,
  productAdded,
  clientUpdate,
  systemAnnouncement,
  syncCompleted,
  internetRestored,
  securityAlert,
}

enum NotificationFilter { all, unread, orders, clients, inventory, system, security }

class AppNotification {
  final String id;
  final String title;
  final String description;
  final NotificationType type;
  final bool isRead;
  final bool isPinned;
  final DateTime createdAt;
  final String? referenceId;
  final String? referenceNumber;
  final String? imageUrl;

  const AppNotification({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.isRead,
    this.isPinned = false,
    required this.createdAt,
    this.referenceId,
    this.referenceNumber,
    this.imageUrl,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? description,
    NotificationType? type,
    bool? isRead,
    bool? isPinned,
    DateTime? createdAt,
    String? referenceId,
    String? referenceNumber,
    String? imageUrl,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      referenceId: referenceId ?? this.referenceId,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  NotificationCategory get category {
    switch (type) {
      case NotificationType.orderApproved:
      case NotificationType.orderRejected:
      case NotificationType.orderDelivered:
      case NotificationType.orderPreparing:
        return NotificationCategory.orders;
      case NotificationType.clientUpdate:
        return NotificationCategory.clients;
      case NotificationType.stockAvailable:
      case NotificationType.productAdded:
        return NotificationCategory.inventory;
      case NotificationType.systemAnnouncement:
      case NotificationType.syncCompleted:
      case NotificationType.internetRestored:
        return NotificationCategory.system;
      case NotificationType.securityAlert:
        return NotificationCategory.security;
    }
  }
}

enum NotificationCategory { orders, clients, inventory, system, security }
