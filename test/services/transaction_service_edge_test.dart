import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:pocketplan/services/transaction_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('TransactionService edge cases', () {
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

    test('includes boundary start and end dates inclusively', () async {
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 100,
          categoryId: 1,
          date: DateTime(2026, 11, 1),
          createdAtMs: 1,
        ),
      );
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 200,
          categoryId: 1,
          date: DateTime(2026, 11, 30),
          createdAtMs: 2,
        ),
      );
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 300,
          categoryId: 1,
          date: DateTime(2026, 12, 1),
          createdAtMs: 3,
        ),
      );

      final List<BudgetTransaction> nov = await service.getTransactionsForCycle(
        '2026-11',
      );
      expect(nov.length, 2);
      expect(nov.map((e) => e.amountCents).toList(), <int>[200, 100]);
    });

    test('switching transaction from expense to income clears categoryId in SQLite', () async {
      final BudgetTransaction expense = await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 5000,
          categoryId: 2,
          date: DateTime(2026, 11, 15),
          paymentMethod: PaymentMethod.cash,
          createdAtMs: 10,
        ),
      );

      final BudgetTransaction switched = await service.updateTransaction(
        expense.copyWith(type: TransactionType.income),
      );
      expect(switched.categoryId, isNull);

      final List<BudgetTransaction> all = await service.getAllTransactions();
      expect(all.single.type, TransactionType.income);
      expect(all.single.categoryId, isNull);
    });

    test('orders same-date transactions by createdAtMs descending', () async {
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 100,
          categoryId: 1,
          date: DateTime(2026, 11, 15),
          note: 'First',
          createdAtMs: 100,
        ),
      );
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 200,
          categoryId: 1,
          date: DateTime(2026, 11, 15),
          note: 'Second',
          createdAtMs: 200,
        ),
      );

      final List<BudgetTransaction> list = await service.getAllTransactions();
      expect(list.first.note, 'Second');
      expect(list.last.note, 'First');
    });

    test('deleteTransaction returns 0 for unknown id and update throws without id', () async {
      expect(await service.deleteTransaction(9999), 0);
      await expectLater(
        service.updateTransaction(
          BudgetTransaction(
            type: TransactionType.income,
            amountCents: 1000,
            date: DateTime(2026, 11, 1),
            createdAtMs: 1,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}
