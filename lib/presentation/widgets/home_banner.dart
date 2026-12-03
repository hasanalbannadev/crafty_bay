import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/slide_entity.dart';
import '../providers/catalog_providers.dart';
import '../screens/product_details_screen.dart';
import '../screens/product_list_screen.dart';
import 'net_image.dart';

/// Teal banner at the top of Home (from the slide API) with dot indicators
class HomeBanner extends ConsumerStatefulWidget {
  const HomeBanner({super.key});

  @override
  ConsumerState<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends ConsumerState<HomeBanner> {
  int _index = 0;

  bool _has(String? v) => v != null && v.isNotEmpty;

  void _open(SlideEntity s) {
    if (_has(s.productId)) {
      pushPage(context, ProductDetailsScreen(productId: s.productId!));
    } else if (_has(s.categoryId)) {
      pushPage(context, ProductListScreen(title: 'Products', category: s.categoryId));
    } else if (_has(s.brandId)) {
      pushPage(context, ProductListScreen(title: 'Products', brand: s.brandId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final slides = ref.watch(slidesProvider);

    return slides.when(
      loading: () => Container(
        height: 150,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(child: CircularProgressIndicator(color: Colors.white)),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        return Column(children: [
          SizedBox(
            height: 150,
            child: PageView.builder(
              itemCount: list.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => _Slide(slide: list[i], onTap: () => _open(list[i])),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              list.length,
              (i) => Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _index ? AppColors.primary : Colors.white,
                  border: Border.all(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ]);
      },
    );
  }
}

class _Slide extends StatelessWidget {
  final SlideEntity slide;
  final VoidCallback onTap;

  const _Slide({required this.slide, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Expanded(child: NetImage(url: slide.photoUrl, fit: BoxFit.contain)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                slide.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 26,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: const Text('Buy Now', style: TextStyle(fontSize: 10)),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
