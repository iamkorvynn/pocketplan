import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/services/category_service.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('CategoryService CRUD', () {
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

    test('loads default categories in ascending sort order', () async {
      final List<BudgetCategory> list = await service.getCategories();
      expect(list.length, 9);
      expect(list.first.name, 'Food');
      expect(list.last.name, 'Other');
    });

    test('creates, renames, and recolors a custom category', () async {
      final BudgetCategory created = await service.createCategory(
        name: 'Coffee',
        colorValue: 0xFFEA580C,
        iconCodePoint: Icons.local_cafe_outlined.codePoint,
      );
      expect(created.id, isNotNull);
      expect(created.isDefault, isFalse);
      expect(created.sortOrder, 9);

      final BudgetCategory updated = await service.updateCategory(
        created.copyWith(
          name: 'Specialty Coffee',
          colorValue: 0xFF9333EA,
        ),
      );
      expect(updated.name, 'Specialty Coffee');
      expect(updated.colorValue, 0xFF9333EA);

      final List<BudgetCategory> all = await service.getCategories();
      expect(all.length, 10);
      expect(all.last.name, 'Specialty Coffee');
      expect(all.last.colorValue, 0xFF9333EA);
    });

    test('rejects empty category names on create and update', () async {
      await expectLater(
        service.createCategory(
          name: '   ',
          colorValue: 0xFF0D9488,
          iconCodePoint: Icons.category_outlined.codePoint,
        ),
        throwsArgumentError,
      );

      final List<BudgetCategory> list = await service.getCategories();
      await expectLater(
        service.updateCategory(list.first.copyWith(name: '  ')),
        throwsArgumentError,
      );
    });
  });

  group('CategoryService deleteCategory', () {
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

    test('moves existing transactions to Other and deletes category budgets', () async {
      final List<BudgetCategory> categories = await service.getCategories();
      final BudgetCategory food = categories.firstWhere(
        (BudgetCategory c) => c.name == 'Food',
      );
      final BudgetCategory other = categories.firstWhere(
        (BudgetCategory c) => c.isFallback,
      );

      final Database db = await helper.database;
      await db.insert('transactions', <String, Object?>{
        'type': 'expense',
        'amount_cents': 1500,
        'category_id': food.id,
        'date_iso': '2026-11-10',
        'month_key': '2026-11',
        'created_at_ms': 1000,
      });
      await db.insert('transactions', <String, Object?>{
        'type': 'expense',
        'amount_cents': 2500,
        'category_id': food.id,
        'date_iso': '2026-11-11',
        'month_key': '2026-11',
        'created_at_ms': 2000,
      });
      await db.insert('category_budgets', <String, Object?>{
        'month_key': '2026-11',
        'category_id': food.id,
        'limit_cents': 50000,
      });

      final int moved = await service.deleteCategory(food.id!);
      expect(moved, 2);

      final List<BudgetCategory> remaining = await service.getCategories();
      expect(remaining.any((BudgetCategory c) => c.id == food.id), isFalse);

      final List<Map<String, Object?>> txs = await db.query('transactions');
      expect(txs.length, 2);
      expect(txs.every((Map<String, Object?> r) => r['category_id'] == other.id), isTrue);

      final List<Map<String, Object?>> budgets = await db.query(
        'category_budgets',
      );
      expect(budgets, isEmpty);
    });

    test('prevents deleting the protected Other fallback category', () async {
      final List<BudgetCategory> categories = await service.getCategories();
      final BudgetCategory other = categories.firstWhere(
        (BudgetCategory c) => c.isFallback,
      );

      await expectLater(
        service.deleteCategory(other.id!),
        throwsStateError,
      );
    });
  });
}
