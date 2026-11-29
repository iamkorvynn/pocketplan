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
  });
}
