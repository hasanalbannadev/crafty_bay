import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/presentation/screens/auth_gate.dart';
import 'package:crafty_bay/presentation/screens/main_shell.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('AuthGate (guest-first)', () {
    testWidgets('shows Home after the splash even when signed out', (tester) async {
      final env = TestEnv();
      await pumpOnly(tester, const AuthGate(), env);
      expect(find.text('Version 1.0'), findsOneWidget); // Splash

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.byType(MainShell), findsOneWidget);
      expect(find.text('Welcome Back'), findsNothing);
      expect(find.text('Version 1.0'), findsNothing);
    });

    testWidgets('goes straight to Home (with bottom nav) when signed in', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const AuthGate(), env);

      expect(find.byType(MainShell), findsOneWidget);
    });

    testWidgets('a network error while loading the profile shows retry', (tester) async {
      final env = TestEnv()
        ..auth.token = true
        ..auth.profileError = const ApiException('No internet');
      await pumpScreen(tester, const AuthGate(), env);

      expect(find.text('No internet'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });
}
