import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/money_utils.dart';

void main() {
  group('MoneyUtils.tryParseCents', () {
    test('parses whole numbers and decimals cleanly', () {
      expect(MoneyUtils.tryParseCents('0'), 0);
      expect(MoneyUtils.tryParseCents('10'), 1000);
      expect(MoneyUtils.tryParseCents('19.99'), 1999);
      expect(MoneyUtils.tryParseCents('19.9'), 1990);
      expect(MoneyUtils.tryParseCents('19.05'), 1905);
      expect(MoneyUtils.tryParseCents('19.'), 1900);
      expect(MoneyUtils.tryParseCents('.5'), 50);
      expect(MoneyUtils.tryParseCents('.09'), 9);
    });

    test('strips whitespace and thousands commas', () {
      expect(MoneyUtils.tryParseCents('  1,250.75  '), 125075);
      expect(MoneyUtils.tryParseCents('1,000,000'), 100000000);
    });

    test('rejects invalid, negative, or >2 decimal inputs', () {
      expect(MoneyUtils.tryParseCents(''), isNull);
      expect(MoneyUtils.tryParseCents('   '), isNull);
      expect(MoneyUtils.tryParseCents('-50'), isNull);
      expect(MoneyUtils.tryParseCents('12.345'), isNull);
      expect(MoneyUtils.tryParseCents('12.3.4'), isNull);
      expect(MoneyUtils.tryParseCents('abc'), isNull);
      expect(MoneyUtils.tryParseCents('₹100'), isNull);
    });

    test('handles large values without floating-point rounding drift', () {
      expect(MoneyUtils.tryParseCents('999999999.99'), 99999999999);
      expect(MoneyUtils.tryParseCents('10000000.01'), 1000000001);
    });
  });

  group('MoneyUtils.formatCents', () {
    test('formats positive, zero, and negative amounts', () {
      expect(MoneyUtils.formatCents(0, symbol: r'$'), r'$0.00');
      expect(MoneyUtils.formatCents(1999, symbol: r'$'), r'$19.99');
      expect(MoneyUtils.formatCents(125005, symbol: '₹'), '₹1,250.05');
      expect(MoneyUtils.formatCents(-4500, symbol: r'$'), r'-$45.00');
      expect(MoneyUtils.formatCents(-5, symbol: '€'), '-€0.05');
    });

    test('formats explicit plus sign when showSign is true', () {
      expect(
        MoneyUtils.formatCents(25000, symbol: '₹', showSign: true),
        '+₹250.00',
      );
      expect(
        MoneyUtils.formatCents(0, symbol: '₹', showSign: true),
        '₹0.00',
      );
      expect(
        MoneyUtils.formatCents(-25000, symbol: '₹', showSign: true),
        '-₹250.00',
      );
    });
  });

  group('MoneyUtils.centsToEditableString', () {
    test('omits .00 for whole numbers and pads decimals', () {
      expect(MoneyUtils.centsToEditableString(0), '0');
      expect(MoneyUtils.centsToEditableString(5000), '50');
      expect(MoneyUtils.centsToEditableString(5050), '50.50');
      expect(MoneyUtils.centsToEditableString(5005), '50.05');
    });
  });

  group('MoneyUtils.formatCompactCents and formatPercentage', () {
    test('formats compact amounts across ranges', () {
      expect(MoneyUtils.formatCompactCents(0, symbol: r'$'), r'$0');
      expect(MoneyUtils.formatCompactCents(50000, symbol: r'$'), r'$500');
      expect(MoneyUtils.formatCompactCents(50025, symbol: r'$'), r'$500.25');
      expect(MoneyUtils.formatCompactCents(150000, symbol: r'$'), r'$1.5K');
      expect(MoneyUtils.formatCompactCents(200000, symbol: '₹'), '₹2K');
      expect(MoneyUtils.formatCompactCents(250000000, symbol: r'$'), r'$2.5M');
      expect(MoneyUtils.formatCompactCents(-150000, symbol: r'$'), r'-$1.5K');
    });

    test('formats ratios as percentages', () {
      expect(MoneyUtils.formatPercentage(0), '0%');
      expect(MoneyUtils.formatPercentage(0.8), '80%');
      expect(MoneyUtils.formatPercentage(0.854, decimals: 1), '85.4%');
      expect(MoneyUtils.formatPercentage(1.25), '125%');
    });
  });
}
