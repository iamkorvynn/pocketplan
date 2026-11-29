import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/widgets/transaction_tile.dart';

import '../helpers/test_app_harness.dart';

void main() {
  const BudgetCategory food = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );

  group('TransactionTile', () {
    testWidgets('renders expense with note, category, date, payment method, and callbacks', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      bool deleted = false;
      final BudgetTransaction tx = BudgetTransaction(
        id: 1,
        type: TransactionType.expense,
        amountCents: 1850,
        categoryId: 1,
        date: DateTime(2026, 11, 29),
        note: 'Lunch',
        paymentMethod: PaymentMethod.upi,
        createdAtMs: 100,
      );

      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: TransactionTile(
              transaction: tx,
              category: food,
              currencySymbol: '₹',
              onTap: () => tapped = true,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Food • 29 Nov 2026 • UPI'), findsOneWidget);
      expect(find.text('-₹18.50'), findsOneWidget);

      await tester.tap(find.text('Lunch'));
      await tester.pump();
      await tester.tap(find.byTooltip('Delete transaction'));
      await tester.pump();

      expect(tapped, isTrue);
      expect(deleted, isTrue);
    });

    testWidgets('renders income entry without note using Income title', (
      WidgetTester tester,
    ) async {
      final BudgetTransaction tx = BudgetTransaction(
        id: 2,
        type: TransactionType.income,
        amountCents: 250000,
        date: DateTime(2026, 11, 1),
        createdAtMs: 200,
      );

      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: TransactionTile(
              transaction: tx,
              currencySymbol: r'$',
            ),
          ),
        ),
      );

      expect(find.text('Income'), findsOneWidget);
      expect(find.text('1 Nov 2026'), findsOneWidget);
      expect(find.text(r'+$2,500.00'), findsOneWidget);
    });
  });
}
