import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/date_utils.dart';

void main() {
  group('MonthDateUtils calendar keys and navigation', () {
    test('toCalendarMonthKey formats yyyy-MM', () {
      expect(
        MonthDateUtils.toCalendarMonthKey(DateTime(2026, 11, 29)),
        '2026-11',
      );
      expect(
        MonthDateUtils.toCalendarMonthKey(DateTime(2026, 1, 1)),
        '2026-01',
      );
    });

    test('previousMonthKey and nextMonthKey roll over year boundaries', () {
      expect(MonthDateUtils.previousMonthKey('2026-01'), '2025-12');
      expect(MonthDateUtils.nextMonthKey('2025-12'), '2026-01');
      expect(MonthDateUtils.previousMonthKey('2026-11'), '2026-10');
      expect(MonthDateUtils.nextMonthKey('2026-11'), '2026-12');
    });

    test('lastNMonthKeys returns ordered chronological sequence', () {
      expect(
        MonthDateUtils.lastNMonthKeys('2026-03', 6),
        <String>[
          '2025-10',
          '2025-11',
          '2025-12',
          '2026-01',
          '2026-02',
          '2026-03',
        ],
      );
      expect(MonthDateUtils.lastNMonthKeys('2026-03', 0), isEmpty);
    });

    test('parseMonthKey throws on malformed input', () {
      expect(
        () => MonthDateUtils.parseMonthKey('2026'),
        throwsFormatException,
      );
      expect(
        () => MonthDateUtils.parseMonthKey('2026-13'),
        throwsFormatException,
      );
      expect(
        () => MonthDateUtils.parseMonthKey('2026-00'),
        throwsFormatException,
      );
    });

    test('ISO date round-trips and labels format cleanly', () {
      final DateTime dt = DateTime(2026, 11, 29);
      expect(MonthDateUtils.toIsoDate(dt), '2026-11-29');
      expect(MonthDateUtils.parseIsoDate('2026-11-29'), dt);
      expect(MonthDateUtils.formatMonthLabel('2026-11'), 'November 2026');
      expect(MonthDateUtils.formatShortMonthLabel('2026-11'), 'Nov 26');
      expect(MonthDateUtils.formatDisplayDate(dt), '29 Nov 2026');
    });
  });
}
