import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:pocketplan/services/settings_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsService edge cases', () {
    late DatabaseHelper helper;
    late SettingsService service;

    setUp(() {
      helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: inMemoryDatabasePath,
      );
      service = SettingsService(helper);
    });

    tearDown(() async {
      await helper.close();
    });

    test('handles partial or malformed persisted settings rows gracefully', () async {
      final Database db = await helper.database;
      await db.insert('app_settings', <String, Object?>{
        'key': 'month_start_day',
        'value': 'not-a-number',
      });
      await db.insert('app_settings', <String, Object?>{
        'key': 'currency_symbol',
        'value': 'CHF',
      });

      final AppSettings loaded = await service.loadSettings();
      expect(loaded.currencySymbol, 'CHF');
      expect(loaded.monthStartDay, 1);
      expect(loaded.themeMode, ThemeMode.system);
    });

    test('clearAllData is idempotent when called on an already empty database', () async {
      final AppSettings first = await service.clearAllData();
      final AppSettings second = await service.clearAllData();
      expect(first, const AppSettings());
      expect(second, const AppSettings());

      final Database db = await helper.database;
      expect((await db.query('categories')).length, 9);
    });
  });
}
