import 'package:crafty_bay/core/utils/json_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('unwrap', () {
    test('unwraps nested data', () {
      expect(unwrap({'data': {'data': 5}}), 5);
    });

    test('returns the value itself when there is no data', () {
      expect(unwrap({'a': 1}), {'a': 1});
    });
  });

  group('asList', () {
    test('data is already a list', () {
      final r = asList({'data': [{'_id': '1'}, {'_id': '2'}]});
      expect(r.length, 2);
      expect(r.first['_id'], '1');
    });

    test('a list named items inside data', () {
      final r = asList({
        'status': 'ok',
        'data': {'items': [{'_id': '1'}], 'total': 1},
      });
      expect(r.length, 1);
    });

    test('works with {products: [...]} and no data', () {
      expect(asList({'products': [{'_id': '1'}]}).length, 1);
    });

    test('empty, null or odd data gives an empty list', () {
      expect(asList(null), isEmpty);
      expect(asList({'data': {}}), isEmpty);
      expect(asList({'data': 'text'}), isEmpty);
    });

    test('non-Map list entries are dropped', () {
      expect(asList({'data': [1, 'x', {'a': 1}]}).length, 1);
    });
  });

  group('asMap', () {
    test('reads the object under a given key', () {
      final m = asMap({'data': {'user': {'a': 1}}}, ['user']);
      expect(m, {'a': 1});
    });

    test('returns data itself when the key is missing', () {
      expect(asMap({'data': {'a': 1}}, ['user']), {'a': 1});
    });

    test('an empty Map for non-Map input', () {
      expect(asMap({'data': 'x'}), isEmpty);
    });
  });

  group('findString', () {
    test('finds a deeply nested token', () {
      final body = {
        'data': {
          'list': [
            {'token': 'T'}
          ]
        }
      };
      expect(findString(body, ['token']), 'T');
    });

    test('any one of several keys is enough', () {
      expect(findString({'accessToken': 'A'}, ['token', 'accessToken']), 'A');
    });

    test('null for an empty or missing string', () {
      expect(findString({'token': ''}, ['token']), isNull);
      expect(findString({'x': 1}, ['token']), isNull);
    });
  });

  group('idOf / converter', () {
    test('idOf', () {
      expect(idOf({'_id': 'a'}), 'a');
      expect(idOf({'id': 'b'}), 'b');
      expect(idOf('c'), 'c');
      expect(idOf(null), isNull);
    });

    test('str, toDouble, toInt', () {
      expect(str(null), '');
      expect(str(12), '12');
      expect(toDouble('12.5'), 12.5);
      expect(toDouble(null), 0);
      expect(toDouble(7), 7.0);
      expect(toInt('7'), 7);
      expect(toInt(3.9), 3);
      expect(toInt('abc'), 0);
    });

    test('toStringList', () {
      expect(toStringList(['a', 1]), ['a', '1']);
      expect(toStringList(null), isEmpty);
    });
  });
}
