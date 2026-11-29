import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/payment_method.dart';

void main() {
  group('PaymentMethod', () {
    test('round-trips every value via dbValue', () {
      for (final PaymentMethod method in PaymentMethod.values) {
        expect(PaymentMethod.fromDb(method.dbValue), method);
        expect(method.label, isNotEmpty);
      }
    });

    test('returns null for null or unknown dbValue', () {
      expect(PaymentMethod.fromDb(null), isNull);
      expect(PaymentMethod.fromDb('crypto'), isNull);
      expect(PaymentMethod.fromDb(''), isNull);
    });
  });
}
