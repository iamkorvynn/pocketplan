import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/date_utils.dart';

void main() {
  group('MonthDateUtils custom monthStartDay edge cases', () {
    for (final int startDay in <int>[1, 5, 10, 15, 25, 28]) {
      test('cycleRangeForMonth start/end are contiguous for startDay=$startDay', () {
        final ({DateTime start, DateTime end}) feb =
            MonthDateUtils.cycleRangeForMonth('2026-02', monthStartDay: startDay);
        final ({DateTime start, DateTime end}) mar =
            MonthDateUtils.cycleRangeForMonth('2026-03', monthStartDay: startDay);
        expect(feb.end.add(const Duration(days: 1)), mar.start);
        expect(
          MonthDateUtils.totalDaysInCycle('2026-02', monthStartDay: startDay),
          feb.end.difference(feb.start).inDays + 1,
        );
      });
    }

    test('leap year Feb 29 vs non-leap year Feb 28 day counts', () {
      expect(MonthDateUtils.totalDaysInCycle('2024-02'), 29);
      expect(MonthDateUtils.totalDaysInCycle('2026-02'), 28);
      expect(MonthDateUtils.totalDaysInCycle('2000-02'), 29);
      expect(MonthDateUtils.totalDaysInCycle('1900-02'), 28);
    });

    test('isCurrentCycle respects custom monthStartDay boundary', () {
      expect(
        MonthDateUtils.isCurrentCycle(
          '2026-10',
          monthStartDay: 10,
          now: DateTime(2026, 11, 9),
        ),
        isTrue,
      );
      expect(
        MonthDateUtils.isCurrentCycle(
          '2026-11',
          monthStartDay: 10,
          now: DateTime(2026, 11, 10),
        ),
        isTrue,
      );
      expect(
        MonthDateUtils.isCurrentCycle(
          '2026-10',
          monthStartDay: 10,
          now: DateTime(2026, 11, 10),
        ),
        isFalse,
      );
    });

    test('clamps monthStartDay below 1 or above 28 safely', () {
      expect(
        MonthDateUtils.cycleRangeForMonth('2026-11', monthStartDay: 0),
        MonthDateUtils.cycleRangeForMonth('2026-11', monthStartDay: 1),
      );
      expect(
        MonthDateUtils.cycleRangeForMonth('2026-11', monthStartDay: 31),
        MonthDateUtils.cycleRangeForMonth('2026-11', monthStartDay: 28),
      );
    });
  });
}
