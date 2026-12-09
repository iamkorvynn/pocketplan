import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/stats_history_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('StatsHistoryScreen edge cases', () {
    testWidgets('shows negative savings rate when spending exceeds income', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(
        tester,
        now: DateTime(2026, 11, 10),
      );
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 10000,
          categoryLimits: <int, int?>{},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 15000,
            categoryId: foodId,
            date: DateTime(2026, 11, 5),
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(StatsHistoryScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('-50%'), findsOneWidget);
      expect(find.text('₹15.00'), findsOneWidget);
    });

    testWidgets('caps Top Categories Overall display to 5 entries', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.runAsync(() async {
        for (int i = 0; i < 7; i++) {
          await c.addTransaction(
            BudgetTransaction(
              type: TransactionType.expense,
              amountCents: 1000 * (i + 1),
              categoryId: c.categories[i].id,
              date: DateTime(2026, 11, 10),
              createdAtMs: i + 1,
            ),
          );
        }
      });

      await tester.pumpWidget(
        wrapWithTestApp(StatsHistoryScreen(controller: c)),
      );
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pump();

      // Top 5 of indices 0..6 are indices 6,5,4,3,2 -> Health, Shopping, Entertainment, Bills & Utilities, Rent & Housing.
      // Index 0 (Food) and Index 1 (Transport) are excluded from Top 5.
      expect(find.text('Health'), findsOneWidget);
      expect(find.text('Food'), findsNothing);
    });

    testWidgets('shows BEST MONTH and WORST MONTH cards across multi-month history', (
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
            amountCents: 20000,
            categoryId: foodId,
            date: DateTime(2026, 11, 10),
            createdAtMs: 1,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 50000,
            categoryId: foodId,
            date: DateTime(2026, 10, 10),
            createdAtMs: 2,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(StatsHistoryScreen(controller: c)),
      );
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();

      expect(find.text('BEST MONTH'), findsOneWidget);
      expect(find.text('WORST MONTH'), findsOneWidget);
      expect(find.text('₹200.00 spent'), findsOneWidget);
      expect(find.text('₹500.00 spent'), findsOneWidget);
    });
  });
}
