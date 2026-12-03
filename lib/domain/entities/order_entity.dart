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
  final List<String> itemLines; // Lines like "Shoe × 2"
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

  /// An order can be cancelled while pending / confirmed / processing
  bool get canCancel => ['pending', 'confirmed', 'processing']
      .contains(status.toLowerCase());
}
