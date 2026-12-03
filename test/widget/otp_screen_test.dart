import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/presentation/screens/otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('OtpScreen', () {
    const screen = OtpScreen(email: 'a@b.co');

    Future<void> typeOtp(WidgetTester tester, String code) async {
      for (var i = 0; i < code.length; i++) {
        await tester.enterText(find.byType(TextField).at(i), code[i]);
      }
    }

    Finder countdown(String s) => find.byWidgetPredicate(
        (w) => w is Text && (w.textSpan?.toPlainText() ?? '').contains(s));

    testWidgets('shows the design texts and 4 boxes', (tester) async {
      await pumpScreen(tester, screen, TestEnv());

      expect(find.text('Enter OTP Code'), findsOneWidget);
      expect(find.text('A 4 Digit OTP Code has been Sent'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(4));
      expect(find.text('Next'), findsOneWidget);
      expect(countdown('This code will expire in 120s'), findsOneWidget);
    });

    testWidgets('an incomplete code shows an error', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, screen, env);

      await typeOtp(tester, '12');
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Enter the 4 digit OTP'), findsOneWidget);
      expect(env.auth.calls, isEmpty);
    });

    testWidgets('an existing user is signed in', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, screen, env);

      await typeOtp(tester, '1234');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(env.auth.calls, ['login:a@b.co']);
      expect(env.auth.token, isTrue);
    });

    testWidgets('a new email continues to Complete Profile', (tester) async {
      final env = TestEnv()
        ..auth.loginError = const ApiException('User not found', 404);
      await pumpScreen(tester, screen, env);

      await typeOtp(tester, '1234');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Complete Profile'), findsOneWidget);
      expect(env.auth.token, isFalse);
    });

    testWidgets('Resend Code is enabled after 120 seconds', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, screen, env);

      TextButton resend() => tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Resend Code'));

      await tester.pump(const Duration(seconds: 121));
      expect(countdown('0s'), findsOneWidget);

      await tester.tap(find.text('Resend Code'));
      await tester.pump();
      await tester.pump();

      expect(resend().onPressed, isNotNull);
      expect(env.auth.calls, ['resendOtp:a@b.co']);
      expect(countdown('120s'), findsOneWidget); // timer restarted
      expect(find.text('A new OTP has been sent'), findsOneWidget);
    });
  });
}
