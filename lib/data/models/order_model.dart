import '../../core/utils/json_utils.dart';
import '../../domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.status,
    required super.paymentMethod,
    required super.createdAt,
    required super.totalAmount,
    required super.itemLines,
    required super.shipping,
    required super.transactionId,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) {
    final items = j['items'] ?? j['products'] ?? j['order_items'];
    final lines = <String>[];
    if (items is List) {
      for (final it in items) {
        if (it is! Map) continue;
        final p = it['product'];
        final title = p is Map ? str(p['title']) : str(it['title'] ?? it['name']);
        lines.add('$title × ${toInt(it['quantity'])}');
      }
    }

    final s = j['shipping_address'] is Map
        ? Map<String, dynamic>.from(j['shipping_address'] as Map)
        : <String, dynamic>{};

    return OrderModel(
      id: idOf(j) ?? '',
      status: str(j['status']),
      paymentMethod: str(j['payment_method']),
      createdAt: str(j['createdAt'] ?? j['created_at']),
      totalAmount: toDouble(
          j['total_amount'] ?? j['total'] ?? j['amount'] ?? j['total_price']),
      itemLines: lines,
      transactionId:
          str(j['tran_id'] ?? j['transaction_id'] ?? j['transactionId']),
      shipping: ShippingAddress(
        fullName: str(s['full_name']),
        address: str(s['address']),
        city: str(s['city']),
        postalCode: str(s['postal_code']),
        phone: str(s['phone']),
      ),
    );
  }
}
