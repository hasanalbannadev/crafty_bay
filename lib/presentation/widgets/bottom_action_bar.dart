import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Light teal bottom bar: text on the left (Price / Total / Reviews), button on the right
class BottomActionBar extends StatelessWidget {
  final Widget left;
  final Widget right;
  final bool safeArea;

  const BottomActionBar({
    super.key,
    required this.left,
    required this.right,
    this.safeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [left, right],
      ),
    );
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: safeArea ? SafeArea(top: false, child: row) : row,
    );
  }
}
