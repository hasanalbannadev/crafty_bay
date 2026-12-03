import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';

/// Color picker for a product (round swatches, a check mark on the selected one)
class ColorSelector extends StatelessWidget {
  final List<String> colors;
  final String selected;
  final ValueChanged<String> onChanged;

  const ColorSelector({
    super.key,
    required this.colors,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      children: colors.map((name) {
        final color = colorFromName(name);
        final tick = color.computeLuminance() > 0.7 ? Colors.black : Colors.white;
        return GestureDetector(
          onTap: () => onChanged(name),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: selected == name ? Icon(Icons.check, size: 16, color: tick) : null,
          ),
        );
      }).toList(),
    );
  }
}

/// Size picker for a product (round chips)
class SizeSelector extends StatelessWidget {
  final List<String> sizes;
  final String selected;
  final ValueChanged<String> onChanged;

  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      children: sizes.map((s) {
        final on = selected == s;
        return GestureDetector(
          onTap: () => onChanged(s),
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? AppColors.primary : Colors.white,
              border: Border.all(color: on ? AppColors.primary : AppColors.textLight),
            ),
            child: Text(
              s,
              style: TextStyle(fontSize: 11, color: on ? Colors.white : AppColors.text),
            ),
          ),
        );
      }).toList(),
    );
  }
}
