import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/utils/date_utils.dart';

void main() {
  group('MonthDateUtils ISO and label round-trips across all 12 months', () {
    const List<String> monthNames = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    for (int m = 1; m <= 12; m++) {
      test('formats and round-trips month $m (${monthNames[m - 1]})', () {
        final DateTime date = DateTime(2026, m, 15);
        final String iso = MonthDateUtils.toIsoDate(date);
        expect(MonthDateUtils.parseIsoDate(iso), date);

        final String key = MonthDateUtils.toCalendarMonthKey(date);
        expect(
          MonthDateUtils.formatMonthLabel(key),
          '${monthNames[m - 1]} 2026',
        );
      });
    }
  });
}
