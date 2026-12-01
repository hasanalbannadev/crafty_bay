import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../providers/cart_provider.dart';
import 'net_image.dart';
import 'qty_stepper.dart';

/// Cart এর একটা সারি: ছবি, নাম, color/size, দাম, qty বাড়ানো-কমানো, delete
class CartItemTile extends ConsumerWidget {
  final CartItemEntity item;

  const CartItemTile({super.key, required this.item});

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) showMessage(context, e, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider.notifier);
    final options = [
      if (item.color.isNotEmpty) 'Color: ${item.color}',
      if (item.size.isNotEmpty) 'Size: ${item.size}',
    ].join(', ');

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(children: [
        Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(6),
          ),
          child: NetImage(url: item.product.image, fit: BoxFit.contain),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(
                  item.product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
              InkWell(
                onTap: () => _run(context, () => notifier.remove(item.id)),
                child: const Icon(Icons.delete_outline, size: 20, color: AppColors.textLight),
              ),
            ]),
            if (options.isNotEmpty)
              Text(options, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(
                money(item.product.currentPrice),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              QtyStepper(
                qty: item.quantity,
                onChanged: (v) => _run(context, () => notifier.updateQty(item.id, v)),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
