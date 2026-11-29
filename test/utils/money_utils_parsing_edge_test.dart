import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/money_utils.dart';

void main() {
  group('MoneyUtils.tryParseCents edge cases', () {
    final Map<String, int> validCases = <String, int>{
      '0': 0,
      '0.0': 0,
      '0.00': 0,
      '0007': 700,
      '0.01': 1,
      '0.10': 10,
      '.01': 1,
      '.1': 10,
      '.99': 99,
      '1.': 100,
      '12.3': 1230,
      '19.99': 1999,
      '100,000.00': 10000000,
      '1,23,456.78': 12345678,
      '  42.05  ': 4205,
      '9999999999.99': 999999999999,
    };

    for (final MapEntry<String, int> entry in validCases.entries) {
      test('parses "${entry.key}" as ${entry.value} cents', () {
        expect(MoneyUtils.tryParseCents(entry.key), entry.value);
      });
    }

    final List<String> invalidCases = <String>[
      '',
      ' ',
      '.',
      '..',
      '-.50',
      '-0.01',
      '+10',
      '1.234',
      '1.2.3',
      '12e3',
      'NaN',
      'Infinity',
      r'$10.00',
      '10_00',
    ];

    for (final String bad in invalidCases) {
      test('rejects invalid input "$bad"', () {
        expect(MoneyUtils.tryParseCents(bad), isNull);
      });
    }

    test('parseOrZero falls back to 0 for invalid inputs', () {
      expect(MoneyUtils.parseOrZero(''), 0);
      expect(MoneyUtils.parseOrZero('abc'), 0);
      expect(MoneyUtils.parseOrZero('25.5'), 2550);
    });
  });
}
