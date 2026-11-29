import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('defaults to reminder off, start day 1, and system theme', () {
      const AppSettings defaults = AppSettings();
      expect(defaults.currencySymbol, '₹');
      expect(defaults.monthStartDay, 1);
      expect(defaults.reminderEnabled, isFalse);
      expect(defaults.reminderHour, 20);
      expect(defaults.reminderMinute, 0);
      expect(defaults.formattedReminderTime, '20:00');
      expect(defaults.themeMode, ThemeMode.system);
    });

    test('round-trips via key-value map and clamps out-of-range values', () {
      const AppSettings custom = AppSettings(
        currencySymbol: r'$',
        monthStartDay: 15,
        reminderEnabled: true,
        reminderHour: 9,
        reminderMinute: 5,
        themeMode: ThemeMode.dark,
      );
      expect(AppSettings.fromKeyValues(custom.toKeyValues()), custom);
      expect(custom.formattedReminderTime, '09:05');

      final AppSettings clamped = AppSettings.fromKeyValues(<String, String>{
        'currency_symbol': '',
        'month_start_day': '40',
        'reminder_enabled': '0',
        'reminder_hour': '99',
        'reminder_minute': '-4',
        'theme_mode': 'invalid',
      });
      expect(clamped.currencySymbol, '₹');
      expect(clamped.monthStartDay, 28);
      expect(clamped.reminderHour, 23);
      expect(clamped.reminderMinute, 0);
      expect(clamped.themeMode, ThemeMode.system);
    });
  });
}
