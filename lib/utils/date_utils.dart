import 'package:intl/intl.dart';

/// Date, `yyyy-MM` month key, and custom month-cycle helpers.
abstract final class MonthDateUtils {
  static final DateFormat _monthKeyFormat = DateFormat('yyyy-MM');
  static final DateFormat _monthLabelFormat = DateFormat('MMMM yyyy');
  static final DateFormat _shortMonthFormat = DateFormat('MMM yy');
  static final DateFormat _isoDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDateFormat = DateFormat('d MMM yyyy');
  static final DateFormat _shortDayFormat = DateFormat('EEE, d MMM');

  /// Formats [date] as a `yyyy-MM` calendar month key.
  static String toCalendarMonthKey(DateTime date) =>
      _monthKeyFormat.format(DateTime(date.year, date.month));

  /// Computes the active `yyyy-MM` month key for [date] given [monthStartDay].
  ///
  /// When [monthStartDay] is `1` (default), returns the calendar `yyyy-MM`.
  /// When [monthStartDay] > 1, dates with `day < monthStartDay` belong to the
  /// previous month's budget cycle.
  static String monthKeyForDate(DateTime date, {int monthStartDay = 1}) {
    final int clampedStart = monthStartDay.clamp(1, 28);
    if (clampedStart == 1 || date.day >= clampedStart) {
      return toCalendarMonthKey(date);
    }
    return previousMonthKey(toCalendarMonthKey(date));
  }

  /// Parses a `yyyy-MM` key into a first-of-month [DateTime].
  static DateTime parseMonthKey(String monthKey) {
    final List<String> parts = monthKey.split('-');
    if (parts.length != 2) {
      throw FormatException('Invalid monthKey: $monthKey');
    }
    final int year = int.parse(parts[0]);
    final int month = int.parse(parts[1]);
    if (month < 1 || month > 12) {
      throw FormatException('Invalid month in monthKey: $monthKey');
    }
    return DateTime(year, month, 1);
  }

  /// Returns the previous `yyyy-MM` month key.
  static String previousMonthKey(String monthKey) {
    final DateTime dt = parseMonthKey(monthKey);
    return toCalendarMonthKey(DateTime(dt.year, dt.month - 1, 1));
  }

  /// Returns the next `yyyy-MM` month key.
  static String nextMonthKey(String monthKey) {
    final DateTime dt = parseMonthKey(monthKey);
    return toCalendarMonthKey(DateTime(dt.year, dt.month + 1, 1));
  }

  /// Returns a list of [count] consecutive month keys ending at [endMonthKey].
  static List<String> lastNMonthKeys(String endMonthKey, int count) {
    if (count <= 0) {
      return const <String>[];
    }
    final List<String> keys = <String>[];
    String current = endMonthKey;
    for (int i = 0; i < count; i++) {
      keys.add(current);
      current = previousMonthKey(current);
    }
    return keys.reversed.toList(growable: false);
  }

  /// Returns the inclusive `(start, end)` date range for [monthKey] and
  /// [monthStartDay] (`1..28`).
  static ({DateTime start, DateTime end}) cycleRangeForMonth(
    String monthKey, {
    int monthStartDay = 1,
  }) {
    final int clampedStart = monthStartDay.clamp(1, 28);
    final DateTime anchor = parseMonthKey(monthKey);
    if (clampedStart == 1) {
      final DateTime start = DateTime(anchor.year, anchor.month, 1);
      final DateTime end = DateTime(anchor.year, anchor.month + 1, 0);
      return (start: start, end: end);
    }
    final DateTime start = DateTime(anchor.year, anchor.month, clampedStart);
    final DateTime nextCycleStart =
        DateTime(anchor.year, anchor.month + 1, clampedStart);
    final DateTime end = nextCycleStart.subtract(const Duration(days: 1));
    return (start: start, end: end);
  }

  /// Formats `yyyy-MM` into `"November 2026"`.
  static String formatMonthLabel(String monthKey) =>
      _monthLabelFormat.format(parseMonthKey(monthKey));

  /// Formats `yyyy-MM` into `"Nov 26"`.
  static String formatShortMonthLabel(String monthKey) =>
      _shortMonthFormat.format(parseMonthKey(monthKey));

  /// Formats a [DateTime] into `yyyy-MM-dd` for SQLite storage.
  static String toIsoDate(DateTime date) =>
      _isoDateFormat.format(DateTime(date.year, date.month, date.day));

  /// Parses an ISO `yyyy-MM-dd` string into a local midnight [DateTime].
  static DateTime parseIsoDate(String raw) {
    final List<String> parts = raw.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid ISO date: $raw');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Formats a [DateTime] as `"29 Nov 2026"`.
  static String formatDisplayDate(DateTime date) =>
      _displayDateFormat.format(date);

  /// Formats a [DateTime] as `"Sun, 29 Nov"`.
  static String formatShortDay(DateTime date) => _shortDayFormat.format(date);

  /// Formats the inclusive cycle range for [monthKey] (e.g., `"5 Nov – 4 Dec"`).
  static String formatCycleRange(
    String monthKey, {
    int monthStartDay = 1,
  }) {
    final ({DateTime start, DateTime end}) range = cycleRangeForMonth(
      monthKey,
      monthStartDay: monthStartDay,
    );
    final DateFormat compact = DateFormat('d MMM');
    return '${compact.format(range.start)} – ${compact.format(range.end)}';
  }

  /// Returns the number of elapsed days in [monthKey]'s cycle relative to [now].
  ///
  /// Returns `0` for future cycles, full cycle length for past cycles, and
  /// `1..totalDays` for the active cycle.
  static int elapsedDaysInCycle(
    String monthKey, {
    int monthStartDay = 1,
    DateTime? now,
  }) {
    final DateTime reference = now ?? DateTime.now();
    final DateTime today = DateTime(
      reference.year,
      reference.month,
      reference.day,
    );
    final ({DateTime start, DateTime end}) range = cycleRangeForMonth(
      monthKey,
      monthStartDay: monthStartDay,
    );
    if (today.isBefore(range.start)) {
      return 0;
    }
    if (today.isAfter(range.end)) {
      return range.end.difference(range.start).inDays + 1;
    }
    return today.difference(range.start).inDays + 1;
  }

  /// Returns the total number of days in [monthKey]'s cycle.
  static int totalDaysInCycle(
    String monthKey, {
    int monthStartDay = 1,
  }) {
    final ({DateTime start, DateTime end}) range = cycleRangeForMonth(
      monthKey,
      monthStartDay: monthStartDay,
    );
    return range.end.difference(range.start).inDays + 1;
  }

  /// Returns `true` if [monthKey] is the active cycle for [now].
  static bool isCurrentCycle(
    String monthKey, {
    int monthStartDay = 1,
    DateTime? now,
  }) {
    final String activeKey = monthKeyForDate(
      now ?? DateTime.now(),
      monthStartDay: monthStartDay,
    );
    return monthKey == activeKey;
  }

  /// Returns `true` if [a] and [b] fall on the same local calendar day.
  static bool isSameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
