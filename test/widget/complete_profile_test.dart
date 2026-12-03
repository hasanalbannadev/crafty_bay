import 'package:crafty_bay/presentation/screens/complete_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('CompleteProfileScreen', () {
    const screen = CompleteProfileScreen(email: 'new@mail.com', otp: '1234');

    testWidgets('shows the design fields', (tester) async {
      await pumpScreen(tester, screen, TestEnv());

      expect(find.text('Complete Profile'), findsOneWidget);
      expect(find.text('First Name'), findsOneWidget);
      expect(find.text('Last Name'), findsOneWidget);
      expect(find.text('Mobile'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(find.text('Shipping Address'), findsOneWidget);
    });

    testWidgets('empty fields show an error on every field', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, screen, env);

      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();

      expect(find.text('This field is required'), findsNWidgets(5));
      expect(env.auth.calls, isEmpty);
    });

    testWidgets('a filled form signs up, verifies and logs in', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, screen, env);

      final fields = find.byType(TextFormField);
      for (var i = 0; i < 5; i++) {
        await tester.enterText(fields.at(i), 'value$i');
      }
      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();

      expect(env.auth.lastSignup?['email'], 'new@mail.com');
      expect(env.auth.lastSignup?['first_name'], 'value0');
      expect(env.auth.calls,
          ['signup', 'verifyOtp:new@mail.com:1234', 'login:new@mail.com']);
      expect(env.auth.token, isTrue);
    });
  });
}
