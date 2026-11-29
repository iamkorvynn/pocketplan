import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/settings_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('SettingsScreen preferences', () {
    testWidgets('updates currency symbol and theme mode', (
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
      await tester.tap(find.byKey(const Key(r'currency_preset_$')));
      await pumpRealAsync(
        tester,
        until: () => c.settings.currencySymbol == r'$',
      );
      expect(c.settings.currencySymbol, r'$');
      expect(find.text(r'Currently "$"'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pump();
      await tester.tap(find.text('Dark'));
      await pumpRealAsync(
        tester,
        until: () => c.settings.themeMode == ThemeMode.dark,
      );
      expect(c.settings.themeMode, ThemeMode.dark);
    });

    testWidgets('updates month start day via picker dialog', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(SettingsScreen(controller: c)),
      );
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

      expect(c.settings.monthStartDay, 5);
      expect(find.text('Day 5 of month'), findsOneWidget);
    });

    testWidgets('toggles daily reminder and clears all data with confirmation', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1500,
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

      await tester.tap(find.byKey(const Key('settings_reminder_switch')));
      await pumpRealAsync(
        tester,
        until: () => c.settings.reminderEnabled,
      );
      expect(c.settings.reminderEnabled, isTrue);
      expect(env.scheduler.scheduleCallCount, 1);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      await tester.tap(find.byKey(const Key('settings_clear_all_tile')));
      await tester.pump();
      expect(find.text('Clear all data?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_clear_all_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthTransactions.isEmpty && !c.settings.reminderEnabled,
      );

      expect(c.monthTransactions, isEmpty);
      expect(c.settings.reminderEnabled, isFalse);
      expect(find.text('All local data cleared'), findsOneWidget);
    });
  });
}
