import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/dashboard_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('DashboardScreen edge cases', () {
    testWidgets('caps recent transactions at 5 and fires View all callback', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        for (int i = 1; i <= 7; i++) {
          await c.addTransaction(
            BudgetTransaction(
              type: TransactionType.expense,
              amountCents: 1000 * i,
              categoryId: foodId,
              date: DateTime(2026, 11, i),
              note: 'Entry $i',
              createdAtMs: i,
            ),
          );
        }
      });

      bool viewedAll = false;
      await tester.pumpWidget(
        wrapWithTestApp(
          DashboardScreen(
            controller: c,
            onViewAllTransactions: () => viewedAll = true,
          ),
        ),
      );
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();

      expect(find.text('Entry 7'), findsOneWidget);
      expect(find.text('Entry 3'), findsOneWidget);
      expect(find.text('Entry 2'), findsNothing);
      expect(find.text('Entry 1'), findsNothing);

      await tester.tap(find.text('View all'));
      await tester.pump();
      expect(viewedAll, isTrue);
    });

    testWidgets('Today button appears when off current month and jumps back', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(DashboardScreen(controller: c)),
      );
      await tester.pump();
      expect(find.byKey(const Key('month_today_button')), findsNothing);

      await tester.tap(find.byKey(const Key('month_prev_button')));
      await pumpRealAsync(
        tester,
        until: () => find
            .byKey(const Key('month_today_button'))
            .evaluate()
            .isNotEmpty,
      );
      expect(find.text('October 2026'), findsOneWidget);

      await tester.tap(find.byKey(const Key('month_today_button')));
      await pumpRealAsync(
        tester,
        until: () => c.selectedMonthKey == '2026-11',
      );
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.byKey(const Key('month_today_button')), findsNothing);
    });
  });
}
