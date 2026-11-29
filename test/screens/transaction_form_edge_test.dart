import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/transaction_form_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('TransactionFormScreen edge cases', () {
    testWidgets('rejects zero and >2 decimal amounts on save', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(TransactionFormScreen(controller: c)),
      );
      await tester.pump();

      await tester.enterText(find.byKey(const Key('tx_amount_field')), '0');
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await tester.pump();
      expect(find.text('Amount must be greater than zero'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 400),
      );
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('tx_amount_field')),
        '12.345',
      );
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await tester.pump();
      expect(
        find.text('Enter a valid amount (up to 2 decimals)'),
        findsOneWidget,
      );
      expect(c.monthTransactions, isEmpty);
    });

    testWidgets('pre-selects initialType income and initialCategoryId when provided', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int healthId = c.categories.firstWhere((e) => e.name == 'Health').id!;

      await tester.pumpWidget(
        wrapWithTestApp(
          TransactionFormScreen(
            controller: c,
            initialType: TransactionType.expense,
            initialCategoryId: healthId,
          ),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byKey(const Key('tx_amount_field')), '75');
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await pumpRealAsync(tester, until: () => c.monthTransactions.isNotEmpty);

      expect(c.monthTransactions.single.categoryId, healthId);
      expect(c.monthTransactions.single.amountCents, 7500);
    });
  });
}
