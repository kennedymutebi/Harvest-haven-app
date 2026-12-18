import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';

void main() {
  group('JsonParsers', () {
    test('parseInt handles int, double, decimal string, comma string, null', () {
      expect(JsonParsers.parseInt(42), 42);
      expect(JsonParsers.parseInt(42.6), 43);
      expect(JsonParsers.parseInt('1000.00'), 1000);
      expect(JsonParsers.parseInt('1,250.50'), 1251);
      expect(JsonParsers.parseInt(null, fallback: 7), 7);
      expect(JsonParsers.parseInt('bad', fallback: 3), 3);
    });

    test('parseDouble handles num, string, comma string, null', () {
      expect(JsonParsers.parseDouble(12.5), 12.5);
      expect(JsonParsers.parseDouble('12.50'), 12.5);
      expect(JsonParsers.parseDouble('1,200.25'), 1200.25);
      expect(JsonParsers.parseDouble(null, fallback: 1.5), 1.5);
    });

    test('parseBool handles bool, int, string, null', () {
      expect(JsonParsers.parseBool(true), isTrue);
      expect(JsonParsers.parseBool(1), isTrue);
      expect(JsonParsers.parseBool('true'), isTrue);
      expect(JsonParsers.parseBool('0'), isFalse);
      expect(JsonParsers.parseBool(null, fallback: true), isTrue);
    });

    test('parseNullableDateTime handles valid ISO dates and invalid inputs', () {
      expect(JsonParsers.parseNullableDateTime('2026-10-04'), DateTime(2026, 10, 4));
      expect(JsonParsers.parseNullableDateTime(''), isNull);
      expect(JsonParsers.parseNullableDateTime(null), isNull);
      expect(JsonParsers.parseNullableDateTime('not-a-date'), isNull);
    });

    test('extractMapList supports raw lists and keyed pagination envelopes', () {
      expect(
        JsonParsers.extractMapList([
          {'id': '1'}
        ]),
        [
          {'id': '1'}
        ],
      );
      expect(
        JsonParsers.extractMapList({
          'results': [
            {'id': '2'}
          ]
        }),
        [
          {'id': '2'}
        ],
      );
      expect(JsonParsers.extractMapList({'empty': true}), isEmpty);
    });
  });
}
