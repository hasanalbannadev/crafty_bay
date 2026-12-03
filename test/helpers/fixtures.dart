import 'package:crafty_bay/data/models/category_model.dart';
import 'package:crafty_bay/data/models/product_model.dart';
import 'package:crafty_bay/data/models/review_model.dart';
import 'package:crafty_bay/data/models/user_model.dart';

/// Sample data for tests (shaped like the API responses)

const userJson = {
  '_id': 'u1',
  'first_name': 'Rahim',
  'last_name': 'Uddin',
  'email': 'rahim@mail.com',
  'phone': '01700000000',
  'city': 'Dhaka',
  'address': 'Mirpur',
};

UserModel sampleUser() => UserModel.fromJson(userJson);

Map<String, dynamic> productJson({
  String id = 'p1',
  String? title,
  num price = 100,
  List<String> colors = const [],
  List<String> sizes = const [],
  List<String> tags = const [],
  List<String> categories = const ['c1'],
}) =>
    {
      '_id': id,
      'title': title ?? 'Shoe $id',
      'slug': 'shoe-$id',
      'current_price': price,
      'description': 'Nice shoe',
      'colors': colors,
      'sizes': sizes,
      'tags': tags,
      'categories': categories,
      'photos': <String>[],
      'quantity': 10,
    };

ProductModel product({
  String id = 'p1',
  String? title,
  num price = 100,
  List<String> colors = const [],
  List<String> sizes = const [],
  List<String> tags = const [],
  List<String> categories = const ['c1'],
}) =>
    ProductModel.fromJson(productJson(
      id: id,
      title: title,
      price: price,
      colors: colors,
      sizes: sizes,
      tags: tags,
      categories: categories,
    ));

CategoryModel category(String id, String title) => CategoryModel.fromJson({
      '_id': id,
      'title': title,
      'slug': title.toLowerCase(),
      'icon': '',
    });

ReviewModel review(String id, String userId, String comment, num rating) =>
    ReviewModel.fromJson({
      '_id': id,
      'product': 'p1',
      'user': {'_id': userId, 'first_name': 'User', 'last_name': id},
      'comment': comment,
      'rating': rating,
    });

Map<String, dynamic> orderJson(String id, String status) => {
      '_id': id,
      'status': status,
      'payment_method': 'cod',
      'total_amount': 300,
      'createdAt': '2026-12-01',
      'items': [
        {
          'product': {'title': 'Shoe p1'},
          'quantity': 2,
        }
      ],
      'shipping_address': {
        'full_name': 'Rahim Uddin',
        'address': 'Mirpur',
        'city': 'Dhaka',
        'postal_code': '1216',
        'phone': '01700000000',
      },
    };
