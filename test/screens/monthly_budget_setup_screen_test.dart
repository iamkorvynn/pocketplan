import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/screens/monthly_budget_setup_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('MonthlyBudgetSetupScreen', () {
    testWidgets('saves base monthly income and category limits including offscreen rows', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere((e) => e.name == 'Food');
      final BudgetCategory other = c.categories.firstWhere((e) => e.name == 'Other');

      await tester.pumpWidget(
        wrapWithTestApp(MonthlyBudgetSetupScreen(controller: c)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('budget_base_income_field')),
        '4000',
      );
      await tester.enterText(
        find.byKey(Key('budget_limit_field_${food.id}')),
        '600',
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -600),
      );
      await tester.pump();
      await tester.enterText(
        find.byKey(Key('budget_limit_field_${other.id}')),
        '150',
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('budget_setup_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthSummary.baseIncomeCents == 400000,
      );

      expect(c.monthSummary.baseIncomeCents, 400000);
      expect(c.monthSummary.totalBudgetLimitCents, 75000);
    });

    testWidgets('copies budgets from previous month when tapped', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.goToPreviousMonth();
        await c.saveMonthSetup(
          baseIncomeCents: 350000,
          categoryLimits: <int, int?>{foodId: 50000},
        );
        await c.goToNextMonth();
      });

      await tester.pumpWidget(
        wrapWithTestApp(MonthlyBudgetSetupScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('copy_previous_month_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthSummary.baseIncomeCents == 350000,
      );

      expect(c.monthSummary.baseIncomeCents, 350000);
      expect(c.monthSummary.totalBudgetLimitCents, 50000);
      expect(find.text('Copied budgets from previous month'), findsOneWidget);
    });

    testWidgets('updates live total and clears a category limit back to unlimited', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 100000,
          categoryLimits: <int, int?>{foodId: 30000},
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(MonthlyBudgetSetupScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('Total: ₹300.00'), findsOneWidget);

      await tester.tap(find.byKey(Key('clear_budget_limit_$foodId')));
      await tester.pump();
      expect(find.text('Total: ₹0.00'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -800),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('budget_setup_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthSummary.totalBudgetLimitCents == 0,
      );

      expect(c.monthBudgets, isEmpty);
    });
  });
}
