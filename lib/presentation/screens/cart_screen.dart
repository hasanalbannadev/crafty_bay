import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/async_view.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/login_guard.dart';
import '../widgets/primary_button.dart';
import '../widgets/tab_app_bar.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  /// Login is only required here: guests are sent to the login screen first.
  Future<void> _checkout(BuildContext context) async {
    final container = ProviderScope.containerOf(context);
    try {
      if (!await ensureLoggedIn(context)) return;
      // Wait until the guest cart has been copied to the server.
      await container.read(cartProvider.future);
      await container.read(placeOrderProvider)();
      if (context.mounted) showMessage(context, 'Order placed successfully');
    } catch (e) {
      if (context.mounted) showMessage(context, e, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: const TabAppBar(title: 'Cart'),
      body: AsyncView<List<CartItemEntity>>(
        value: cart,
        onRetry: () => ref.invalidate(cartProvider),
        builder: (items) {
          if (items.isEmpty) return const Center(child: Text('Your cart is empty'));
          final total = items.fold<double>(0, (sum, i) => sum + i.total);

          return Column(children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => CartItemTile(item: items[i]),
              ),
            ),
            BottomActionBar(
              safeArea: false,
              left: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total Price',
                    style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                Text(
                  money(total),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ]),
              right: SizedBox(
                width: 130,
                child: PrimaryButton(
                  label: 'Checkout',
                  // Block body: returns no Future, so the button shows no spinner
                  onPressed: () {
                    _checkout(context);
                  },
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
