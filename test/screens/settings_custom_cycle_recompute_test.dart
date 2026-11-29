import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/home_shell.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('Custom monthStartDay dynamic re-bucketing', () {
    testWidgets('changing monthStartDay in Settings re-buckets Dashboard totals', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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
            amountCents: 45000,
            categoryId: foodId,
            date: DateTime(2026, 12, 3),
            note: 'Dec 3 dinner',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(wrapWithTestApp(HomeShell(controller: c)));
      await tester.pump();
      expect(c.monthSummary.totalSpentCents, 0);

      await tester.tap(find.text('Settings').last);
      await tester.pump();

      await tester.tap(find.byKey(const Key('settings_start_day_tile')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('month_start_day_chip_5')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('month_start_day_save')));
      await pumpRealAsync(
        tester,
        until: () => c.settings.monthStartDay == 5,
      );

      expect(c.monthSummary.totalSpentCents, 45000);
      await tester.tap(find.text('Dashboard').last);
      await tester.pump();
      expect(find.text('5 Nov – 4 Dec'), findsOneWidget);
      expect(find.text('₹450.00'), findsOneWidget);
    });
  });
}
