import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/usecases/review_usecases.dart';
import '../providers/auth_provider.dart';
import '../providers/product_providers.dart';
import '../providers/repository_providers.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/async_view.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/login_guard.dart';
import '../widgets/review_tile.dart';
import 'create_review_screen.dart';

class ReviewsScreen extends ConsumerWidget {
  final String productId;

  const ReviewsScreen({super.key, required this.productId});

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    try {
      await DeleteReviewUseCase(ref.read(reviewRepositoryProvider))(id);
      ref.invalidate(reviewsProvider(productId));
    } catch (e) {
      if (context.mounted) showMessage(context, e, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(reviewsProvider(productId));
    final me = ref.watch(authProvider).valueOrNull;
    final count = reviews.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Reviews'), leading: const BackButton()),
      bottomNavigationBar: const AppBottomNav(current: 2, detail: true),
      body: Column(children: [
        Expanded(
          child: AsyncView<List<ReviewEntity>>(
            value: reviews,
            onRetry: () => ref.invalidate(reviewsProvider(productId)),
            builder: (list) => list.isEmpty
                ? const Center(child: Text('No reviews yet'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final r = list[i];
                      return ReviewTile(
                        review: r,
                        mine: me != null && r.userId == me.id,
                        onEdit: () => pushPage(
                          context,
                          CreateReviewScreen(productId: productId, existing: r),
                        ),
                        onDelete: () => _delete(context, ref, r.id),
                      );
                    },
                  ),
          ),
        ),
        BottomActionBar(
          left: Text('Reviews ($count)',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          right: InkWell(
            onTap: () async {
              // Writing a review needs a login
              if (await ensureLoggedIn(context) && context.mounted) {
                pushPage(context, CreateReviewScreen(productId: productId));
              }
            },
            customBorder: const CircleBorder(),
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ),
      ]),
    );
  }
}
