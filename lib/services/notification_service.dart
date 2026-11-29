import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Abstraction over local daily reminder scheduling for testability.
abstract interface class ReminderScheduler {
  /// Initializes the underlying notification plugin/timezone state.
  Future<void> initialize();

  /// Requests notification permission if the platform requires it.
  Future<bool> requestPermission();

  /// Schedules a daily reminder at [hour]:[minute] local time.
  Future<void> scheduleDailyReminder({required int hour, required int minute});

  /// Cancels any active daily reminder.
  Future<void> cancelDailyReminder();
}

/// Production local notification scheduler backed by `flutter_local_notifications`.
class LocalNotificationService implements ReminderScheduler {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int dailyReminderNotificationId = 1001;
  static const String channelId = 'pocketplan_daily_reminder';
  static const String channelName = 'Daily Spending Reminder';
  static const String channelDescription =
      'Daily reminder to log today\'s spending in PocketPlan.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );
    const LinuxInitializationSettings linuxSettings =
        LinuxInitializationSettings(defaultActionName: 'Open PocketPlan');
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
    );
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    if (kIsWeb) {
      return false;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final bool? granted =
          await androidPlugin?.requestNotificationsPermission();
      return granted ?? true;
    }
    return true;
  }

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await initialize();
    final tz.TZDateTime scheduledAt = computeNextDailyInstance(
      hour: hour,
      minute: minute,
    );

    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      dailyReminderNotificationId,
      'Log today\'s spending',
      'Take a moment to add today\'s expenses in PocketPlan.',
      scheduledAt,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancelDailyReminder() async {
    await initialize();
    await _plugin.cancel(dailyReminderNotificationId);
  }

  /// Computes the next local [tz.TZDateTime] at [hour]:[minute].
  ///
  /// If that wall-clock time has already passed relative to [now], schedules
  /// for the following calendar day.
  static tz.TZDateTime computeNextDailyInstance({
    required int hour,
    required int minute,
    DateTime? now,
    tz.Location? location,
  }) {
    final tz.Location loc = location ?? tz.local;
    final DateTime ref = now ?? DateTime.now();
    tz.TZDateTime candidate = tz.TZDateTime(
      loc,
      ref.year,
      ref.month,
      ref.day,
      hour.clamp(0, 23),
      minute.clamp(0, 59),
    );
    final tz.TZDateTime refTz = tz.TZDateTime(
      loc,
      ref.year,
      ref.month,
      ref.day,
      ref.hour,
      ref.minute,
      ref.second,
    );
    if (!candidate.isAfter(refTz)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }
}

/// No-op scheduler used when platform notifications are disabled or mocked.
class NoOpReminderScheduler implements ReminderScheduler {
  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {}
}
