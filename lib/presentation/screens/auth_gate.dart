import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import 'main_shell.dart';
import 'splash_screen.dart';

/// First screen: the splash, then Home (guests can browse too)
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
    // Everyone can browse without a login; signing in is only needed at checkout
    return const MainShell();
  }
}
