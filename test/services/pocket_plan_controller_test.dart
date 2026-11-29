import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';
import 'package:pocketplan/models/budget_summary.dart';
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
}
