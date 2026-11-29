import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/money_utils.dart';

void main() {
  group('MoneyUtils formatting edge cases', () {
    final List<({int cents, String symbol, String expected})> cases =
        <({int cents, String symbol, String expected})>[
      (cents: 0, symbol: '₹', expected: '₹0.00'),
      (cents: 1, symbol: '₹', expected: '₹0.01'),
      (cents: 10, symbol: '₹', expected: '₹0.10'),
      (cents: 100, symbol: '₹', expected: '₹1.00'),
      (cents: 99999, symbol: r'$', expected: r'$999.99'),
      (cents: 100000, symbol: r'$', expected: r'$1,000.00'),
      (cents: 100000000, symbol: '€', expected: '€1,000,000.00'),
      (cents: -1, symbol: r'$', expected: r'-$0.01'),
      (cents: -100000, symbol: '£', expected: '-£1,000.00'),
      (cents: 50000, symbol: 'AED ', expected: 'AED 500.00'),
    ];

    for (final ({int cents, String symbol, String expected}) c in cases) {
      test('formats ${c.cents} with "${c.symbol}" as ${c.expected}', () {
        expect(MoneyUtils.formatCents(c.cents, symbol: c.symbol), c.expected);
      });
    }

    test('formatSignedDelta prefixes + for positive and - for negative', () {
      expect(MoneyUtils.formatSignedDelta(0, symbol: r'$'), r'$0.00');
      expect(MoneyUtils.formatSignedDelta(125, symbol: r'$'), r'+$1.25');
      expect(MoneyUtils.formatSignedDelta(-125, symbol: r'$'), r'-$1.25');
    });

    test('formatCompactCents switches cleanly at 1K and 1M thresholds', () {
      expect(MoneyUtils.formatCompactCents(99900, symbol: r'$'), r'$999');
      expect(MoneyUtils.formatCompactCents(100000, symbol: r'$'), r'$1K');
      expect(MoneyUtils.formatCompactCents(99990000, symbol: r'$'), r'$999.9K');
      expect(MoneyUtils.formatCompactCents(100000000, symbol: r'$'), r'$1M');
      expect(MoneyUtils.formatCompactCents(125000000, symbol: '₹'), '₹1.3M');
    });

    test('centsToEditableString handles zero, single-digit cents, and large values', () {
      expect(MoneyUtils.centsToEditableString(1), '0.01');
      expect(MoneyUtils.centsToEditableString(10), '0.10');
      expect(MoneyUtils.centsToEditableString(100000), '1000');
      expect(MoneyUtils.centsToEditableString(123456), '1234.56');
    });

    test('formatPercentage supports 0, 1, and 2 decimals', () {
      expect(MoneyUtils.formatPercentage(0.1234, decimals: 0), '12%');
      expect(MoneyUtils.formatPercentage(0.1234, decimals: 1), '12.3%');
      expect(MoneyUtils.formatPercentage(0.1234, decimals: 2), '12.34%');
    });
  });
}
