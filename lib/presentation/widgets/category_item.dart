import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../domain/entities/category_entity.dart';
import '../screens/product_list_screen.dart';
import 'net_image.dart';

/// Rounded box with an icon and the name below (Electronics, Food ...)
class CategoryItem extends StatelessWidget {
  final CategoryEntity category;

  const CategoryItem({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => pushPage(
        context,
        ProductListScreen(title: category.title, category: category.id),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: NetImage(
              url: category.icon,
              fit: BoxFit.contain,
              fallback: Icons.category_outlined,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            category.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
