import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Small "-  01  +" control for changing a quantity
class QtyStepper extends StatelessWidget {
  final int qty;
  final int minQty;
  final ValueChanged<int> onChanged;

  const QtyStepper({
    super.key,
    required this.qty,
    required this.onChanged,
    this.minQty = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _StepButton(
        icon: Icons.remove,
        light: true,
        onTap: qty > minQty ? () => onChanged(qty - 1) : null,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(qty.toString().padLeft(2, '0'), style: const TextStyle(fontSize: 12)),
      ),
      _StepButton(icon: Icons.add, onTap: () => onChanged(qty + 1)),
    ]);
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool light;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, required this.onTap, this.light = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: light ? AppColors.primary.withAlpha(110) : AppColors.primary,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Icon(icon, size: 14, color: Colors.white),
      ),
    );
  }
}
