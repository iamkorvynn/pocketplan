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

  group('MonthDateUtils custom monthStartDay cycles', () {
    test('monthKeyForDate assigns day < startDay to previous month', () {
      expect(
        MonthDateUtils.monthKeyForDate(DateTime(2026, 11, 4), monthStartDay: 5),
        '2026-10',
      );
      expect(
        MonthDateUtils.monthKeyForDate(DateTime(2026, 11, 5), monthStartDay: 5),
        '2026-11',
      );
      expect(
        MonthDateUtils.monthKeyForDate(DateTime(2026, 1, 2), monthStartDay: 10),
        '2025-12',
      );
    });

    test('cycleRangeForMonth handles default, leap year, and custom startDay', () {
      final ({DateTime start, DateTime end}) nov =
          MonthDateUtils.cycleRangeForMonth('2026-11');
      expect(nov.start, DateTime(2026, 11, 1));
      expect(nov.end, DateTime(2026, 11, 30));

      final ({DateTime start, DateTime end}) febLeap =
          MonthDateUtils.cycleRangeForMonth('2024-02');
      expect(febLeap.start, DateTime(2024, 2, 1));
      expect(febLeap.end, DateTime(2024, 2, 29));

      final ({DateTime start, DateTime end}) custom =
          MonthDateUtils.cycleRangeForMonth('2026-11', monthStartDay: 5);
      expect(custom.start, DateTime(2026, 11, 5));
      expect(custom.end, DateTime(2026, 12, 4));
      expect(
        MonthDateUtils.formatCycleRange('2026-11', monthStartDay: 5),
        '5 Nov – 4 Dec',
      );
    });

    test('elapsedDaysInCycle handles past, active, and future cycles', () {
      expect(
        MonthDateUtils.elapsedDaysInCycle(
          '2026-11',
          now: DateTime(2026, 10, 31),
        ),
        0,
      );
      expect(
        MonthDateUtils.elapsedDaysInCycle(
          '2026-11',
          now: DateTime(2026, 11, 15),
        ),
        15,
      );
      expect(
        MonthDateUtils.elapsedDaysInCycle(
          '2026-11',
          now: DateTime(2026, 12, 10),
        ),
        30,
      );
      expect(
        MonthDateUtils.elapsedDaysInCycle(
          '2026-11',
          monthStartDay: 5,
          now: DateTime(2026, 11, 10),
        ),
        6,
      );
    });
  });
}
