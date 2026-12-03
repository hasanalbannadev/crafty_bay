import 'package:crafty_bay/core/utils/passwordless.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('derivedPassword', () {
    test('is stable for the same email', () {
      expect(derivedPassword('a@b.co'), derivedPassword('a@b.co'));
    });

    test('ignores case and surrounding spaces', () {
      expect(derivedPassword(' A@B.co '), derivedPassword('a@b.co'));
    });

    test('differs between emails and is long enough for the API', () {
      expect(derivedPassword('a@b.co'), isNot(derivedPassword('c@d.co')));
      expect(derivedPassword('a@b.co').length, greaterThanOrEqualTo(6));
    });
  });
}
