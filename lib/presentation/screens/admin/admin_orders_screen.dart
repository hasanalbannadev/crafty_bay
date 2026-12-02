import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/ui_utils.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/async_view.dart';

const orderStatuses = [
  'pending',
  'confirmed',
  'processing',
  'shipped',
  'delivered',
  'cancelled',
];

/// Admin: সব order দেখা, status বদলানো (update-order), delete, payment যাচাই (transaction)
class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() job,
      String done) async {
    try {
      await job();
      ref.invalidate(ordersProvider);
      if (context.mounted) showMessage(context, done);
    } catch (e) {
      if (context.mounted) showMessage(context, e, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final admin = ref.read(adminRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Orders'), leading: const BackButton()),
      body: AsyncView<List<OrderEntity>>(
        value: orders,
        onRetry: () => ref.invalidate(ordersProvider),
        builder: (list) => list.isEmpty
            ? const Center(child: Text('কোনো order নেই'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final o = list[i];
                  final status = orderStatuses.contains(o.status.toLowerCase())
                      ? o.status.toLowerCase()
                      : null;
                  return ListTile(
                    title: Text('${o.shipping.fullName} • ${money(o.totalAmount)}'),
                    subtitle: Text('${o.paymentMethod.toUpperCase()} • ${o.status}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (o.transactionId.isNotEmpty)
                        IconButton(
                          tooltip: 'Verify payment',
                          icon: const Icon(Icons.verified_outlined, size: 20),
                          onPressed: () => _run(
                            context,
                            ref,
                            () => admin.confirmTransaction(
                              status: 'VALID',
                              tranId: o.transactionId,
                              amount: o.totalAmount,
                            ),
                            'Payment যাচাই হয়েছে',
                          ),
                        ),
                      PopupMenuButton<String>(
                        tooltip: 'Status',
                        initialValue: status,
                        icon: const Icon(Icons.swap_vert, size: 20),
                        onSelected: (s) => _run(context, ref,
                            () => admin.updateOrder(o.id, {'status': s}),
                            'Status: $s'),
                        itemBuilder: (_) => [
                          for (final s in orderStatuses)
                            PopupMenuItem(value: s, child: Text(s)),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: AppColors.danger),
                        onPressed: () => _run(
                            context, ref, () => admin.deleteOrder(o.id), 'Order মুছে গেছে'),
                      ),
                    ]),
                  );
                },
              ),
      ),
    );
  }
}
