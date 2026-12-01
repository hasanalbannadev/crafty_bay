import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/review_entity.dart';

/// একটা review card। নিজের review হলে edit / delete icon দেখায়
class ReviewTile extends StatelessWidget {
  final ReviewEntity review;
  final bool mine;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ReviewTile({
    super.key,
    required this.review,
    this.mine = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const CircleAvatar(
            radius: 11,
            backgroundColor: AppColors.fieldFill,
            child: Icon(Icons.person_outline, size: 14, color: AppColors.textLight),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              review.userName,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          if (review.rating > 0) ...[
            const Icon(Icons.star, size: 14, color: AppColors.star),
            const SizedBox(width: 2),
            Text(review.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
          ],
          if (mine) ...[
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: onEdit,
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
              onPressed: onDelete,
            ),
          ],
        ]),
        const SizedBox(height: 6),
        Text(
          review.comment,
          style: const TextStyle(fontSize: 11, color: AppColors.textLight),
        ),
      ]),
    );
  }
}
