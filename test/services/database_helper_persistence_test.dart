import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pocketplan/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DatabaseHelper disk persistence and schema', () {
    test('persists data across close and reopen on disk', () async {
      final Directory tempDir = await Directory.systemTemp.createTemp(
        'pocketplan_db_test_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final String dbPath = p.join(tempDir.path, 'pocketplan_test.db');
      final DatabaseHelper helper1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: dbPath,
      );
      final Database db1 = await helper1.database;
      await db1.insert('month_incomes', <String, Object?>{
        'month_key': '2026-11',
        'base_income_cents': 500000,
      });
      await helper1.close();

      final DatabaseHelper helper2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: dbPath,
      );
      final Database db2 = await helper2.database;
      final List<Map<String, Object?>> rows = await db2.query('month_incomes');
      expect(rows.length, 1);
      expect(rows.first['base_income_cents'], 500000);
      await helper2.close();
    });

    test('enables foreign keys PRAGMA and creates expected indexes', () async {
      final DatabaseHelper helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: inMemoryDatabasePath,
      );
      addTearDown(helper.close);

      final Database db = await helper.database;
      final List<Map<String, Object?>> fk = await db.rawQuery(
        'PRAGMA foreign_keys',
      );
      expect(fk.first.values.first, 1);

      final List<Map<String, Object?>> indexes = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
      );
      final Set<String> names = indexes
          .map((Map<String, Object?> r) => r['name'] as String)
          .toSet();
      expect(
        names,
        containsAll(<String>[
          'idx_transactions_date',
          'idx_transactions_month',
          'idx_transactions_category',
          'idx_category_budgets_month',
        ]),
      );
    });
  });
}
