import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/home_shell.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('HomeShell end-to-end user journeys', () {
    void setPhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('budget setup -> quick add -> 80% warning -> 100% alert', (
      WidgetTester tester,
    ) async {
      setPhoneViewport(tester);
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.pumpWidget(wrapWithTestApp(HomeShell(controller: c)));
      await tester.pump();

      // Open Budget Setup from Dashboard AppBar
      await tester.tap(find.byKey(const Key('dashboard_budget_setup_button')));
      await tester.pump();
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('budget_base_income_field')),
        '5000',
      );
      await tester.enterText(
        find.byKey(Key('budget_limit_field_$foodId')),
        '100',
      );
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -600),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('budget_setup_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthSummary.baseIncomeCents == 500000,
      );
      await tester.pump();

      expect(find.text('₹5,000.00'), findsWidgets);

      // Quick Add 85 in Food -> triggers 80% warning banner
      await tester.tap(find.byKey(const Key('dashboard_quick_add_fab')));
      await tester.pump();
      await tester.pump();

      await tester.enterText(find.byKey(const Key('tx_amount_field')), '85');
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthSummary.warningAlerts.isNotEmpty,
      );
      await tester.pump();

      expect(
        find.byKey(const Key('warning_spending_alert_banner')),
        findsOneWidget,
      );

      // Add 25 more in Food -> triggers 100%+ critical alert banner
      await tester.tap(find.byKey(const Key('dashboard_quick_add_fab')));
      await tester.pump();
      await tester.pump();

      await tester.enterText(find.byKey(const Key('tx_amount_field')), '25');
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthSummary.criticalAlerts.isNotEmpty,
      );
      await tester.pump();

      expect(
        find.byKey(const Key('critical_spending_alert_banner')),
        findsOneWidget,
      );
    });

    testWidgets('Stats History tap jumps to month Dashboard and Settings Clear All resets app', (
      WidgetTester tester,
    ) async {
      setPhoneViewport(tester);
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 200000,
          categoryLimits: <int, int?>{foodId: 50000},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 15000,
            categoryId: foodId,
            date: DateTime(2026, 10, 12),
            note: 'October lunch',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(wrapWithTestApp(HomeShell(controller: c)));
      await tester.pump();

      // Switch to Stats tab and tap October 2026 in Monthly History
      await tester.tap(find.text('Stats').last);
      await tester.pump();
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pump();

      await tester.tap(find.text('October 2026'));
      await pumpRealAsync(
        tester,
        until: () => c.selectedMonthKey == '2026-10',
      );
      await tester.pump();

      // Should jump to Dashboard on October 2026
      expect(find.text('October 2026'), findsWidgets);

      // Switch to Settings and Clear all data
      await tester.tap(find.text('Settings').last);
      await tester.pump();

      await tester.tap(find.byKey(const Key('settings_clear_all_tile')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('confirm_clear_all_button')));
      await pumpRealAsync(
        tester,
        until: () => c.statsOverview.monthlyHistory.isEmpty,
      );

      expect(c.monthSummary.totalIncomeCents, 0);
      expect(c.monthTransactions, isEmpty);
      expect(c.selectedMonthKey, '2026-11');
    });
  });
}
