import 'package:crafty_bay/presentation/providers/auth_provider.dart';
import 'package:crafty_bay/presentation/providers/cart_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_env.dart';

void main() {
  group('Guest cart → server cart', () {
    test('adding while signed out only touches the phone cart', () async {
      final env = TestEnv();
      await env.container.read(authProvider.future);
      await env.container.read(cartProvider.future);

      await env.container.read(cartProvider.notifier).add('p1', quantity: 2);

      expect(env.guestCart.items.single.quantity, 2);
      expect(env.cart.items, isEmpty);
    });

    test('signing in moves the guest cart to the server and empties the phone cart', () async {
      final env = TestEnv();
      await env.container.read(authProvider.future);
      await env.container.read(cartProvider.future);
      final cart = env.container.read(cartProvider.notifier);
      await cart.add('p1', quantity: 2, color: 'red', size: 'M');
      await cart.add('p2');

      await env.container.read(authProvider.notifier).login('a@b.co', '123456');
      final items = await env.container.read(cartProvider.future);

      expect(items.map((e) => e.product.id), ['p1', 'p2']);
      expect(items.first.quantity, 2);
      expect(items.first.color, 'red');
      expect(env.cart.items.length, 2);
      expect(env.guestCart.items, isEmpty);
      expect(env.guestCart.clears, 1);
    });

    test('an empty guest cart does not call clear', () async {
      final env = TestEnv()..auth.token = true;
      await env.container.read(authProvider.future);
      await env.container.read(cartProvider.future);

      expect(env.guestCart.clears, 0);
    });

    test('when signed in, add goes straight to the server cart', () async {
      final env = TestEnv()..auth.token = true;
      await env.container.read(authProvider.future);
      await env.container.read(cartProvider.future);

      await env.container.read(cartProvider.notifier).add('p1');

      expect(env.cart.items.single.product.id, 'p1');
      expect(env.guestCart.items, isEmpty);
    });

    test('logging out shows the (empty) guest cart again', () async {
      final env = TestEnv()..auth.token = true;
      await env.container.read(authProvider.future);
      await env.container.read(cartProvider.future);
      await env.container.read(cartProvider.notifier).add('p1');

      await env.container.read(authProvider.notifier).logout();
      final items = await env.container.read(cartProvider.future);

      expect(items, isEmpty);
      expect(env.cart.items.length, 1); // the server cart is unchanged
    });
  });
}
