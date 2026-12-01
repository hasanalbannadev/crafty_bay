import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/order_entity.dart';
import '../providers/order_provider.dart';
import 'async_view.dart';

/// একটা order এর বিস্তারিত নিচ থেকে উঠে আসা sheet এ দেখায় (read-order)
void showOrderDetail(BuildContext context, String orderId) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => SizedBox(height: 380, child: OrderDetailSheet(orderId: orderId)),
  );
}

class OrderDetailSheet extends ConsumerWidget {
  final String orderId;

  const OrderDetailSheet({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderDetailProvider(orderId));

    return AsyncView<OrderEntity>(
      value: order,
      onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
      builder: (o) {
        final s = o.shipping;
        return ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Order Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _row('Status', o.status.toUpperCase()),
          _row('Payment', o.paymentMethod.toUpperCase()),
          if (o.totalAmount > 0) _row('Total', money(o.totalAmount)),
          const SizedBox(height: 12),
          const Text('Shipping', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('${s.fullName}\n${s.address}, ${s.city} ${s.postalCode}\n${s.phone}',
              style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          if (o.itemLines.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Items', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            for (final line in o.itemLines)
              Text(line, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          ],
        ]);
      },
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(k, style: const TextStyle(color: AppColors.textLight)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );
}
