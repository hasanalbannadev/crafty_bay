import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/product_entity.dart';
import '../screens/product_details_screen.dart';
import 'net_image.dart';
import 'wishlist_button.dart';

/// Small product card (used on Home, the wish list and category lists)
class ProductCard extends StatelessWidget {
  final ProductEntity product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => pushPage(context, ProductDetailsScreen(productId: product.id)),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.primaryLight,
                padding: const EdgeInsets.all(6),
                child: NetImage(url: product.image, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    Flexible(
                      child: Text(
                        money(product.currentPrice),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(Icons.star, size: 11, color: AppColors.star),
                    const SizedBox(width: 2),
                    Text(
                      product.rating > 0 ? product.rating.toStringAsFixed(1) : '-',
                      style: const TextStyle(fontSize: 10),
                    ),
                    const Spacer(),
                    WishlistButton(productId: product.id),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
