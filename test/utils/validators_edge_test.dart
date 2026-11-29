import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/validators.dart';

void main() {
  group('Validators edge cases', () {
    final List<String> invalidPositive = <String>[
      '',
      ' ',
      '0',
      '0.0',
      '0.00',
      '-0.01',
      '-100',
      '10.999',
      'abc',
      '.',
    ];

    for (final String input in invalidPositive) {
      test('positiveAmount rejects "$input"', () {
        expect(Validators.positiveAmount(input), isNotNull);
      });
    }

    final List<String> validPositive = <String>[
      '0.01',
      '0.5',
      '.5',
      '1',
      '100.00',
      '1,500.75',
      '999999.99',
    ];

    for (final String input in validPositive) {
      test('positiveAmount accepts "$input"', () {
        expect(Validators.positiveAmount(input), isNull);
      });
    }

    test('categoryName trims whitespace and allows exact 32 char names', () {
      expect(Validators.categoryName('  Groceries  '), isNull);
      expect(Validators.categoryName('X' * 32), isNull);
      expect(Validators.categoryName('X' * 33), isNotNull);
      expect(
        Validators.categoryName(
          '  FOOD ',
          existingNames: <String>['Food', 'Health'],
        ),
        isNotNull,
      );
      expect(
        Validators.categoryName(
          '  FOOD ',
          existingNames: <String>['Food', 'Health'],
          currentName: 'Food',
        ),
        isNull,
      );
    });
  });
}
