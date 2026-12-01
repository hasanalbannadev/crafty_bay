import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import 'email_screen.dart';
import 'main_shell.dart';
import 'splash_screen.dart';

/// App এর প্রথম পর্দা: login আছে কিনা দেখে Splash / Login / Home এর একটা দেখায়
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final delay = ref.watch(splashDelayProvider);
    final auth = ref.watch(authProvider);

    if (delay.isLoading || auth.isLoading) return const SplashScreen();

    if (auth.hasError) {
      return SplashScreen(
        error: auth.error.toString(),
        onRetry: () => ref.invalidate(authProvider),
      );
    }
    return auth.value == null ? const EmailScreen() : const MainShell();
  }
}
