import 'package:crafty_bay/presentation/screens/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('MainShell (bottom navigation)', () {
    testWidgets('tabs can be switched', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const AuthGate(), env);

      Finder nav(String label) => find.descendant(
          of: find.byType(BottomNavigationBar), matching: find.text(label));

      await tester.tap(nav('Wish'));
      await tester.pumpAndSettle();
      expect(find.text('Your wish list is empty'), findsOneWidget);

      await tester.tap(nav('Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Your cart is empty'), findsOneWidget);

      await tester.tap(nav('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('Food'), findsOneWidget);

      await tester.tap(nav('Home'));
      await tester.pumpAndSettle();
      expect(find.text('All Categories'), findsOneWidget);
    });

    testWidgets('guest cart items are counted in the badge', (tester) async {
      final env = TestEnv();
      await env.guestCart.addToCart('p1');
      await pumpScreen(tester, const AuthGate(), env);

      expect(
        find.descendant(
            of: find.byType(BottomNavigationBar), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('the badge shows the number of cart items', (tester) async {
      final env = TestEnv()..auth.token = true;
      await env.cart.addToCart('p1');
      await env.cart.addToCart('p2');
      await pumpScreen(tester, const AuthGate(), env);

      expect(
        find.descendant(
            of: find.byType(BottomNavigationBar), matching: find.text('2')),
        findsOneWidget,
      );
    });

    testWidgets('back on another tab returns to Home', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const AuthGate(), env);

      await tester.tap(find.descendant(
          of: find.byType(BottomNavigationBar), matching: find.text('Wish')));
      await tester.pumpAndSettle();
      expect(find.text('Your wish list is empty'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new)); // the TabAppBar arrow
      await tester.pumpAndSettle();
      expect(find.text('All Categories'), findsOneWidget);
    });
  });
}
