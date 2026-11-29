import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/stats_history_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('StatsHistoryScreen month navigation', () {
    testWidgets('updates 6-month window and KPIs when navigating months', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(
        tester,
        now: DateTime(2026, 11, 20),
      );
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 31000,
            categoryId: foodId,
            date: DateTime(2026, 10, 15),
            note: 'October feast',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(StatsHistoryScreen(controller: c)),
      );
      await tester.pump();
      expect(find.text('None yet'), findsOneWidget);

      await tester.tap(find.byKey(const Key('month_prev_button')));
      await pumpRealAsync(
        tester,
        until: () => c.selectedMonthKey == '2026-10',
      );

      expect(find.text('October 2026'), findsWidgets);
      expect(find.text('₹310.00'), findsOneWidget);
      // 31000 / 31 days in October = 1000 (₹10.00/day)
      expect(find.text('₹10.00'), findsOneWidget);
    });
  });
}
