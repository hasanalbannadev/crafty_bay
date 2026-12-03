import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/data/models/user_model.dart';
import 'package:crafty_bay/domain/entities/brand_entity.dart';
import 'package:crafty_bay/domain/entities/category_entity.dart';
import 'package:crafty_bay/domain/entities/slide_entity.dart';
import 'package:crafty_bay/domain/entities/user_entity.dart';
import 'package:crafty_bay/domain/repositories/auth_repository.dart';
import 'package:crafty_bay/domain/repositories/catalog_repository.dart';

import 'fixtures.dart';

/// Auth repository that runs without a server. Every call is recorded in `calls`
class FakeAuthRepository implements AuthRepository {
  bool token = false;
  ApiException? loginError;
  ApiException? profileError;
  final List<String> calls = [];
  Map<String, dynamic>? lastSignup;
  Map<String, dynamic>? lastUpdate;
  UserEntity _user = sampleUser();

  @override
  bool get hasToken => token;

  @override
  Future<UserEntity> login(String email, String password) async {
    calls.add('login:$email');
    final e = loginError;
    if (e != null) throw e;
    token = true;
    return _user;
  }

  @override
  Future<void> signup(Map<String, dynamic> data) async {
    calls.add('signup');
    lastSignup = data;
  }

  @override
  Future<void> verifyOtp(String email, String otp) async {
    calls.add('verifyOtp:$email:$otp');
  }

  @override
  Future<void> resendOtp(String email) async {
    calls.add('resendOtp:$email');
  }

  @override
  Future<UserEntity> getProfile() async {
    final e = profileError;
    if (e != null) throw e;
    return _user;
  }

  @override
  Future<UserEntity> updateProfile(Map<String, dynamic> data) async {
    lastUpdate = data;
    _user = UserModel.fromJson({...userJson, ...data});
    return _user;
  }

  @override
  Future<void> logout() async {
    calls.add('logout');
    token = false;
  }
}

class FakeCatalogRepository implements CatalogRepository {
  List<CategoryEntity> categories = [
    category('c1', 'Electronics'),
    category('c2', 'Food'),
    category('c3', 'Fashion'),
    category('c4', 'Furniture'),
  ];
  List<SlideEntity> slides = [];
  List<BrandEntity> brands = [];

  @override
  Future<List<BrandEntity>> getBrands({int page = 1, int count = 20}) async =>
      brands;

  @override
  Future<BrandEntity> getBrand(String id) async =>
      brands.firstWhere((b) => b.id == id);

  @override
  Future<List<CategoryEntity>> getCategories(
          {int page = 1, int count = 50}) async =>
      categories;

  @override
  Future<CategoryEntity> getCategory(String id) async =>
      categories.firstWhere((c) => c.id == id);

  @override
  Future<List<SlideEntity>> getSlides() async => slides;
}
