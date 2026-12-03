import 'package:crafty_bay/presentation/screens/email_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('EmailScreen', () {
    testWidgets('shows only the email field and Next', (tester) async {
      await pumpScreen(tester, const EmailScreen(), TestEnv());

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Please Enter Your Email Address'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('an empty email shows an error', (tester) async {
      await pumpScreen(tester, const EmailScreen(), TestEnv());

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your email'), findsOneWidget);
      expect(find.text('Enter OTP Code'), findsNothing);
    });

    testWidgets('an invalid email shows an error', (tester) async {
      await pumpScreen(tester, const EmailScreen(), TestEnv());

      await tester.enterText(find.byType(TextFormField), 'abc');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('a valid email opens the OTP screen', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, const EmailScreen(), env);

      await tester.enterText(find.byType(TextFormField), 'a@b.co');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Enter OTP Code'), findsOneWidget);
      expect(env.auth.calls, isEmpty); // nothing is sent before the OTP step
    });
  });
}
