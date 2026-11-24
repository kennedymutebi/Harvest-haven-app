import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';

void main() {
  group('Validators.required', () {
    test('returns the message for null, empty and spaces', () {
      expect(Validators.required(null, 'x'), 'x');
      expect(Validators.required('', 'x'), 'x');
      expect(Validators.required('   ', 'x'), 'x');
    });

    test('returns null for a real value', () {
      expect(Validators.required('kennedy', 'x'), isNull);
    });
  });

  group('Validators.minLength', () {
    test('fails below the minimum', () {
      expect(Validators.minLength('12345', 6, 'short'), 'short');
      expect(Validators.minLength(null, 6, 'short'), 'short');
    });

    test('passes at or above the minimum', () {
      expect(Validators.minLength('123456', 6, 'short'), isNull);
    });
  });

  group('Validators.matches', () {
    test('fails when values differ', () {
      expect(Validators.matches('a', 'b', 'no'), 'no');
    });

    test('passes when values are equal', () {
      expect(Validators.matches('a', 'a', 'no'), isNull);
    });
  });

  group('Validators.email', () {
    test('accepts normal addresses, even with spaces around', () {
      expect(Validators.email('kennedy@gmail.com', 'bad'), isNull);
      expect(Validators.email(' a.b@c.co.ug ', 'bad'), isNull);
    });

    test('rejects empty and malformed addresses', () {
      expect(Validators.email(null, 'bad'), 'bad');
      expect(Validators.email('', 'bad'), 'bad');
      expect(Validators.email('kennedy', 'bad'), 'bad');
      expect(Validators.email('kennedy@', 'bad'), 'bad');
      expect(Validators.email('kennedy@gmail', 'bad'), 'bad');
      expect(Validators.email('a b@c.com', 'bad'), 'bad');
    });
  });
}