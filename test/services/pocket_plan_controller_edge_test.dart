import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('PocketPlanController edge cases', () {
    test('jumpToCurrentMonth returns cleanly from past or future months', () async {
      final env = await createTestController(now: DateTime(2026, 11, 29));
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      expect(c.isSelectedMonthCurrent, isTrue);
      await c.goToPreviousMonth();
      await c.goToPreviousMonth();
      expect(c.selectedMonthKey, '2026-09');
      expect(c.isSelectedMonthCurrent, isFalse);

      await c.jumpToCurrentMonth();
      expect(c.selectedMonthKey, '2026-11');
      expect(c.isSelectedMonthCurrent, isTrue);
    });

    test('selectMonth is a no-op when selecting the already active month', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      int notifyCount = 0;
      c.addListener(() => notifyCount++);
      await c.selectMonth('2026-11');
      expect(notifyCount, 0);
    });

    test('ignores blank currency symbol updates', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      await c.updateCurrencySymbol('   ');
      expect(c.settings.currencySymbol, '₹');
    });

    test('changing reminder time while disabled does not schedule notification', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      await c.setReminder(enabled: false, hour: 19, minute: 45);
      expect(c.settings.reminderEnabled, isFalse);
      expect(c.settings.reminderHour, 19);
      expect(c.settings.reminderMinute, 45);
      expect(env.scheduler.scheduleCallCount, 0);
      expect(env.scheduler.cancelCallCount, 1);
    });

    test('transactionsForCategoryInSelectedMonth resolves fallback Other and excludes income', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;
      final BudgetCategory other = c.fallbackCategory!;

      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.income,
          amountCents: 10000,
          date: DateTime(2026, 11, 1),
          createdAtMs: 1,
        ),
      );
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 2500,
          categoryId: other.id,
          date: DateTime(2026, 11, 2),
          createdAtMs: 2,
        ),
      );

      final List<BudgetTransaction> otherTxs =
          c.transactionsForCategoryInSelectedMonth(other.id!);
      expect(otherTxs.length, 1);
      expect(otherTxs.first.amountCents, 2500);
    });

    test('reload refreshes state cleanly after external database write', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      final db = await env.dbHelper.database;
      await db.insert('month_incomes', <String, Object?>{
        'month_key': '2026-11',
        'base_income_cents': 123400,
      });
      await c.reload();
      expect(c.monthSummary.baseIncomeCents, 123400);
    });
  });
}
