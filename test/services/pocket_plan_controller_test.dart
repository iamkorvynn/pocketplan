import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('PocketPlanController initialization', () {
    test('starts empty with 9 default categories and zero financial data', () async {
      final env = await createTestController();
      addTearDown(env.controller.disposeDatabase);
      final PocketPlanController c = env.controller;

      expect(c.isInitialized, isTrue);
      expect(c.isLoading, isFalse);
      expect(c.selectedMonthKey, '2026-11');
      expect(c.categories.length, 9);
      expect(c.monthTransactions, isEmpty);
      expect(c.monthBudgets, isEmpty);
      expect(c.monthIncome, isNull);
      expect(c.monthSummary.totalIncomeCents, 0);
      expect(c.monthSummary.totalSpentCents, 0);
      expect(c.monthSummary.moneyLeftCents, 0);
      expect(c.monthSummary.alerts, isEmpty);
      expect(c.settings, const AppSettings());
      expect(env.scheduler.initialized, isTrue);
    });
  });
}
