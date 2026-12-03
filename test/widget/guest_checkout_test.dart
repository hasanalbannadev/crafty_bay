import 'package:crafty_bay/presentation/screens/cart_screen.dart';
import 'package:crafty_bay/presentation/screens/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

/// Walks through Welcome Back -> Enter OTP Code with an existing account.
Future<void> login(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), 'a@b.co');
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
  for (var i = 0; i < 4; i++) {
    await tester.enterText(find.byType(TextField).at(i), '${i + 1}');
  }
  await tester.tap(find.text('Next'));
  await tester.pumpAndSettle();
}

void main() {
  group('Login is only needed at checkout', () {
    Future<TestEnv> guestWithItem(WidgetTester tester) async {
      final env = TestEnv();
      await env.guestCart.addToCart('p1', quantity: 2); // 100 x 2
      await pumpScreen(tester, const CartScreen(), env);
      return env;
    }

    testWidgets('a guest can see the cart without signing in', (tester) async {
      await guestWithItem(tester);

      expect(find.text('Shoe p1'), findsOneWidget);
      expect(find.text('\$200'), findsOneWidget);
      expect(find.text('Welcome Back'), findsNothing);
    });

    testWidgets('plus changes the phone cart for a guest', (tester) async {
      final env = await guestWithItem(tester);

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      expect(env.guestCart.items.single.quantity, 3);
      expect(env.cart.items, isEmpty);
    });

    testWidgets('Checkout opens the Welcome Back screen', (tester) async {
      final env = await guestWithItem(tester);

      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(env.order.created, isEmpty);
    });

    testWidgets('after signing in the cart moves to the server and the order is placed',
        (tester) async {
      final env = await guestWithItem(tester);

      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();
      await login(tester);

      expect(find.text('Welcome Back'), findsNothing);
      expect(find.text('Enter OTP Code'), findsNothing);
      expect(env.guestCart.items, isEmpty);
      expect(env.order.created, ['cod|Dhaka|1000']);
      expect(find.text('Order placed successfully'), findsOneWidget);
    });

    testWidgets('going back without signing in places no order', (tester) async {
      final env = await guestWithItem(tester);

      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      expect(env.order.created, isEmpty);
      expect(env.cart.items, isEmpty);
    });

    testWidgets('a signed in user checks out directly', (tester) async {
      final env = TestEnv()..auth.token = true;
      await env.cart.addToCart('p1');
      await pumpScreen(tester, const CartScreen(), env);

      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsNothing);
      expect(env.order.created, ['cod|Dhaka|1000']);
    });
  });

  group('WishlistScreen (guest)', () {
    testWidgets('shows a sign in prompt', (tester) async {
      await pumpScreen(tester, const WishlistScreen(), TestEnv());

      expect(find.text('Sign in to see your wish list'), findsOneWidget);
    });

    testWidgets('Login opens the Welcome Back screen', (tester) async {
      await pumpScreen(tester, const WishlistScreen(), TestEnv());

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
    });
  });
}
