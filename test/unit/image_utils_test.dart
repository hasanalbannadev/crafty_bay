import 'package:crafty_bay/core/constants/api_constants.dart';
import 'package:crafty_bay/core/utils/json_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('absoluteUrl', () {
    test('keeps full urls', () {
      expect(absoluteUrl('https://x.com/a.png'), 'https://x.com/a.png');
    });

    test('adds the server origin to relative paths', () {
      expect(absoluteUrl('/uploads/a.png'), '${ApiConstants.origin}/uploads/a.png');
      expect(absoluteUrl('uploads/a.png'), '${ApiConstants.origin}/uploads/a.png');
    });

    test('returns an empty string for empty input', () {
      expect(absoluteUrl(''), '');
    });
  });

  group('imageUrl', () {
    test('reads a plain string', () {
      expect(imageUrl('https://x.com/a.png'), 'https://x.com/a.png');
    });

    test('reads a url inside an object', () {
      expect(imageUrl({'url': 'https://x.com/b.png'}), 'https://x.com/b.png');
    });

    test('returns an empty string for null', () {
      expect(imageUrl(null), '');
    });
  });

  test('firstImage uses the first key that has an image', () {
    final json = {'icon': '', 'image': 'https://x.com/c.png'};
    expect(firstImage(json, ['icon', 'image']), 'https://x.com/c.png');
    expect(firstImage(json, ['photo']), '');
  });

  test('imageList reads strings and objects and skips empty ones', () {
    final list = imageList([
      'https://x.com/1.png',
      {'url': 'https://x.com/2.png'},
      '',
    ]);
    expect(list, ['https://x.com/1.png', 'https://x.com/2.png']);
  });
}
