import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:pocketplan/services/settings_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsService load and save', () {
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

    test('returns default settings when nothing is persisted', () async {
      final AppSettings settings = await service.loadSettings();
      expect(settings, const AppSettings());
      expect(settings.reminderEnabled, isFalse);
      expect(settings.monthStartDay, 1);
    });

    test('persists currency, monthStartDay, reminder, and themeMode', () async {
      const AppSettings updated = AppSettings(
        currencySymbol: r'$',
        monthStartDay: 10,
        reminderEnabled: true,
        reminderHour: 21,
        reminderMinute: 30,
        themeMode: ThemeMode.dark,
      );
      await service.saveSettings(updated);

      final AppSettings loaded = await service.loadSettings();
      expect(loaded, updated);
    });

    test('clearAllData wipes financial data and restores 9 default categories', () async {
      final Database db = await helper.database;
      await service.saveSettings(const AppSettings(currencySymbol: r'$'));
      await db.insert('categories', <String, Object?>{
        'name': 'Custom',
        'color_value': 0xFF000000,
        'icon_code_point': 0xe148,
        'is_default': 0,
        'is_fallback': 0,
        'sort_order': 10,
      });
      await db.insert('month_incomes', <String, Object?>{
        'month_key': '2026-11',
        'base_income_cents': 100000,
      });
      await db.insert('category_budgets', <String, Object?>{
        'month_key': '2026-11',
        'category_id': 1,
        'limit_cents': 50000,
      });
      await db.insert('transactions', <String, Object?>{
        'type': 'expense',
        'amount_cents': 1200,
        'category_id': 1,
        'date_iso': '2026-11-29',
        'month_key': '2026-11',
        'created_at_ms': 1000,
      });

      final AppSettings reset = await service.clearAllData();
      expect(reset, const AppSettings());

      expect(await db.query('transactions'), isEmpty);
      expect(await db.query('category_budgets'), isEmpty);
      expect(await db.query('month_incomes'), isEmpty);
      expect(await db.query('app_settings'), isEmpty);
      final List<Map<String, Object?>> cats = await db.query('categories');
      expect(cats.length, 9);
    });
  });
}
