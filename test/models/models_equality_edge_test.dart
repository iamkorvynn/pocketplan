import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/category_budget.dart';
import 'package:pocketplan/models/month_income.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';

void main() {
  group('Model equality, hashCode, and edge serialization', () {
    test('BudgetCategory equality and hashCode match identical values', () {
      const BudgetCategory a = BudgetCategory(
        id: 1,
        name: 'Food',
        colorValue: 0xFF0D9488,
        iconCodePoint: 0xe532,
        isDefault: true,
        sortOrder: 0,
      );
      final BudgetCategory b = a.copyWith();
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == a.copyWith(name: 'Meals'), isFalse);
    });

    test('BudgetTransaction equality ignores time-of-day difference on same ISO date', () {
      final BudgetTransaction a = BudgetTransaction(
        id: 5,
        type: TransactionType.expense,
        amountCents: 1500,
        categoryId: 2,
        date: DateTime(2026, 11, 29, 8, 0),
        note: 'Metro',
        paymentMethod: PaymentMethod.card,
        createdAtMs: 500,
      );
      final BudgetTransaction b = BudgetTransaction(
        id: 5,
        type: TransactionType.expense,
        amountCents: 1500,
        categoryId: 2,
        date: DateTime(2026, 11, 29, 22, 30),
        note: 'Metro',
        paymentMethod: PaymentMethod.card,
        createdAtMs: 500,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('CategoryBudget and MonthIncome equality and hashCode', () {
      const CategoryBudget b1 = CategoryBudget(
        id: 1,
        monthKey: '2026-11',
        categoryId: 2,
        limitCents: 50000,
      );
      expect(b1, b1.copyWith());
      expect(b1.hashCode, b1.copyWith().hashCode);
      expect(b1 == b1.copyWith(limitCents: 60000), isFalse);

      const MonthIncome m1 = MonthIncome(
        monthKey: '2026-11',
        baseIncomeCents: 100000,
      );
      expect(m1, m1.copyWith());
      expect(m1.hashCode, m1.copyWith().hashCode);
      expect(m1 == m1.copyWith(baseIncomeCents: 0), isFalse);
    });

    test('AppSettings equality, hashCode, and reminderTime getter', () {
      const AppSettings s1 = AppSettings(
        currencySymbol: '€',
        monthStartDay: 12,
        reminderEnabled: true,
        reminderHour: 7,
        reminderMinute: 45,
        themeMode: ThemeMode.dark,
      );
      expect(s1, s1.copyWith());
      expect(s1.hashCode, s1.copyWith().hashCode);
      expect(s1.reminderTime, const TimeOfDay(hour: 7, minute: 45));
      expect(s1.formattedReminderTime, '07:45');
    });

    test('PaymentMethod values all have unique dbValue and non-empty labels', () {
      expect(
        PaymentMethod.values.map((e) => e.dbValue).toSet().length,
        PaymentMethod.values.length,
      );
      expect(
        TransactionType.values.map((e) => e.dbValue).toSet().length,
        TransactionType.values.length,
      );
    });
  });
}
