import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/theme/app_colors.dart';
import 'package:pocketplan/widgets/transaction_tile.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('TransactionTile edge cases', () {
    for (final PaymentMethod method in PaymentMethod.values) {
      testWidgets('renders ${method.label} payment method in metadata line', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          wrapWithTestApp(
            Scaffold(
              body: TransactionTile(
                currencySymbol: r'$',
                transaction: BudgetTransaction(
                  id: 1,
                  type: TransactionType.expense,
                  amountCents: 1200,
                  categoryId: null,
                  date: DateTime(2026, 11, 29),
                  note: 'Item',
                  paymentMethod: method,
                  createdAtMs: 1,
                ),
              ),
            ),
          ),
        );

        expect(
          find.text('Other • 29 Nov 2026 • ${method.label}'),
          findsOneWidget,
        );
      });
    }

    testWidgets('uses category name as primary title when note is whitespace only', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: TransactionTile(
              currencySymbol: '₹',
              transaction: BudgetTransaction(
                id: 2,
                type: TransactionType.expense,
                amountCents: 9900,
                categoryId: null,
                date: DateTime(2026, 11, 29),
                note: '   ',
                createdAtMs: 2,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Other'), findsOneWidget);
      expect(find.text('29 Nov 2026'), findsOneWidget);
      final Text expenseAmount = tester.widget<Text>(find.text('-₹99.00'));
      expect(expenseAmount.style?.color, AppColors.expenseColor(Brightness.light));
    });
  });
}
