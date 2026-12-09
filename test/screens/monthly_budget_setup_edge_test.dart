import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/screens/monthly_budget_setup_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('MonthlyBudgetSetupScreen edge cases', () {
    testWidgets('shows snackbar when copying from empty previous month', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(MonthlyBudgetSetupScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('copy_previous_month_button')));
      await pumpRealAsync(
        tester,
        until: () => find
            .text('No budgets found in the previous month')
            .evaluate()
            .isNotEmpty,
      );

      expect(
        find.text('No budgets found in the previous month'),
        findsOneWidget,
      );
    });

    testWidgets('validates invalid decimal in offscreen category field', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.pumpWidget(
        wrapWithTestApp(MonthlyBudgetSetupScreen(controller: c)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(Key('budget_limit_field_$foodId')),
        '10.999',
      );
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -800),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('budget_setup_save_button')));
      await tester.pump();

      expect(
        find.text('Enter a valid amount (up to 2 decimals)'),
        findsOneWidget,
      );
      expect(c.monthBudgets, isEmpty);
    });

    testWidgets('adjusts category budget with stepper buttons and updates remaining unallocated', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.pumpWidget(
        wrapWithTestApp(MonthlyBudgetSetupScreen(controller: c)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('budget_base_income_field')),
        '500',
      );
      await tester.pump();

      await tester.tap(find.byKey(Key('inc_budget_limit_$foodId')));
      await tester.pump();
      expect(find.text('Total: ₹100.00'), findsOneWidget);

      await tester.tap(find.byKey(Key('inc_budget_limit_$foodId')));
      await tester.pump();
      expect(find.text('Total: ₹200.00'), findsOneWidget);

      await tester.tap(find.byKey(Key('dec_budget_limit_$foodId')));
      await tester.pump();
      expect(find.text('Total: ₹100.00'), findsOneWidget);
    });
  });
}
