import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/utils/budget_calculator.dart';

void main() {
  group('BudgetCalculator.paymentMethodTotals', () {
    test('returns empty map for empty list or entries without payment method', () {
      expect(BudgetCalculator.paymentMethodTotals(const <BudgetTransaction>[]), isEmpty);
      expect(
        BudgetCalculator.paymentMethodTotals(<BudgetTransaction>[
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1000,
            categoryId: 1,
            date: DateTime(2026, 11, 1),
            createdAtMs: 1,
          ),
        ]),
        isEmpty,
      );
    });

    test('aggregates expense amounts by payment method and ignores income', () {
      final Map<PaymentMethod, int> totals = BudgetCalculator.paymentMethodTotals(
        <BudgetTransaction>[
          BudgetTransaction(
            type: TransactionType.income,
            amountCents: 50000,
            date: DateTime(2026, 11, 1),
            paymentMethod: PaymentMethod.upi,
            createdAtMs: 1,
          ),
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1500,
            categoryId: 1,
            date: DateTime(2026, 11, 2),
            paymentMethod: PaymentMethod.upi,
            createdAtMs: 2,
          ),
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 2500,
            categoryId: 1,
            date: DateTime(2026, 11, 3),
            paymentMethod: PaymentMethod.upi,
            createdAtMs: 3,
          ),
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 9000,
            categoryId: 2,
            date: DateTime(2026, 11, 4),
            paymentMethod: PaymentMethod.card,
            createdAtMs: 4,
          ),
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 500,
            categoryId: 3,
            date: DateTime(2026, 11, 5),
            paymentMethod: PaymentMethod.cash,
            createdAtMs: 5,
          ),
        ],
      );

      expect(totals[PaymentMethod.upi], 4000);
      expect(totals[PaymentMethod.card], 9000);
      expect(totals[PaymentMethod.cash], 500);
      expect(totals.containsKey(PaymentMethod.other), isFalse);
    });
  });
}
