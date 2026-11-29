import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:pocketplan/services/transaction_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('TransactionService CRUD', () {
    late DatabaseHelper helper;
    late TransactionService service;

    setUp(() {
      helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: inMemoryDatabasePath,
      );
      service = TransactionService(helper);
    });

    tearDown(() async {
      await helper.close();
    });

    test('inserts, updates, and deletes income and expense transactions', () async {
      final BudgetTransaction expense = await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 2499,
          categoryId: 1,
          date: DateTime(2026, 11, 29),
          note: 'Dinner',
          paymentMethod: PaymentMethod.card,
          createdAtMs: 1000,
        ),
      );
      expect(expense.id, isNotNull);

      final BudgetTransaction income = await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.income,
          amountCents: 150000,
          date: DateTime(2026, 11, 1),
          note: 'Salary',
          createdAtMs: 2000,
        ),
      );
      expect(income.id, isNotNull);

      final BudgetTransaction updated = await service.updateTransaction(
        expense.copyWith(amountCents: 3000, note: 'Team Dinner'),
      );
      expect(updated.amountCents, 3000);

      List<BudgetTransaction> all = await service.getAllTransactions();
      expect(all.length, 2);
      expect(all.first.note, 'Team Dinner');

      final int deleted = await service.deleteTransaction(expense.id!);
      expect(deleted, 1);

      all = await service.getAllTransactions();
      expect(all.length, 1);
      expect(all.first.id, income.id);
    });

    test('validates positive amount and expense categoryId', () async {
      await expectLater(
        service.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 0,
            categoryId: 1,
            date: DateTime(2026, 11, 29),
            createdAtMs: 1,
          ),
        ),
        throwsArgumentError,
      );

      await expectLater(
        service.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 500,
            categoryId: null,
            date: DateTime(2026, 11, 29),
            createdAtMs: 1,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}
