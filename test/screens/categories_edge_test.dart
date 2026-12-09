import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/screens/categories_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CategoriesScreen edge cases', () {
    testWidgets('shows all 9 default categories and budget limits in Manage tab', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 0,
          categoryLimits: <int, int?>{foodId: 25000},
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(CategoriesScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.text('Budgets & Manage'));
      await tester.pump();

      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Limit: ₹250.00 • Spent ₹0.00'), findsOneWidget);
      expect(find.text('Transport'), findsOneWidget);
      expect(find.text('Unlimited • Spent ₹0.00'), findsWidgets);
      expect(find.text('Monthly Budgets'), findsOneWidget);
      expect(find.text('On track'), findsOneWidget);
      expect(find.text('Near limit'), findsOneWidget);
      expect(find.text('Over budget'), findsOneWidget);
    });

    testWidgets('creates a new category from CategoriesScreen AppBar button', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(CategoriesScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('categories_add_button')));
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'Travel',
      );
      await tester.tap(find.byKey(const Key('category_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.categories.any((BudgetCategory cat) => cat.name == 'Travel'),
      );

      expect(c.categories.length, 10);
    });
  });
}
