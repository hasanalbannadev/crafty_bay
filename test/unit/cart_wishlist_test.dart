import 'package:crafty_bay/presentation/providers/auth_provider.dart';
import 'package:crafty_bay/presentation/providers/cart_provider.dart';
import 'package:crafty_bay/presentation/providers/wishlist_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_env.dart';

void main() {
  group('CartNotifier (guest)', () {
    test('starts with an empty cart', () async {
      final env = TestEnv();
      expect(await env.container.read(cartProvider.future), isEmpty);
    });

    test('add puts the item in the list with color and size', () async {
      final env = TestEnv();
      await env.container.read(cartProvider.future);

      await env.container
          .read(cartProvider.notifier)
          .add('p1', quantity: 2, color: 'red', size: 'XL');

      final items = env.container.read(cartProvider).value!;
      expect(items.length, 1);
      expect(items.first.quantity, 2);
      expect(items.first.color, 'red');
      expect(items.first.size, 'XL');
    });

    test('updateQty and remove', () async {
      final env = TestEnv();
      await env.container.read(cartProvider.future);
      final n = env.container.read(cartProvider.notifier);

      await n.add('p1');
      final id = env.container.read(cartProvider).value!.first.id;

      await n.updateQty(id, 5);
      expect(env.container.read(cartProvider).value!.first.quantity, 5);
      expect(env.container.read(cartProvider).value!.first.total, 500);

      await n.remove(id);
      expect(env.container.read(cartProvider).value, isEmpty);
    });
  });

  group('WishlistNotifier', () {
    test('toggle adds the first time and removes the second time', () async {
      final env = TestEnv()..auth.token = true;
      await env.container.read(authProvider.future);
      await env.container.read(wishlistProvider.future);
      final n = env.container.read(wishlistProvider.notifier);

      await n.toggle('p1');
      expect(env.container.read(isWishedProvider('p1')), isTrue);
      expect(env.container.read(isWishedProvider('p2')), isFalse);

      await n.toggle('p1');
      expect(env.container.read(isWishedProvider('p1')), isFalse);
      expect(env.wishlist.items, isEmpty);
    });

    test('a guest wishlist is always empty', () async {
      final env = TestEnv();
      await env.container.read(authProvider.future);
      expect(await env.container.read(wishlistProvider.future), isEmpty);
    });

    test('several products are kept separately', () async {
      final env = TestEnv()..auth.token = true;
      await env.container.read(authProvider.future);
      await env.container.read(wishlistProvider.future);
      final n = env.container.read(wishlistProvider.notifier);

      await n.toggle('p1');
      await n.toggle('p2');
      await n.toggle('p1');

      expect(env.container.read(isWishedProvider('p2')), isTrue);
      expect(env.container.read(wishlistProvider).value!.length, 1);
    });
  });
}
