import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/home_shell.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('HomeShell category deletion journey', () {
    testWidgets('creating category, logging expense, and deleting moves entry to Other', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(wrapWithTestApp(HomeShell(controller: c)));
      await tester.pump();

      // Create custom category Pets via Categories screen
      await tester.tap(find.text('Categories').last);
      await tester.pump();
      await tester.tap(find.byKey(const Key('categories_add_button')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'Pets',
      );
      await tester.tap(find.byKey(const Key('category_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.categories.any((BudgetCategory cat) => cat.name == 'Pets'),
      );

      final BudgetCategory pets = c.categories.firstWhere((e) => e.name == 'Pets');
      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 3300,
            categoryId: pets.id,
            date: DateTime(2026, 11, 22),
            note: 'Pet food',
            createdAtMs: 1,
          ),
        );
      });
      await tester.pump();

      // Switch to Budgets & Manage and delete Pets
      await tester.tap(find.text('Budgets & Manage'));
      await tester.pump();
      await tester.drag(find.byType(ListView).last, const Offset(0, -400));
      await tester.pump();

      await tester.tap(find.byKey(Key('delete_category_${pets.id}')));
      await tester.pump();
      await tester.tap(find.text('Delete'));
      await pumpRealAsync(
        tester,
        until: () => c.categoryById(pets.id) == null,
      );

      // Verify Pet food now displays under Other in Transactions tab
      await tester.tap(find.text('Transactions').last);
      await tester.pump();
      expect(find.text('Pet food'), findsOneWidget);
      expect(find.text('Other • 22 Nov 2026'), findsOneWidget);
    });
  });
}
