import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/services/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz_data.initializeTimeZones();

  group('LocalNotificationService.computeNextDailyInstance', () {
    test('schedules today when target time is still in the future', () {
      final tz.TZDateTime next = LocalNotificationService.computeNextDailyInstance(
        hour: 20,
        minute: 30,
        now: DateTime(2026, 11, 29, 14, 0),
        location: tz.UTC,
      );
      expect(next.year, 2026);
      expect(next.month, 11);
      expect(next.day, 29);
      expect(next.hour, 20);
      expect(next.minute, 30);
    });

    test('schedules tomorrow when target time has already passed or matches now', () {
      final tz.TZDateTime past = LocalNotificationService.computeNextDailyInstance(
        hour: 9,
        minute: 0,
        now: DateTime(2026, 11, 29, 14, 0),
        location: tz.UTC,
      );
      expect(past.day, 30);
      expect(past.hour, 9);

      final tz.TZDateTime exact = LocalNotificationService.computeNextDailyInstance(
        hour: 14,
        minute: 0,
        now: DateTime(2026, 11, 29, 14, 0),
        location: tz.UTC,
      );
      expect(exact.day, 30);
    });

    test('rolls over month boundary cleanly', () {
      final tz.TZDateTime next = LocalNotificationService.computeNextDailyInstance(
        hour: 8,
        minute: 15,
        now: DateTime(2026, 11, 30, 22, 0),
        location: tz.UTC,
      );
      expect(next.month, 12);
      expect(next.day, 1);
      expect(next.hour, 8);
      expect(next.minute, 15);
    });
  });

  group('NoOpReminderScheduler', () {
    test('completes all operations without error', () async {
      final NoOpReminderScheduler scheduler = NoOpReminderScheduler();
      await scheduler.initialize();
      expect(await scheduler.requestPermission(), isTrue);
      await scheduler.scheduleDailyReminder(hour: 20, minute: 0);
      await scheduler.cancelDailyReminder();
    });
  });
}
