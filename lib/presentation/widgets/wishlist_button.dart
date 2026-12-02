import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../providers/wishlist_provider.dart';
import 'login_guard.dart';

/// ছোট teal বক্সের ভিতরে heart। চাপলে wishlist এ যোগ / বাদ হয়
class WishlistButton extends ConsumerWidget {
  final String productId;
  final double size;

  const WishlistButton({super.key, required this.productId, this.size = 18});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wished = ref.watch(isWishedProvider(productId));

    return InkWell(
      onTap: () async {
        try {
          if (!await ensureLoggedIn(context)) return;
          // login এর পর wishlist নতুন করে আসা পর্যন্ত অপেক্ষা
          await ref.read(wishlistProvider.future);
          await ref.read(wishlistProvider.notifier).toggle(productId);
        } catch (e) {
          if (context.mounted) showMessage(context, e, error: true);
        }
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Icon(
          wished ? Icons.favorite : Icons.favorite_border,
          size: size * 0.65,
          color: Colors.white,
        ),
      ),
    );
  }
}
