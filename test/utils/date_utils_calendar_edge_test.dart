import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/date_utils.dart';

void main() {
  group('MonthDateUtils calendar edge cases', () {
    for (int month = 1; month <= 12; month++) {
      test('toCalendarMonthKey pads month $month to two digits', () {
        final String expected = '2026-${month.toString().padLeft(2, '0')}';
        expect(
          MonthDateUtils.toCalendarMonthKey(DateTime(2026, month, 15)),
          expected,
        );
      });
    }

    test('previousMonthKey and nextMonthKey across 24 consecutive months', () {
      String key = '2025-01';
      for (int i = 0; i < 24; i++) {
        final String next = MonthDateUtils.nextMonthKey(key);
        expect(MonthDateUtils.previousMonthKey(next), key);
        key = next;
      }
      expect(key, '2027-01');
    });

    test('lastNMonthKeys handles 1, 6, 12, and negative counts', () {
      expect(
        MonthDateUtils.lastNMonthKeys('2026-01', 1),
        <String>['2026-01'],
      );
      expect(
        MonthDateUtils.lastNMonthKeys('2026-02', 3),
        <String>['2025-12', '2026-01', '2026-02'],
      );
      expect(MonthDateUtils.lastNMonthKeys('2026-02', 12).length, 12);
      expect(MonthDateUtils.lastNMonthKeys('2026-02', -5), isEmpty);
    });

    test('isSameCalendarDay compares year, month, day ignoring time of day', () {
      expect(
        MonthDateUtils.isSameCalendarDay(
          DateTime(2026, 11, 29, 0, 1),
          DateTime(2026, 11, 29, 23, 59),
        ),
        isTrue,
      );
      expect(
        MonthDateUtils.isSameCalendarDay(
          DateTime(2026, 11, 29),
          DateTime(2026, 11, 30),
        ),
        isFalse,
      );
    });
  });
}
