import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/utils/date_utils.dart';

void main() {
  String at(int hour, [int minute = 0]) =>
      AppDates.greeting(DateTime(2026, 11, 13, hour, minute));

  test('morning until 11:59', () {
    expect(at(0), 'Good Morning');
    expect(at(5), 'Good Morning');
    expect(at(11, 59), 'Good Morning');
  });

  test('afternoon from 12:00 until 16:59', () {
    expect(at(12), 'Good Afternoon');
    expect(at(16, 59), 'Good Afternoon');
  });

  test('evening from 17:00', () {
    expect(at(17), 'Good Evening');
    expect(at(23, 59), 'Good Evening');
  });
}