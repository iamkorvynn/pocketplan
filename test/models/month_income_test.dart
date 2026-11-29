import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/month_income.dart';

void main() {
  group('MonthIncome', () {
    test('round-trips through SQLite map', () {
      const MonthIncome income = MonthIncome(
        monthKey: '2026-11',
        baseIncomeCents: 450000,
      );
      expect(MonthIncome.fromMap(income.toMap()), income);
    });

    test('copyWith updates baseIncomeCents cleanly', () {
      const MonthIncome income = MonthIncome(
        monthKey: '2026-11',
        baseIncomeCents: 100000,
      );
      final MonthIncome updated = income.copyWith(baseIncomeCents: 200000);
      expect(updated.monthKey, '2026-11');
      expect(updated.baseIncomeCents, 200000);
    });
  });
}
