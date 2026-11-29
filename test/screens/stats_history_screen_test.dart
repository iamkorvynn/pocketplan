import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/stats_history_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('StatsHistoryScreen', () {
    testWidgets('shows empty states when no spending or history exists', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(StatsHistoryScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('Stats & History'), findsOneWidget);
      expect(find.text('6-Month Spending Trend'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.text('None yet'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
      expect(find.text('No spending history yet'), findsOneWidget);
      expect(find.text('No monthly history yet'), findsOneWidget);
    });

    testWidgets('renders 6-month trend, KPIs, top categories, and monthly history jump', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(
        tester,
        now: DateTime(2026, 11, 20),
      );
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;
      final int rentId =
          c.categories.firstWhere((e) => e.name == 'Rent & Housing').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 200000,
          categoryLimits: <int, int?>{},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 40000,
            categoryId: foodId,
            date: DateTime(2026, 11, 5),
            note: 'Bulk groceries',
            createdAtMs: 1,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 60000,
            categoryId: rentId,
            date: DateTime(2026, 10, 1),
            note: 'October rent',
            createdAtMs: 2,
          ),
        );
      });

      String? jumpedToMonth;
      await tester.pumpWidget(
        wrapWithTestApp(
          StatsHistoryScreen(
            controller: c,
            onJumpToMonthDashboard: () => jumpedToMonth = c.selectedMonthKey,
          ),
        ),
      );
      await tester.pump();

      // Nov: income 200000, spent 40000 -> savings rate 80%, avg daily 40000 ~/ 20 = 2000 (₹20.00)
      expect(find.text('80%'), findsOneWidget);
      expect(find.text('₹20.00'), findsOneWidget);
      expect(find.text('₹400.00'), findsOneWidget);
      expect(find.text('Bulk groceries • Food'), findsOneWidget);

      // Scroll down to Top Categories Overall & Monthly History
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();

      expect(find.text('Rent & Housing'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();

      expect(find.text('October 2026'), findsOneWidget);
      await tester.tap(find.text('October 2026'));
      await pumpRealAsync(
        tester,
        until: () => jumpedToMonth == '2026-10',
      );
      expect(jumpedToMonth, '2026-10');
    });

    testWidgets('shows Spending by Payment Method chips when expenses have methods', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1500,
            categoryId: foodId,
            date: DateTime(2026, 11, 5),
            paymentMethod: PaymentMethod.upi,
            createdAtMs: 1,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 4500,
            categoryId: foodId,
            date: DateTime(2026, 11, 6),
            paymentMethod: PaymentMethod.card,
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

      expect(find.text('Spending by Payment Method'), findsOneWidget);
      expect(find.text('Card: ₹45.00'), findsOneWidget);
      expect(find.text('UPI: ₹15.00'), findsOneWidget);
    });
  });
}
