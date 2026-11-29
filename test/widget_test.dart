import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/main.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import 'helpers/test_app_harness.dart';

void main() {
  testWidgets('PocketPlanApp boots cleanly into empty Dashboard', (
    WidgetTester tester,
  ) async {
    final env = await createWidgetTestController(tester);
    final PocketPlanController c = env.controller;

    await tester.pumpWidget(PocketPlanApp(controller: c));
    await tester.pump();

    expect(find.text('PocketPlan'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('No monthly budget set yet'), findsOneWidget);
  });
}
