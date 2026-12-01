import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../widgets/app_logo.dart';

class SplashScreen extends StatelessWidget {
  final String? error;
  final VoidCallback? onRetry;

  const SplashScreen({super.key, this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const Expanded(child: Center(child: AppLogo(size: 84))),
          if (error == null)
            const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3)
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                Text(error!, textAlign: TextAlign.center),
                TextButton(onPressed: onRetry, child: const Text('আবার চেষ্টা করুন')),
              ]),
            ),
          const SizedBox(height: 16),
          const Text(
            'Version 1.0',
            style: TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
          const SizedBox(height: 28),
        ]),
      ),
    );
  }
}
