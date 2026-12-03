import 'package:crafty_bay/presentation/providers/auth_provider.dart';
import 'package:crafty_bay/presentation/screens/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('CartScreen', () {
    Future<TestEnv> twoItems(WidgetTester tester) async {
      final env = TestEnv()..auth.token = true;
      await env.cart.addToCart('p1', color: 'red', size: 'M'); // 100 × 1
      await env.cart.addToCart('p2', quantity: 2); //            100 × 2
      await pumpScreen(tester, const CartScreen(), env);
      return env;
    }

    testWidgets('an empty cart shows a message', (tester) async {
      await pumpScreen(tester, const CartScreen(), TestEnv());

      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);
    });

    testWidgets('shows items, color/size and the total price', (tester) async {
      await twoItems(tester);

      expect(find.text('Shoe p1'), findsOneWidget);
      expect(find.text('Shoe p2'), findsOneWidget);
      expect(find.text('Color: red, Size: M'), findsOneWidget);
      expect(find.text('Total Price'), findsOneWidget);
      expect(find.text('\$300'), findsOneWidget);
    });

    testWidgets('the plus button raises quantity and total', (tester) async {
      final env = await twoItems(tester);

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      expect(env.cart.items.first.quantity, 2);
      expect(find.text('\$400'), findsOneWidget);
    });

    testWidgets('the minus button lowers the quantity', (tester) async {
      final env = await twoItems(tester);

      await tester.tap(find.byIcon(Icons.remove).last); // p2: 2 → 1
      await tester.pumpAndSettle();

      expect(env.cart.items.last.quantity, 1);
      expect(find.text('\$200'), findsOneWidget);
    });

    testWidgets('delete removes the item', (tester) async {
      final env = await twoItems(tester);

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      expect(env.cart.items.length, 1);
      expect(find.text('Shoe p1'), findsNothing);
      expect(find.text('\$200'), findsOneWidget);
    });

    testWidgets('removing every item empties the cart', (tester) async {
      final env = await twoItems(tester);

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      expect(env.cart.items, isEmpty);
      expect(find.text('Your cart is empty'), findsOneWidget);
    });
  });

  group('Checkout', () {
    testWidgets('places a cash on delivery order from the profile',
        (tester) async {
      final env = TestEnv()..auth.token = true;
      await env.cart.addToCart('p1');
      await pumpScreen(tester, const CartScreen(), env);

      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();

      expect(env.order.created, ['cod|Dhaka|1000']);
      expect(find.text('Order placed successfully'), findsOneWidget);
    });

    testWidgets('a failed order shows the error message', (tester) async {
      final env = TestEnv()..auth.token = true;
      await env.cart.addToCart('p1');
      await pumpScreen(tester, const CartScreen(), env);
      await env.container
          .read(authProvider.notifier)
          .updateProfile({'address': ''});
      await tester.pump();

      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();

      expect(env.order.created, isEmpty);
      expect(find.text('Add a shipping address in your profile first'),
          findsOneWidget);
    });
  });
}
