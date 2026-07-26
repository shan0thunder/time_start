import 'package:flutter_test/flutter_test.dart';
import 'package:time_start/core/utils/extensions.dart';

void main() {
  group('StringExtensions', () {
    test('capitalize should capitalize first letter', () {
      expect('hello'.capitalize, 'Hello');
      expect(''.capitalize, '');
      expect('Hello'.capitalize, 'Hello');
    });

    test('truncate should truncate long strings', () {
      expect('Hello World'.truncate(5), 'Hello...');
      expect('Hi'.truncate(5), 'Hi');
    });
  });

  group('DateTimeExtensions', () {
    test('yyyyMmDd should format correctly', () {
      final date = DateTime(2024, 1, 5);
      expect(date.yyyyMmDd, '2024-01-05');
    });

    test('isToday should work correctly', () {
      final today = DateTime.now();
      expect(today.isToday, true);

      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(yesterday.isToday, false);
    });
  });
}
