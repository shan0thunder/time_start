import 'package:flutter_test/flutter_test.dart';
import 'package:time_start/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email should validate correctly', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
    });

    test('password should validate correctly', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });

    test('phone should validate correctly', () {
      expect(Validators.phone('13800138000'), isNull);
      expect(Validators.phone('12345678901'), isNotNull);
      expect(Validators.phone(''), isNotNull);
    });
  });
}
