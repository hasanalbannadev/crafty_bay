class ShippingAddress {
  final String fullName, address, city, postalCode, phone;

  const ShippingAddress({
    required this.fullName,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.phone,
  });
}

class OrderEntity {
  final String id, status, paymentMethod, createdAt, transactionId;
  final double totalAmount;
  final List<String> itemLines; // "Shoe × 2" এই ধরনের লাইন
  final ShippingAddress shipping;

  const OrderEntity({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
    required this.totalAmount,
    required this.itemLines,
    required this.shipping,
    this.transactionId = '',
  });

  /// pending / confirmed / processing থাকলে cancel করা যায়
  bool get canCancel => ['pending', 'confirmed', 'processing']
      .contains(status.toLowerCase());
}
