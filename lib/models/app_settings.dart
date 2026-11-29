import 'package:material_ui/material_ui.dart';

/// User-configurable application preferences stored locally.
class AppSettings {
  const AppSettings({
    this.currencySymbol = '₹',
    this.monthStartDay = 1,
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.themeMode = ThemeMode.system,
  });

  /// Display currency symbol (e.g., `₹`, `$`, `€`, `£`).
  final String currencySymbol;

  /// Day of month when a budget cycle starts (`1..28`).
  final int monthStartDay;

  /// Whether the daily local reminder notification is enabled (off by default).
  final bool reminderEnabled;

  /// Hour of the daily reminder in 24-hour format (`0..23`).
  final int reminderHour;

  /// Minute of the daily reminder (`0..59`).
  final int reminderMinute;

  /// Preferred light/dark/system theme mode.
  final ThemeMode themeMode;

  /// Common currency presets offered in Settings.
  static const List<({String symbol, String name})> currencyPresets =
      <({String symbol, String name})>[
    (symbol: '₹', name: 'Indian Rupee (₹)'),
    (symbol: r'$', name: r'US Dollar ($)'),
    (symbol: '€', name: 'Euro (€)'),
    (symbol: '£', name: 'British Pound (£)'),
    (symbol: '¥', name: 'Japanese Yen (¥)'),
  ];

  /// Returns a [TimeOfDay] representing the reminder time.
  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  /// Formats the reminder time cleanly as `HH:mm`.
  String get formattedReminderTime {
    final String h = reminderHour.toString().padLeft(2, '0');
    final String m = reminderMinute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Serializes preferences to a key-value map for SQLite storage.
  Map<String, String> toKeyValues() => <String, String>{
    'currency_symbol': currencySymbol,
    'month_start_day': monthStartDay.toString(),
    'reminder_enabled': reminderEnabled ? '1' : '0',
    'reminder_hour': reminderHour.toString(),
    'reminder_minute': reminderMinute.toString(),
    'theme_mode': themeMode.name,
  };

  /// Reconstructs [AppSettings] from persisted key-value pairs with safe defaults.
  factory AppSettings.fromKeyValues(Map<String, String> values) {
    final String rawSymbol = (values['currency_symbol'] ?? '').trim();
    final int? parsedStart = int.tryParse(values['month_start_day'] ?? '');
    final int? parsedHour = int.tryParse(values['reminder_hour'] ?? '');
    final int? parsedMinute = int.tryParse(values['reminder_minute'] ?? '');
    final String? rawTheme = values['theme_mode'];

    return AppSettings(
      currencySymbol: rawSymbol.isEmpty ? '₹' : rawSymbol,
      monthStartDay: (parsedStart ?? 1).clamp(1, 28),
      reminderEnabled: values['reminder_enabled'] == '1',
      reminderHour: (parsedHour ?? 20).clamp(0, 23),
      reminderMinute: (parsedMinute ?? 0).clamp(0, 59),
      themeMode: ThemeMode.values.firstWhere(
        (ThemeMode mode) => mode.name == rawTheme,
        orElse: () => ThemeMode.system,
      ),
    );
  }

  /// Returns a modified copy of these settings.
  AppSettings copyWith({
    String? currencySymbol,
    int? monthStartDay,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    ThemeMode? themeMode,
  }) => AppSettings(
    currencySymbol: currencySymbol ?? this.currencySymbol,
    monthStartDay: (monthStartDay ?? this.monthStartDay).clamp(1, 28),
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: (reminderHour ?? this.reminderHour).clamp(0, 23),
    reminderMinute: (reminderMinute ?? this.reminderMinute).clamp(0, 59),
    themeMode: themeMode ?? this.themeMode,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          currencySymbol == other.currencySymbol &&
          monthStartDay == other.monthStartDay &&
          reminderEnabled == other.reminderEnabled &&
          reminderHour == other.reminderHour &&
          reminderMinute == other.reminderMinute &&
          themeMode == other.themeMode;

  @override
  int get hashCode => Object.hash(
    currencySymbol,
    monthStartDay,
    reminderEnabled,
    reminderHour,
    reminderMinute,
    themeMode,
  );
}
