import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';

/// teal রঙের বাটন। `onPressed` async হলে নিজে থেকে loading spinner দেখায়,
/// আর কোনো error (exception) হলে snackbar এ message দেখায়।
class PrimaryButton extends StatefulWidget {
  final String label;
  final FutureOr<void> Function()? onPressed;

  const PrimaryButton({super.key, required this.label, this.onPressed});

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _busy = false;

  Future<void> _tap() async {
    try {
      final result = widget.onPressed!();
      if (result is Future) {
        setState(() => _busy = true);
        await result;
      }
    } catch (e) {
      if (mounted) showMessage(context, e, error: true);
    }
    if (mounted && _busy) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: (_busy || widget.onPressed == null) ? null : _tap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withAlpha(150),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: _busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(widget.label, style: const TextStyle(fontSize: 13)),
      ),
    );
  }
}
