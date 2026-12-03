import 'package:crafty_bay/data/datasources/local_cart_datasource.dart';
import 'package:crafty_bay/data/repositories/guest_cart_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes_shop.dart';

Future<(SharedPreferences, FakeProductRepository)> setup() async {
  SharedPreferences.setMockInitialValues({});
  return (await SharedPreferences.getInstance(), FakeProductRepository());
}

GuestCartRepositoryImpl repo(SharedPreferences p, FakeProductRepository prod) =>
    GuestCartRepositoryImpl(LocalCartDataSource(p), prod);

void main() {
  test('starts empty', () async {
    final (prefs, prod) = await setup();
    expect(await repo(prefs, prod).getCart(), isEmpty);
  });

  test('add returns the product with the item', () async {
    final (prefs, prod) = await setup();
    final r = repo(prefs, prod);

    await r.addToCart('p1', quantity: 2, color: 'red', size: 'M');
    final item = (await r.getCart()).single;

    expect(item.product.id, 'p1');
    expect(item.quantity, 2);
    expect(item.color, 'red');
    expect(item.total, 200);
  });

  test('adding the same product, color and size again raises the quantity', () async {
    final (prefs, prod) = await setup();
    final r = repo(prefs, prod);

    await r.addToCart('p1', color: 'red');
    await r.addToCart('p1', color: 'red');
    await r.addToCart('p1', color: 'blue');

    final items = await r.getCart();
    expect(items.length, 2);
    expect(items.first.quantity, 2);
  });

  test('update and delete', () async {
    final (prefs, prod) = await setup();
    final r = repo(prefs, prod);
    await r.addToCart('p1');
    await r.addToCart('p2');
    final id = (await r.getCart()).first.id;

    await r.updateCartItem(id, 5);
    expect((await r.getCart()).first.quantity, 5);

    await r.deleteCartItem(id);
    expect((await r.getCart()).single.product.id, 'p2');
  });

  test('the cart survives an app restart (new repository)', () async {
    final (prefs, prod) = await setup();
    await repo(prefs, prod).addToCart('p1');

    expect((await repo(prefs, prod).getCart()).single.product.id, 'p1');
  });

  test('a product that no longer exists is skipped', () async {
    final (prefs, prod) = await setup();
    final r = repo(prefs, prod);
    await r.addToCart('p1');
    await r.addToCart('gone');

    expect((await r.getCart()).map((e) => e.product.id), ['p1']);
  });

  test('clear removes everything', () async {
    final (prefs, prod) = await setup();
    final r = repo(prefs, prod);
    await r.addToCart('p1');

    await r.clear();

    expect(await r.getCart(), isEmpty);
  });

  test('corrupted data gives an empty cart, not a crash', () async {
    SharedPreferences.setMockInitialValues({'guest_cart': 'not json'});
    final prefs = await SharedPreferences.getInstance();

    expect(LocalCartDataSource(prefs).read(), isEmpty);
  });
}
