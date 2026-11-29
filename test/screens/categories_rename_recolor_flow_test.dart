import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/categories_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';
import 'package:pocketplan/theme/app_colors.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CategoriesScreen rename and recolor flow', () {
    testWidgets('renaming and recoloring a category updates both Manage and Breakdown tabs', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere((e) => e.name == 'Food');

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 5000,
            categoryId: food.id,
            date: DateTime(2026, 11, 10),
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(wrapWithTestApp(CategoriesScreen(controller: c)));
      await tester.pump();

      await tester.tap(find.text('Budgets & Manage'));
      await tester.pump();

      await tester.tap(find.byKey(Key('edit_category_${food.id}')));
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'Groceries',
      );
      final int nextColor = AppColors.categorySwatches[4].toARGB32();
      await tester.tap(find.byKey(Key('color_swatch_$nextColor')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('category_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.categoryById(food.id)?.name == 'Groceries',
      );

      await tester.tap(find.text('Breakdown'));
      await tester.pump();
      expect(find.text('Groceries'), findsOneWidget);
      expect(c.categoryById(food.id)?.colorValue, nextColor);
    });
  });
}
