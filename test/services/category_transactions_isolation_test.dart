import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:pocketplan/services/transaction_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('TransactionService category isolation across cycles', () {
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

    test('filters single category across months without leaking other categories or months', () async {
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 1000,
          categoryId: 1,
          date: DateTime(2026, 10, 20),
          createdAtMs: 1,
        ),
      );
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 2000,
          categoryId: 1,
          date: DateTime(2026, 11, 20),
          createdAtMs: 2,
        ),
      );
      await service.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 3000,
          categoryId: 2,
          date: DateTime(2026, 11, 20),
          createdAtMs: 3,
        ),
      );

      final List<BudgetTransaction> novFood =
          await service.getTransactionsForCategoryInCycle(1, '2026-11');
      expect(novFood.length, 1);
      expect(novFood.single.amountCents, 2000);

      final List<BudgetTransaction> octFood =
          await service.getTransactionsForCategoryInCycle(1, '2026-10');
      expect(octFood.length, 1);
      expect(octFood.single.amountCents, 1000);
    });
  });
}
