import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/validators.dart';

void main() {
  group('Validators.positiveAmount', () {
    test('rejects empty, zero, negative, and malformed amounts', () {
      expect(Validators.positiveAmount(null), isNotNull);
      expect(Validators.positiveAmount(''), isNotNull);
      expect(Validators.positiveAmount('0'), isNotNull);
      expect(Validators.positiveAmount('0.00'), isNotNull);
      expect(Validators.positiveAmount('-10'), isNotNull);
      expect(Validators.positiveAmount('12.345'), isNotNull);
      expect(Validators.positiveAmount('abc'), isNotNull);
    });

    test('accepts positive valid amounts', () {
      expect(Validators.positiveAmount('1'), isNull);
      expect(Validators.positiveAmount('0.01'), isNull);
      expect(Validators.positiveAmount('1,250.50'), isNull);
    });
  });

  group('Validators.nonNegativeOptionalAmount', () {
    test('allows blank and zero while rejecting invalid text', () {
      expect(Validators.nonNegativeOptionalAmount(null), isNull);
      expect(Validators.nonNegativeOptionalAmount('  '), isNull);
      expect(Validators.nonNegativeOptionalAmount('0'), isNull);
      expect(Validators.nonNegativeOptionalAmount('500.25'), isNull);
      expect(Validators.nonNegativeOptionalAmount('-1'), isNotNull);
      expect(Validators.nonNegativeOptionalAmount('1.234'), isNotNull);
    });
  });

  group('Validators.categoryName', () {
    test('validates empty, length, and case-insensitive uniqueness', () {
      expect(Validators.categoryName(''), isNotNull);
      expect(Validators.categoryName('   '), isNotNull);
      expect(Validators.categoryName('A' * 33), isNotNull);

      final List<String> existing = <String>['Food', 'Transport', 'Other'];
      expect(
        Validators.categoryName('food', existingNames: existing),
        isNotNull,
      );
      expect(
        Validators.categoryName(
          'Food',
          existingNames: existing,
          currentName: 'food',
        ),
        isNull,
      );
      expect(
        Validators.categoryName('Subscriptions', existingNames: existing),
        isNull,
      );
    });
  });
}
