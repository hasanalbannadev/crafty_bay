import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/core/storage/token_storage.dart';
import 'package:crafty_bay/core/utils/ui_utils.dart';
import 'package:crafty_bay/core/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('validators', () {
    test('requiredField', () {
      expect(requiredField(null), isNotNull);
      expect(requiredField('   '), isNotNull);
      expect(requiredField('a'), isNull);
    });

    test('emailField', () {
      expect(emailField(''), 'Enter your email');
      expect(emailField('abc'), 'Enter a valid email');
      expect(emailField('a@b'), 'Enter a valid email');
      expect(emailField(' a@b.co '), isNull);
    });
  });

  group('ui_utils', () {
    test('money hides decimals for whole numbers', () {
      expect(money(100), '\$100');
      expect(money(0), '\$0');
      expect(money(12.5), '\$12.50');
      expect(money(99.99), '\$99.99');
    });

    test('colorFromName reads color names', () {
      expect(colorFromName('red'), Colors.red);
      expect(colorFromName(' Black '), Colors.black);
      expect(colorFromName('GREY'), Colors.grey);
    });

    test('colorFromName reads hex values', () {
      expect(colorFromName('#00ff00'), const Color(0xFF00FF00));
      expect(colorFromName('ff112233'), const Color(0xFF112233));
    });

    test('colorFromName falls back to grey', () {
      expect(colorFromName('xyz'), Colors.grey);
      expect(colorFromName(''), Colors.grey);
    });
  });

  group('TokenStorage', () {
    test('save, read, clear', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = TokenStorage(await SharedPreferences.getInstance());

      expect(storage.token, isNull);
      await storage.save('abc');
      expect(storage.token, 'abc');
      await storage.clear();
      expect(storage.token, isNull);
    });
  });

  test('ApiException keeps the message and status code', () {
    const e = ApiException('Oops', 401);
    expect(e.toString(), 'Oops');
    expect(e.statusCode, 401);
  });
}
