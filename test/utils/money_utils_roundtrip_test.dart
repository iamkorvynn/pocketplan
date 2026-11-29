import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/money_utils.dart';

void main() {
  group('MoneyUtils integer-cents round-trip precision', () {
    final List<int> sampleCents = <int>[
      0,
      1,
      5,
      9,
      10,
      49,
      99,
      100,
      105,
      999,
      1000,
      1999,
      10000,
      12345,
      99999,
      100000,
      250050,
      1234567,
      99999999,
      999999999,
    ];

    for (final int cents in sampleCents) {
      test('round-trips $cents cents through editable string and back', () {
        final String editable = MoneyUtils.centsToEditableString(cents);
        expect(MoneyUtils.tryParseCents(editable), cents);
        expect(MoneyUtils.formatCents(cents, symbol: r'$'), startsWith(r'$'));
      });
    }
  });
}
