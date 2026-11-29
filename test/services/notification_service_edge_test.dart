import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/services/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz_data.initializeTimeZones();

  group('LocalNotificationService edge scheduling', () {
    test('handles midnight 00:00 and late night 23:59 boundaries', () {
      final tz.TZDateTime midnight =
          LocalNotificationService.computeNextDailyInstance(
        hour: 0,
        minute: 0,
        now: DateTime(2026, 11, 29, 0, 1),
        location: tz.UTC,
      );
      expect(midnight.day, 30);
      expect(midnight.hour, 0);
      expect(midnight.minute, 0);

      final tz.TZDateTime lateNight =
          LocalNotificationService.computeNextDailyInstance(
        hour: 23,
        minute: 59,
        now: DateTime(2026, 11, 29, 23, 58),
        location: tz.UTC,
      );
      expect(lateNight.day, 29);
      expect(lateNight.hour, 23);
      expect(lateNight.minute, 59);
    });

    test('rolls over Dec 31 to Jan 1 next year', () {
      final tz.TZDateTime nextYear =
          LocalNotificationService.computeNextDailyInstance(
        hour: 9,
        minute: 0,
        now: DateTime(2026, 12, 31, 10, 0),
        location: tz.UTC,
      );
      expect(nextYear.year, 2027);
      expect(nextYear.month, 1);
      expect(nextYear.day, 1);
    });

    test('handles leap-day Feb 29 and non-leap Feb 28 rollover', () {
      final tz.TZDateTime leapDay =
          LocalNotificationService.computeNextDailyInstance(
        hour: 8,
        minute: 0,
        now: DateTime(2024, 2, 28, 20, 0),
        location: tz.UTC,
      );
      expect(leapDay.month, 2);
      expect(leapDay.day, 29);

      final tz.TZDateTime nonLeap =
          LocalNotificationService.computeNextDailyInstance(
        hour: 8,
        minute: 0,
        now: DateTime(2026, 2, 28, 20, 0),
        location: tz.UTC,
      );
      expect(nonLeap.month, 3);
      expect(nonLeap.day, 1);
    });

    test('clamps out-of-range hour and minute inputs', () {
      final tz.TZDateTime clamped =
          LocalNotificationService.computeNextDailyInstance(
        hour: 99,
        minute: 99,
        now: DateTime(2026, 11, 29, 10, 0),
        location: tz.UTC,
      );
      expect(clamped.hour, 23);
      expect(clamped.minute, 59);
    });
  });
}
