import 'package:crafty_bay/core/theme/app_theme.dart';
import 'package:crafty_bay/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_env.dart';

/// With `push: true` the screen is opened by tapping an 'open' button,
/// so that the screen's `Navigator.pop()` can be tested properly.
class _Launcher extends StatelessWidget {
  final Widget screen;
  const _Launcher(this.screen);

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => screen)),
            child: const Text('open'),
          ),
        ),
      );
}

/// Shows a screen without waiting for animations to finish (used for the splash)
Future<void> pumpOnly(
  WidgetTester tester,
  Widget screen,
  TestEnv env, {
  bool push = false,
}) async {
  // A tall phone size so everything fits on screen
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  // When signed in, load the user first (needed by Profile and Checkout)
  if (env.auth.token && env.auth.profileError == null) {
    try {
      await tester.runAsync(() => env.container.read(authProvider.future));
    } catch (_) {
      // A profile error stays in the state and the screen shows it
    }
  }

  await tester.pumpWidget(UncontrolledProviderScope(
    container: env.container,
    child: MaterialApp(
      theme: AppTheme.light,
      home: push ? _Launcher(screen) : screen,
    ),
  ));
  if (push) await tester.tap(find.text('open'));
}

/// Shows a screen and waits until all loading has finished
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen,
  TestEnv env, {
  bool push = false,
}) async {
  await pumpOnly(tester, screen, env, push: push);
  await tester.pumpAndSettle();
}
