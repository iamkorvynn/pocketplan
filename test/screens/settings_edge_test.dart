import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/settings_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('SettingsScreen edge cases', () {
    for (final preset in AppSettings.currencyPresets) {
      testWidgets('selects preset currency ${preset.symbol}', (
        WidgetTester tester,
      ) async {
        final env = await createWidgetTestController(tester);
        final PocketPlanController c = env.controller;

        await tester.pumpWidget(
          wrapWithTestApp(SettingsScreen(controller: c)),
        );
        await tester.pump();

        await tester.tap(find.byKey(const Key('settings_currency_tile')));
        await tester.pump();
        await tester.tap(find.byKey(Key('currency_preset_${preset.symbol}')));
        await pumpRealAsync(
          tester,
          until: () => c.settings.currencySymbol == preset.symbol,
        );
        expect(c.settings.currencySymbol, preset.symbol);
      });
    }

    testWidgets('applies custom currency symbol from text field', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(SettingsScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('settings_currency_tile')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('custom_currency_field')),
        'CHF',
      );
      await tester.tap(find.byKey(const Key('custom_currency_save')));
      await pumpRealAsync(
        tester,
        until: () => c.settings.currencySymbol == 'CHF',
      );
      expect(c.settings.currencySymbol, 'CHF');
    });

    testWidgets('shows permission snackbar when reminder permission is denied', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      env.scheduler.permissionGranted = false;

      await tester.pumpWidget(
        wrapWithTestApp(SettingsScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('settings_reminder_switch')));
      await pumpRealAsync(
        tester,
        until: () => find
            .text('Notification permission is required for reminders.')
            .evaluate()
            .isNotEmpty,
      );
      expect(c.settings.reminderEnabled, isFalse);
    });

    testWidgets('cancelling clear all data preserves existing transactions', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1200,
            categoryId: c.categories.first.id,
            date: DateTime(2026, 11, 20),
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(SettingsScreen(controller: c)),
      );
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      await tester.tap(find.byKey(const Key('settings_clear_all_tile')));
      await tester.pump();
      await tester.tap(find.text('Cancel'));
      await tester.pump();

      expect(c.monthTransactions.length, 1);
    });
  });
}
