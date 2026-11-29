import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:pocketplan/services/notification_service.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';
import 'package:pocketplan/theme/app_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Test double recording reminder scheduling calls without platform channels.
class FakeReminderScheduler implements ReminderScheduler {
  bool initialized = false;
  bool permissionGranted = true;
  int scheduleCallCount = 0;
  int cancelCallCount = 0;
  int? lastHour;
  int? lastMinute;

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    scheduleCallCount++;
    lastHour = hour;
    lastMinute = minute;
  }

  @override
  Future<void> cancelDailyReminder() async {
    cancelCallCount++;
  }
}

/// Creates a fresh in-memory [PocketPlanController] initialized for tests.
Future<({
  PocketPlanController controller,
  FakeReminderScheduler scheduler,
  DatabaseHelper dbHelper,
})> createTestController({DateTime? now}) async {
  sqfliteFfiInit();
  final DatabaseHelper dbHelper = DatabaseHelper(
    factory: databaseFactoryFfi,
    overridePath: inMemoryDatabasePath,
  );
  final FakeReminderScheduler scheduler = FakeReminderScheduler();
  final PocketPlanController controller = PocketPlanController(
    dbHelper: dbHelper,
    reminderScheduler: scheduler,
    nowProvider: () => now ?? DateTime(2026, 11, 29, 10, 0),
  );
  await controller.initialize();
  return (controller: controller, scheduler: scheduler, dbHelper: dbHelper);
}

/// Creates and disposes a [PocketPlanController] safely inside `testWidgets`'
/// `tester.runAsync` so `sqflite_common_ffi` isolate I/O never deadlocks `FakeAsync`.
Future<({
  PocketPlanController controller,
  FakeReminderScheduler scheduler,
  DatabaseHelper dbHelper,
})> createWidgetTestController(
  WidgetTester tester, {
  DateTime? now,
}) async {
  final env = await tester.runAsync(() => createTestController(now: now));
  addTearDown(() async {
    await tester.runAsync(() => env!.controller.disposeDatabase());
  });
  return env!;
}

/// Pumps frames while letting real async SQLite FFI microtasks advance.
Future<void> pumpRealAsync(
  WidgetTester tester, {
  bool Function()? until,
  int cycles = 15,
  int maxCycles = 80,
}) async {
  if (until != null) {
    for (int i = 0; i < maxCycles; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump();
      if (until()) {
        return;
      }
    }
    return;
  }
  for (int i = 0; i < cycles; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump();
  }
}

/// Wraps [child] in a PocketPlan-themed [MaterialApp] for widget tests.
Widget wrapWithTestApp(Widget child, {ThemeMode themeMode = ThemeMode.light}) {
  return MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: themeMode,
    home: child,
  );
}
