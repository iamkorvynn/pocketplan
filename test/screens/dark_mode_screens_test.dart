import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/categories_screen.dart';
import 'package:pocketplan/screens/dashboard_screen.dart';
import 'package:pocketplan/screens/settings_screen.dart';
import 'package:pocketplan/screens/stats_history_screen.dart';
import 'package:pocketplan/screens/transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('Dark mode screen rendering', () {
    Future<PocketPlanController> populatedController(
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;
      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 200000,
          categoryLimits: <int, int?>{foodId: 10000},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 11000,
            categoryId: foodId,
            date: DateTime(2026, 11, 20),
            note: 'Dinner',
            createdAtMs: 1,
          ),
        );
      });
      return c;
    }

    testWidgets('DashboardScreen renders cleanly in dark mode', (
      WidgetTester tester,
    ) async {
      final PocketPlanController c = await populatedController(tester);
      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          DashboardScreen(controller: c),
        ),
      );
      await tester.pump();
      expect(find.text('PocketPlan'), findsOneWidget);
      expect(find.text('Food reached 100%+ of budget'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TransactionsScreen and CategoriesScreen render cleanly in dark mode', (
      WidgetTester tester,
    ) async {
      final PocketPlanController c = await populatedController(tester);
      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          TransactionsScreen(controller: c),
        ),
      );
      await tester.pump();
      expect(find.text('Dinner'), findsOneWidget);

      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          CategoriesScreen(controller: c),
        ),
      );
      await tester.pump();
      expect(find.text('Food'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('StatsHistoryScreen and SettingsScreen render cleanly in dark mode', (
      WidgetTester tester,
    ) async {
      final PocketPlanController c = await populatedController(tester);
      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          StatsHistoryScreen(controller: c),
        ),
      );
      await tester.pump();
      expect(find.text('Stats & History'), findsOneWidget);

      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          SettingsScreen(controller: c),
        ),
      );
      await tester.pump();
      expect(find.text('Settings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
