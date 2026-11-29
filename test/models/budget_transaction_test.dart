import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';

void main() {
  group('BudgetTransaction', () {
    test('serializes expense transaction to and from SQLite map', () {
      final BudgetTransaction tx = BudgetTransaction(
        id: 7,
        type: TransactionType.expense,
        amountCents: 4599,
        categoryId: 2,
        date: DateTime(2026, 11, 29),
        note: '  Lunch bowl  ',
        paymentMethod: PaymentMethod.upi,
        createdAtMs: 1795953600000,
      );

      final Map<String, Object?> map = tx.toMap();
      expect(map['note'], 'Lunch bowl');
      expect(map['month_key'], '2026-11');
      expect(map['date_iso'], '2026-11-29');

      final BudgetTransaction restored = BudgetTransaction.fromMap(map);
      expect(restored.amountCents, 4599);
      expect(restored.categoryId, 2);
      expect(restored.note, 'Lunch bowl');
      expect(restored.paymentMethod, PaymentMethod.upi);
      expect(restored.isExpense, isTrue);
      expect(restored.isIncome, isFalse);
    });

    test('strips categoryId for income entries and handles blank notes', () {
      final BudgetTransaction income = BudgetTransaction(
        type: TransactionType.income,
        amountCents: 300000,
        categoryId: 99,
        date: DateTime(2026, 11, 1),
        note: '   ',
        createdAtMs: 1793500000000,
      );

      final Map<String, Object?> map = income.toMap();
      expect(map['category_id'], isNull);
      expect(map['note'], isNull);
      expect(map['payment_method'], isNull);

      final BudgetTransaction restored = BudgetTransaction.fromMap(map);
      expect(restored.categoryId, isNull);
      expect(restored.isIncome, isTrue);
    });

    test('copyWith clears optional fields and resets category when switching to income', () {
      final BudgetTransaction original = BudgetTransaction(
        id: 1,
        type: TransactionType.expense,
        amountCents: 1500,
        categoryId: 4,
        date: DateTime(2026, 11, 15),
        note: 'Coffee',
        paymentMethod: PaymentMethod.card,
        createdAtMs: 1000,
      );

      final BudgetTransaction cleared = original.copyWith(
        clearNote: true,
        clearPaymentMethod: true,
      );
      expect(cleared.note, isNull);
      expect(cleared.paymentMethod, isNull);
      expect(cleared.categoryId, 4);

      final BudgetTransaction switched = original.copyWith(
        type: TransactionType.income,
      );
      expect(switched.categoryId, isNull);
    });
  });
}
