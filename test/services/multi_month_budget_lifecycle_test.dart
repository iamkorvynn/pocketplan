import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('Multi-month budget lifecycle', () {
    test('tracks 6 consecutive months independently and computes accurate trend & history', () async {
      final env = await createTestController(now: DateTime(2026, 11, 29));
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      for (int m = 6; m <= 11; m++) {
        final String key = '2026-${m.toString().padLeft(2, '0')}';
        await c.selectMonth(key);
        await c.saveMonthSetup(
          baseIncomeCents: m * 10000,
          categoryLimits: <int, int?>{foodId: m * 2000},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: m * 1000,
            categoryId: foodId,
            date: DateTime(2026, m, 15),
            createdAtMs: m,
          ),
        );
      }

      expect(c.selectedMonthKey, '2026-11');
      expect(c.statsOverview.sixMonthTrend.length, 6);
      expect(c.statsOverview.monthlyHistory.length, 6);
      expect(c.statsOverview.monthlyHistory.first.incomeCents, 110000);
      expect(c.statsOverview.monthlyHistory.first.spentCents, 11000);
      expect(c.statsOverview.monthlyHistory.first.savedCents, 99000);
      expect(c.statsOverview.monthlyHistory.last.monthKey, '2026-06');
      expect(c.statsOverview.monthlyHistory.last.savedCents, 54000);
    });
  });
}
