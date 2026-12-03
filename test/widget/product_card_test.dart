import 'package:crafty_bay/presentation/widgets/product_card.dart';
import 'package:crafty_bay/presentation/widgets/wishlist_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('ProductCard', () {
    Widget card() => Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 172,
              child: ProductCard(product: product(id: 'p1', price: 100)),
            ),
          ),
        );

    testWidgets('shows name, price and rating', (tester) async {
      await pumpScreen(tester, card(), TestEnv());

      expect(find.text('Shoe p1'), findsOneWidget);
      expect(find.text('\$100'), findsOneWidget);
      expect(find.text('-'), findsOneWidget); // no rating
    });

    testWidgets('the heart opens the login screen for a guest', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, card(), env);

      await tester.tap(find.byType(WishlistButton));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(env.wishlist.items, isEmpty);
    });

    testWidgets('the heart adds to the wishlist and removes it on a second tap', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, card(), env);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      await tester.tap(find.byType(WishlistButton));
      await tester.pumpAndSettle();
      expect(env.wishlist.items.single.product.id, 'p1');
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      await tester.tap(find.byType(WishlistButton));
      await tester.pumpAndSettle();
      expect(env.wishlist.items, isEmpty);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('tapping the card opens Product Details', (tester) async {
      await pumpScreen(tester, card(), TestEnv());

      await tester.tap(find.text('Shoe p1'));
      await tester.pumpAndSettle();

      expect(find.text('Product Details'), findsOneWidget);
    });
  });
}
