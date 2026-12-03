import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// CraftyBay logo (bag icon + name). With `horizontal` they sit side by side
class AppLogo extends StatelessWidget {
  final double size;
  final bool horizontal;

  const AppLogo({super.key, this.size = 64, this.horizontal = false});

  @override
  Widget build(BuildContext context) {
    final icon = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.25),
        gradient: const LinearGradient(
          colors: [AppColors.accent, Color(0xFFD81B60)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
      ),
      child: Icon(Icons.shopping_bag_rounded, color: Colors.white, size: size * 0.6),
    );

    final name = Text.rich(
      const TextSpan(children: [
        TextSpan(text: 'Crafty', style: TextStyle(color: AppColors.primary)),
        TextSpan(text: 'Bay', style: TextStyle(color: AppColors.accent)),
      ]),
      style: TextStyle(
        fontSize: horizontal ? 17 : 26,
        fontWeight: FontWeight.w800,
      ),
    );

    if (horizontal) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        icon,
        const SizedBox(width: 6),
        name,
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      icon,
      const SizedBox(height: 10),
      name,
    ]);
  }
}
