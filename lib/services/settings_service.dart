import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import 'database_helper.dart';

/// Persists application preferences and handles full local data reset.
class SettingsService {
  SettingsService(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Loads persisted [AppSettings], returning defaults if not yet saved.
  Future<AppSettings> loadSettings() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query('app_settings');
    if (rows.isEmpty) {
      return const AppSettings();
    }
    final Map<String, String> values = <String, String>{
      for (final Map<String, Object?> row in rows)
        row['key'] as String: row['value'] as String,
    };
    return AppSettings.fromKeyValues(values);
  }

  /// Persists all [settings] fields atomically.
  Future<void> saveSettings(AppSettings settings) async {
    final Database db = await _dbHelper.database;
    final Map<String, String> pairs = settings.toKeyValues();
    await db.transaction<void>((Transaction txn) async {
      for (final MapEntry<String, String> entry in pairs.entries) {
        await txn.insert(
          'app_settings',
          <String, Object?>{
            'key': entry.key,
            'value': entry.value,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  /// Wipes all transactions, monthly incomes, category budgets, custom
  /// categories, and settings, then restores the 9 default categories.
  Future<AppSettings> clearAllData() async {
    final Database db = await _dbHelper.database;
    await db.transaction<void>((Transaction txn) async {
      await txn.delete('transactions');
      await txn.delete('category_budgets');
      await txn.delete('month_incomes');
      await txn.delete('categories');
      await txn.delete('app_settings');
      await DatabaseHelper.seedDefaultCategoriesIfEmpty(txn);
    });
    return const AppSettings();
  }
}
