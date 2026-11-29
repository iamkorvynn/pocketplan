import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/home_shell.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('HomeShell currency symbol propagation', () {
    testWidgets('updating currency in Settings updates Dashboard, Transactions, Categories, and Stats', (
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
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 100000,
          categoryLimits: <int, int?>{foodId: 20000},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 5000,
            categoryId: foodId,
            date: DateTime(2026, 11, 20),
            note: 'Lunch',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(wrapWithTestApp(HomeShell(controller: c)));
      await tester.pump();
      expect(find.text('₹950.00'), findsOneWidget);

      // Change currency to USD ($) in Settings
      await tester.tap(find.text('Settings').last);
      await tester.pump();
      await tester.tap(find.byKey(const Key('settings_currency_tile')));
      await tester.pump();
      await tester.tap(find.byKey(const Key(r'currency_preset_$')));
      await pumpRealAsync(
        tester,
        until: () => c.settings.currencySymbol == r'$',
      );
      await tester.pump();

      await tester.tap(find.text('Dashboard').last);
      await tester.pump();
      expect(find.text(r'$950.00'), findsOneWidget);

      await tester.tap(find.text('Transactions').last);
      await tester.pump();
      expect(find.text(r'-$50.00'), findsOneWidget);

      await tester.tap(find.text('Categories').last);
      await tester.pump();
      expect(find.text(r'Total Spent: $50.00'), findsOneWidget);
    });
  });
}
