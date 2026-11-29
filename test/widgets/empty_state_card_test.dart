import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/empty_state_card.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('EmptyStateCard shows title, subtitle, and triggers CTA', (
    WidgetTester tester,
  ) async {
    bool tapped = false;
    await tester.pumpWidget(
      wrapWithTestApp(
        Scaffold(
          body: EmptyStateCard(
            icon: Icons.receipt_long_outlined,
            title: 'No transactions yet',
            subtitle: 'Add an income or expense to get started.',
            actionLabel: 'Add entry',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No transactions yet'), findsOneWidget);
    expect(find.text('Add an income or expense to get started.'), findsOneWidget);

    await tester.tap(find.text('Add entry'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
