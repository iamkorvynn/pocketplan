import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/category_transactions_screen.dart';
import 'package:pocketplan/screens/dashboard_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('DashboardScreen category drill-down', () {
    testWidgets('tapping category progress tile opens CategoryTransactionsScreen', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 100000,
          categoryLimits: <int, int?>{foodId: 50000},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 12000,
            categoryId: foodId,
            date: DateTime(2026, 11, 12),
            note: 'Bistro',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(wrapWithTestApp(DashboardScreen(controller: c)));
      await tester.pump();

      await tester.tap(find.text('Food').first);
      await tester.pump();
      await tester.pump();

      expect(find.byType(CategoryTransactionsScreen), findsOneWidget);
      expect(find.text('1 transaction • ₹120.00'), findsOneWidget);
      expect(find.text('Bistro'), findsOneWidget);
    });
  });
}
