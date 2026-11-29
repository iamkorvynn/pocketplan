import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/screens/home_shell.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('HomeShell', () {
    testWidgets('switches across all 5 NavigationBar tabs cleanly', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(HomeShell(controller: c)),
      );
      await tester.pump();

      expect(find.text('PocketPlan'), findsOneWidget);

      await tester.tap(find.text('Transactions').last);
      await tester.pump();
      expect(find.text('No transactions in November 2026'), findsOneWidget);

      await tester.tap(find.text('Categories').last);
      await tester.pump();
      expect(find.text('No spending in November 2026'), findsOneWidget);

      await tester.tap(find.text('Stats').last);
      await tester.pump();
      expect(find.text('Stats & History'), findsOneWidget);

      await tester.tap(find.text('Settings').last);
      await tester.pump();
      expect(find.text('Daily spending reminder'), findsOneWidget);

      await tester.tap(find.text('Dashboard').last);
      await tester.pump();
      expect(find.text('PocketPlan'), findsOneWidget);
    });
  });
}
