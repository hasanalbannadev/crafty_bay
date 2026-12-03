import 'package:crafty_bay/presentation/screens/product_details_screen.dart';
import 'package:crafty_bay/presentation/widgets/wishlist_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('ProductDetailsScreen', () {
    const screen = ProductDetailsScreen(productId: 'p1');

    TestEnv envWithProduct() {
      final env = TestEnv();
      env.product.items = [
        product(
          id: 'p1',
          price: 100,
          colors: ['red', 'blue'],
          sizes: ['M', 'XL'],
        ),
      ];
      return env;
    }

    testWidgets('shows name, color, size and description', (tester) async {
      await pumpScreen(tester, screen, envWithProduct());

      expect(find.text('Shoe p1'), findsOneWidget);
      expect(find.text('Color'), findsOneWidget);
      expect(find.text('Size'), findsOneWidget);
      expect(find.text('XL'), findsOneWidget);
      expect(find.text('Nice shoe'), findsOneWidget);
      expect(find.text('\$100'), findsOneWidget);
    });

    testWidgets('plus raises the price with the quantity', (tester) async {
      await pumpScreen(tester, screen, envWithProduct());

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      expect(find.text('02'), findsOneWidget);
      expect(find.text('\$200'), findsOneWidget);
    });

    testWidgets('Add To Cart sends quantity, color and size', (tester) async {
      final env = envWithProduct();
      await pumpScreen(tester, screen, env);

      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.text('XL'));
      await tester.pump();
      await tester.tap(find.text('Add To Cart'));
      await tester.pumpAndSettle();

      // signed out: the cart is kept on the phone (guest), not on the server
      final item = env.guestCart.items.single;
      expect(item.product.id, 'p1');
      expect(item.quantity, 2);
      expect(item.color, 'red'); // the first color is preselected
      expect(item.size, 'XL');
      expect(env.cart.items, isEmpty);
      expect(find.text('Added to cart'), findsOneWidget);
      expect(find.text('Welcome Back'), findsNothing); // no login needed
    });

    testWidgets('when signed in, Add To Cart goes to the server cart', (tester) async {
      final env = envWithProduct()..auth.token = true;
      await pumpScreen(tester, screen, env);

      await tester.tap(find.text('Add To Cart'));
      await tester.pumpAndSettle();

      expect(env.cart.items.single.product.id, 'p1');
      expect(env.guestCart.items, isEmpty);
    });

    testWidgets('the bottom nav is there with the Cart tab highlighted', (tester) async {
      await pumpScreen(tester, screen, envWithProduct());

      final nav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar));
      expect(nav.currentIndex, 2);
    });

    testWidgets('the heart adds to the wishlist', (tester) async {
      final env = envWithProduct()..auth.token = true;
      await pumpScreen(tester, screen, env);

      await tester.tap(find.byType(WishlistButton));
      await tester.pumpAndSettle();

      expect(env.wishlist.items.single.product.id, 'p1');
    });

    testWidgets('Reviews opens the review list', (tester) async {
      await pumpScreen(tester, screen, envWithProduct());

      await tester.tap(find.text('Reviews'));
      await tester.pumpAndSettle();

      expect(find.text('Reviews (2)'), findsOneWidget);
    });

    testWidgets('shows the average rating (4 and 3 = 3.5)', (tester) async {
      await pumpScreen(tester, screen, envWithProduct());

      expect(find.text('3.5'), findsOneWidget);
    });

    testWidgets('a missing product shows an error and retry', (tester) async {
      final env = TestEnv();
      env.product.items = [];
      await pumpScreen(tester, screen, env);

      expect(find.text('Product not found'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });
}
