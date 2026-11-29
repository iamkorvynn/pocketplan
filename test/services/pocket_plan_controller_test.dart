import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('PocketPlanController initialization', () {
    test('starts empty with 9 default categories and zero financial data', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      expect(c.isInitialized, isTrue);
      expect(c.isLoading, isFalse);
      expect(c.selectedMonthKey, '2026-11');
      expect(c.categories.length, 9);
      expect(c.monthTransactions, isEmpty);
      expect(c.monthBudgets, isEmpty);
      expect(c.monthIncome, isNull);
      expect(c.monthSummary.totalIncomeCents, 0);
      expect(c.monthSummary.totalSpentCents, 0);
      expect(c.monthSummary.moneyLeftCents, 0);
      expect(c.monthSummary.alerts, isEmpty);
      expect(c.settings, const AppSettings());
      expect(env.scheduler.initialized, isTrue);
    });
  });

  group('PocketPlanController transactions and categories', () {
    test('adds, updates, and deletes transactions while updating monthSummary', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere(
        (BudgetCategory cat) => cat.name == 'Food',
      );

      final BudgetTransaction income = await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.income,
          amountCents: 200000,
          date: DateTime(2026, 11, 1),
          note: 'Salary',
          paymentMethod: PaymentMethod.other,
          createdAtMs: 1,
        ),
      );
      final BudgetTransaction expense = await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 4500,
          categoryId: food.id,
          date: DateTime(2026, 11, 10),
          note: 'Groceries',
          paymentMethod: PaymentMethod.upi,
          createdAtMs: 2,
        ),
      );

      expect(c.monthSummary.totalIncomeCents, 200000);
      expect(c.monthSummary.totalSpentCents, 4500);
      expect(c.monthSummary.moneyLeftCents, 195500);
      expect(c.transactionsForCategoryInSelectedMonth(food.id!).length, 1);

      await c.updateTransaction(expense.copyWith(amountCents: 6000));
      expect(c.monthSummary.totalSpentCents, 6000);

      await c.deleteTransaction(income.id!);
      expect(c.monthSummary.totalIncomeCents, 0);
      expect(c.monthSummary.moneyLeftCents, -6000);
    });

    test('creates, renames, and deletes custom category moving transactions to Other', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      final BudgetCategory pets = await c.createCategory(
        name: 'Pets',
        colorValue: 0xFFEA580C,
        iconCodePoint: Icons.pets_outlined.codePoint,
      );
      await c.updateCategory(pets.copyWith(name: 'Pet Care'));
      expect(c.categoryById(pets.id)?.name, 'Pet Care');

      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 3200,
          categoryId: pets.id,
          date: DateTime(2026, 11, 12),
          createdAtMs: 10,
        ),
      );

      final int moved = await c.deleteCategory(pets.id!);
      expect(moved, 1);
      expect(c.categoryById(pets.id), isNull);

      final BudgetCategory other = c.fallbackCategory!;
      final List<BudgetTransaction> otherTxs =
          c.transactionsForCategoryInSelectedMonth(other.id!);
      expect(otherTxs.length, 1);
      expect(otherTxs.first.amountCents, 3200);
    });
  });

  group('PocketPlanController months, budgets, and alerts', () {
    test('isolates income, limits, and alerts per month across navigation', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;
      final int transportId =
          c.categories.firstWhere((e) => e.name == 'Transport').id!;

      await c.saveMonthSetup(
        baseIncomeCents: 300000,
        categoryLimits: <int, int?>{
          foodId: 10000,
          transportId: 10000,
        },
      );
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 8500,
          categoryId: foodId,
          date: DateTime(2026, 11, 15),
          createdAtMs: 1,
        ),
      );
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 11000,
          categoryId: transportId,
          date: DateTime(2026, 11, 16),
          createdAtMs: 2,
        ),
      );

      expect(c.monthSummary.warningAlerts.length, 1);
      expect(c.monthSummary.criticalAlerts.length, 1);

      await c.goToNextMonth();
      expect(c.selectedMonthKey, '2026-12');
      expect(c.monthSummary.totalIncomeCents, 0);
      expect(c.monthSummary.totalSpentCents, 0);
      expect(c.monthSummary.alerts, isEmpty);

      final bool copied = await c.copyBudgetsFromPreviousMonth();
      expect(copied, isTrue);
      expect(c.monthSummary.baseIncomeCents, 300000);
      expect(c.monthSummary.totalBudgetLimitCents, 20000);

      await c.goToPreviousMonth();
      expect(c.selectedMonthKey, '2026-11');
      expect(c.monthSummary.totalSpentCents, 19500);
    });
  });

  group('PocketPlanController settings, stats, and clearAllData', () {
    test('updates currency, theme, monthStartDay, and daily reminder scheduling', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await c.updateCurrencySymbol(r'$');
      await c.updateThemeMode(ThemeMode.dark);
      expect(c.settings.currencySymbol, r'$');
      expect(c.settings.themeMode, ThemeMode.dark);

      final bool enabled = await c.setReminder(
        enabled: true,
        hour: 21,
        minute: 15,
      );
      expect(enabled, isTrue);
      expect(c.settings.reminderEnabled, isTrue);
      expect(env.scheduler.scheduleCallCount, 1);
      expect(env.scheduler.lastHour, 21);
      expect(env.scheduler.lastMinute, 15);

      await c.setReminder(enabled: false);
      expect(c.settings.reminderEnabled, isFalse);
      expect(env.scheduler.cancelCallCount, 1);

      // Permission denied keeps reminder disabled
      env.scheduler.permissionGranted = false;
      final bool denied = await c.setReminder(enabled: true);
      expect(denied, isFalse);
      expect(c.settings.reminderEnabled, isFalse);

      // Custom monthStartDay re-buckets transactions cleanly
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 2500,
          categoryId: foodId,
          date: DateTime(2026, 12, 3),
          createdAtMs: 1,
        ),
      );
      expect(c.monthSummary.totalSpentCents, 0);
      await c.updateMonthStartDay(5);
      expect(c.monthSummary.totalSpentCents, 2500);
      expect(c.statsOverview.biggestExpense?.amountCents, 2500);
    });

    test('clearAllData cancels reminders and resets everything to empty defaults', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await c.updateCurrencySymbol('€');
      await c.setReminder(enabled: true);
      await c.saveMonthSetup(
        baseIncomeCents: 100000,
        categoryLimits: <int, int?>{foodId: 20000},
      );
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 5000,
          categoryId: foodId,
          date: DateTime(2026, 11, 20),
          createdAtMs: 1,
        ),
      );

      await c.clearAllData();

      expect(c.settings, const AppSettings());
      expect(c.categories.length, 9);
      expect(c.monthTransactions, isEmpty);
      expect(c.monthBudgets, isEmpty);
      expect(c.monthSummary.totalIncomeCents, 0);
      expect(c.monthSummary.totalSpentCents, 0);
      expect(c.statsOverview.monthlyHistory, isEmpty);
      expect(env.scheduler.cancelCallCount, greaterThanOrEqualTo(1));
    });
  });
}
