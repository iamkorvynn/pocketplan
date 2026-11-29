import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/screens/category_form_dialog.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CategoryFormDialog edge cases', () {
    testWidgets('rejects empty name and names exceeding 32 characters', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(CategoryFormDialog(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('category_save_button')));
      await tester.pump();
      expect(find.text('Enter a category name'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'A' * 33,
      );
      await tester.tap(find.byKey(const Key('category_save_button')));
      await tester.pump();
      expect(
        find.text('Keep category name under 32 characters'),
        findsOneWidget,
      );
      expect(c.categories.length, 9);
    });

    testWidgets('cancel button dismisses dialog without creating category', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: Builder(
              builder: (BuildContext context) => ElevatedButton(
                onPressed: () {
                  showDialog<bool>(
                    context: context,
                    builder: (_) => CategoryFormDialog(controller: c),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('category_name_field')),
        'Temporary',
      );
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump();

      expect(c.categories.length, 9);
    });
  });
}
