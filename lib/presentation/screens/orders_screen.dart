import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import '../providers/order_provider.dart';
import '../providers/repository_providers.dart';
import '../widgets/async_view.dart';
import '../widgets/order_detail_sheet.dart';

/// "My Orders" list (order-list). Tap for details; orders can be cancelled (cancel-order)
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders'), leading: const BackButton()),
      body: AsyncView<List<OrderEntity>>(
        value: orders,
        onRetry: () => ref.invalidate(ordersProvider),
        builder: (list) => list.isEmpty
            ? const Center(child: Text('You have no orders yet'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _OrderCard(order: list[i]),
              ),
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final OrderEntity order;

  const _OrderCard({required this.order});

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    try {
      await CancelOrderUseCase(ref.read(orderRepositoryProvider))(order.id);
      ref.invalidate(ordersProvider);
      if (context.mounted) showMessage(context, 'Order cancelled');
    } catch (e) {
      if (context.mounted) showMessage(context, e, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shortId = order.id.length > 6
        ? order.id.substring(order.id.length - 6)
        : order.id;

    return InkWell(
      onTap: () => showOrderDetail(context, order.id),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Order #$shortId',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(order.status.toUpperCase(),
                  style: const TextStyle(fontSize: 11, color: AppColors.primary)),
              Text('Payment: ${order.paymentMethod.toUpperCase()}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (order.totalAmount > 0)
              Text(money(order.totalAmount),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            if (order.canCancel)
              TextButton(
                onPressed: () => _cancel(context, ref),
                child: const Text('Cancel',
                    style: TextStyle(color: AppColors.danger, fontSize: 12)),
              ),
          ]),
        ]),
      ),
    );
  }
}
