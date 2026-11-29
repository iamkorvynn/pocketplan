import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/services/category_service.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('CategoryService edge cases', () {
    late DatabaseHelper helper;
    late CategoryService service;

    setUp(() {
      helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: inMemoryDatabasePath,
      );
      service = CategoryService(helper);
    });

    tearDown(() async {
      await helper.close();
    });

    test('enforces case-insensitive unique names in SQLite', () async {
      await expectLater(
        service.createCategory(
          name: 'FOOD',
          colorValue: 0xFF0D9488,
          iconCodePoint: Icons.restaurant_outlined.codePoint,
        ),
        throwsException,
      );
    });

    test('deleting multiple categories sequentially consolidates all transactions into Other', () async {
      final List<BudgetCategory> initial = await service.getCategories();
      final BudgetCategory food = initial.firstWhere((e) => e.name == 'Food');
      final BudgetCategory health = initial.firstWhere((e) => e.name == 'Health');
      final BudgetCategory other = initial.firstWhere((e) => e.isFallback);

      final Database db = await helper.database;
      await db.insert('transactions', <String, Object?>{
        'type': 'expense',
        'amount_cents': 1000,
        'category_id': food.id,
        'date_iso': '2026-11-01',
        'month_key': '2026-11',
        'created_at_ms': 1,
      });
      await db.insert('transactions', <String, Object?>{
        'type': 'expense',
        'amount_cents': 2000,
        'category_id': health.id,
        'date_iso': '2026-11-02',
        'month_key': '2026-11',
        'created_at_ms': 2,
      });

      expect(await service.deleteCategory(food.id!), 1);
      expect(await service.deleteCategory(health.id!), 1);

      final List<Map<String, Object?>> txs = await db.query('transactions');
      expect(txs.length, 2);
      expect(txs.every((r) => r['category_id'] == other.id), isTrue);
    });

    test('deleting nonexistent category id returns 0', () async {
      expect(await service.deleteCategory(99999), 0);
    });

    test('updateCategory throws ArgumentError when id is null', () async {
      await expectLater(
        service.updateCategory(
          const BudgetCategory(
            name: 'Orphan',
            colorValue: 0xFF000000,
            iconCodePoint: 0xe148,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}
