enum ClientStatus { active, inactive, suspended }

enum BusinessType { retail, wholesaler, distributor }

class Client {
  final String id;
  final String code;
  final String name;
  final String region;
  final String wilaya;
  final String address;
  final String phone;
  final String? whatsapp;
  final double latitude;
  final double longitude;
  final ClientStatus status;
  final BusinessType businessType;
  final double creditLimit;
  final double outstandingBalance;
  final int totalOrders;
  final double totalRevenue;
  final DateTime? lastOrderDate;
  final DateTime customerSince;
  final bool isFavorite;
  final String? logoUrl;

  const Client({
    required this.id,
    required this.code,
    required this.name,
    required this.region,
    required this.wilaya,
    required this.address,
    required this.phone,
    this.whatsapp,
    this.latitude = 0,
    this.longitude = 0,
    this.status = ClientStatus.active,
    this.businessType = BusinessType.retail,
    this.creditLimit = 0,
    this.outstandingBalance = 0,
    this.totalOrders = 0,
    this.totalRevenue = 0,
    this.lastOrderDate,
    required this.customerSince,
    this.isFavorite = false,
    this.logoUrl,
  });

  double get availableCredit => creditLimit - outstandingBalance;

  double get creditUsagePercent =>
      creditLimit > 0 ? (outstandingBalance / creditLimit * 100) : 0;

  bool get hasDebt => outstandingBalance > 0;

  String get statusLabel {
    switch (status) {
      case ClientStatus.active:
        return 'Actif';
      case ClientStatus.inactive:
        return 'Inactif';
      case ClientStatus.suspended:
        return 'Suspendu';
    }
  }

  String get businessTypeLabel {
    switch (businessType) {
      case BusinessType.retail:
        return 'Détaillant';
      case BusinessType.wholesaler:
        return 'Grossiste';
      case BusinessType.distributor:
        return 'Distributeur';
    }
  }

  String get initials {
    final words = name.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
  }
}
