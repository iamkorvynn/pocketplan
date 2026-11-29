import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/screens/category_form_dialog.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';
import 'package:pocketplan/theme/app_colors.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CategoryFormDialog', () {
    testWidgets('validates duplicate names and creates a custom category', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(CategoryFormDialog(controller: c)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'food',
      );
      await tester.tap(find.byKey(const Key('category_save_button')));
      await tester.pump();
      expect(find.text('Category "food" already exists'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'Subscriptions',
      );
      final int thirdColor = AppColors.categorySwatches[2].toARGB32();
      await tester.tap(find.byKey(Key('color_swatch_$thirdColor')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('category_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.categories.length == 10,
      );

      expect(c.categories.length, 10);
      expect(c.categories.last.name, 'Subscriptions');
      expect(c.categories.last.colorValue, thirdColor);
    });

    testWidgets('edits existing category name and color', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere(
        (BudgetCategory cat) => cat.name == 'Food',
      );

      await tester.pumpWidget(
        wrapWithTestApp(CategoryFormDialog(controller: c, existing: food)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'Dining Out',
      );
      final int fourthColor = AppColors.categorySwatches[3].toARGB32();
      await tester.tap(find.byKey(Key('color_swatch_$fourthColor')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('category_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.categoryById(food.id)?.name == 'Dining Out',
      );

      final BudgetCategory? updated = c.categoryById(food.id);
      expect(updated?.name, 'Dining Out');
      expect(updated?.colorValue, fourthColor);
    });
  });
}
