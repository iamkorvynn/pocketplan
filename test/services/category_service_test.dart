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
}
