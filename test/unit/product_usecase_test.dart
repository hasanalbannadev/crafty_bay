import 'package:crafty_bay/domain/entities/order_entity.dart';
import 'package:crafty_bay/domain/usecases/auth_usecases.dart';
import 'package:crafty_bay/domain/usecases/cart_usecases.dart';
import 'package:crafty_bay/domain/usecases/order_usecases.dart';
import 'package:crafty_bay/domain/usecases/product_usecases.dart';
import 'package:crafty_bay/presentation/providers/product_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';
import '../helpers/test_env.dart';

void main() {
  group('ProductQuery', () {
    test('equal filters are equal (needed for the provider cache)', () {
      const a = ProductQuery(category: 'c1', count: 10);
      const b = ProductQuery(category: 'c1', count: 10);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == const ProductQuery(category: 'c2', count: 10), isFalse);
    });
  });

  group('homeProductsProvider', () {
    test('only products with the tag are returned when some match', () async {
      final env = TestEnv();
      env.product.items = [
        product(id: 'p1', tags: ['popular']),
        product(id: 'p2'),
      ];
      final r = await env.container.read(homeProductsProvider('popular').future);
      expect(r.map((p) => p.id), ['p1']);
    });

    test('all products are returned when none has the tag', () async {
      final env = TestEnv();
      final r = await env.container.read(homeProductsProvider('special').future);
      expect(r.length, 2);
    });
  });

  group('use cases pass the right values to the repository', () {
    test('GetProductsUseCase passes the filter', () async {
      final env = TestEnv();
      await GetProductsUseCase(env.product)(brand: 'b1', category: 'c1', tag: 't');
      expect(env.product.lastFilters, {'brand': 'b1', 'category': 'c1', 'tag': 't'});
    });

    test('GetProductByIdUseCase', () async {
      final env = TestEnv();
      expect((await GetProductByIdUseCase(env.product)('p2')).id, 'p2');
    });

    test('LoginUseCase', () async {
      final env = TestEnv();
      final user = await LoginUseCase(env.auth)('a@b.co', 'pw');
      expect(user.id, 'u1');
      expect(env.auth.calls, ['login:a@b.co']);
    });

    test('AddToCartUseCase and GetCartUseCase', () async {
      final env = TestEnv();
      await AddToCartUseCase(env.cart)('p1', quantity: 3, color: 'red');
      final items = await GetCartUseCase(env.cart)();
      expect(items.single.quantity, 3);
      expect(items.single.color, 'red');
    });

    test('CreateOrderUseCase returns the payment url for ssl', () async {
      final env = TestEnv()..order.paymentUrl = 'https://pay.example/x';
      const addr = ShippingAddress(
        fullName: 'A',
        address: 'B',
        city: 'Dhaka',
        postalCode: '1216',
        phone: '017',
      );
      final url = await CreateOrderUseCase(env.order)(
        paymentMethod: 'ssl',
        shipping: addr,
        redirectUrl: 'https://x.y',
      );
      expect(url, 'https://pay.example/x');

      final cod = await CreateOrderUseCase(env.order)(
        paymentMethod: 'cod',
        shipping: addr,
        redirectUrl: 'https://x.y',
      );
      expect(cod, isNull);
    });
  });
}
