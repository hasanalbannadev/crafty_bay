import 'package:crafty_bay/core/constants/api_constants.dart';
import 'package:crafty_bay/data/models/cart_item_model.dart';
import 'package:crafty_bay/data/models/category_model.dart';
import 'package:crafty_bay/data/models/order_model.dart';
import 'package:crafty_bay/data/models/product_model.dart';
import 'package:crafty_bay/data/models/review_model.dart';
import 'package:crafty_bay/data/models/slide_model.dart';
import 'package:crafty_bay/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  group('UserModel', () {
    test('plain JSON', () {
      final u = UserModel.fromJson(userJson);
      expect(u.id, 'u1');
      expect(u.fullName, 'Rahim Uddin');
      expect(u.city, 'Dhaka');
    });

    test('also reads data wrapped in {user: {...}}', () {
      final u = UserModel.fromJson({'user': userJson});
      expect(u.email, 'rahim@mail.com');
    });

    test('missing fields become empty strings', () {
      final u = UserModel.fromJson({'_id': 'x'});
      expect(u.phone, '');
      expect(u.avatarUrl, '');
    });
  });

  group('ProductModel', () {
    test('populated brand and categories', () {
      final p = ProductModel.fromJson({
        '_id': 'p1',
        'title': 'Shoe',
        'brand': {'_id': 'b1', 'title': 'Nike'},
        'categories': [
          {'_id': 'c1'},
          'c2'
        ],
        'current_price': 100,
        'regular_price': '150',
        'photos': ['a.png', 'b.png'],
        'colors': ['red'],
        'tags': ['popular'],
        'quantity': 5,
      });
      expect(p.brandId, 'b1');
      expect(p.categoryIds, ['c1', 'c2']);
      expect(p.currentPrice, 100);
      expect(p.regularPrice, 150);
      expect(p.image, '${ApiConstants.origin}/a.png'); // relative path made absolute
      expect(p.quantity, 5);
    });

    test('a missing regular_price falls back to current_price', () {
      expect(product(price: 80).regularPrice, 80);
    });

    test('a plain id string does not break parsing', () {
      final p = ProductModel.fromJson('p9');
      expect(p.id, 'p9');
      expect(p.photos, isEmpty);
      expect(p.image, '');
    });
  });

  group('CartItemModel', () {
    test('a quantity of 0 counts as 1 and the total is right', () {
      final c = CartItemModel.fromJson({
        '_id': 'ci1',
        'product': productJson(price: 100),
        'quantity': 0,
      });
      expect(c.quantity, 1);
      expect(c.total, 100);
    });

    test('a quantity of 3 triples the total', () {
      final c = CartItemModel.fromJson({
        '_id': 'ci1',
        'product': productJson(price: 40),
        'quantity': 3,
        'color': 'red',
        'size': 'M',
      });
      expect(c.total, 120);
      expect(c.color, 'red');
      expect(c.size, 'M');
    });
  });

  group('OrderModel', () {
    test('reads items, total and shipping', () {
      final o = OrderModel.fromJson(orderJson('o1', 'pending'));
      expect(o.totalAmount, 300);
      expect(o.itemLines, ['Shoe p1 × 2']);
      expect(o.shipping.city, 'Dhaka');
      expect(o.shipping.postalCode, '1216');
    });

    test('canCancel is only true for early statuses', () {
      bool can(String s) => OrderModel.fromJson(orderJson('o', s)).canCancel;
      expect(can('pending'), isTrue);
      expect(can('Confirmed'), isTrue);
      expect(can('processing'), isTrue);
      expect(can('shipped'), isFalse);
      expect(can('delivered'), isFalse);
      expect(can('canceled'), isFalse);
    });
  });

  group('ReviewModel / SlideModel / CategoryModel', () {
    test('a review carries the user name', () {
      final r = review('r1', 'u1', 'Good', 4);
      expect(r.userName, 'User r1');
      expect(r.userId, 'u1');
      expect(r.rating, 4);
    });

    test('an unpopulated user is named "User"', () {
      final r = ReviewModel.fromJson({'_id': 'r', 'user': 'u9', 'comment': 'x'});
      expect(r.userName, 'User');
      expect(r.userId, 'u9');
    });

    test('slide product, brand and category', () {
      final s = SlideModel.fromJson({
        '_id': 's1',
        'photo_url': 'x.png',
        'product': 'p1',
        'brand': {'_id': 'b1'},
      });
      expect(s.productId, 'p1');
      expect(s.brandId, 'b1');
      expect(s.categoryId, isNull);
    });

    test('category parent', () {
      final c = CategoryModel.fromJson({'_id': 'c1', 'title': 'A', 'parent': null});
      expect(c.parentId, isNull);
      final d = CategoryModel.fromJson({'_id': 'c2', 'parent': 'c1'});
      expect(d.parentId, 'c1');
    });
  });
}
