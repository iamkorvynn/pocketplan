import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/empty_state_card.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('EmptyStateCard variants', () {
    testWidgets('hides action button when actionLabel or onAction is omitted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: EmptyStateCard(
              icon: Icons.info_outline,
              title: 'Nothing here',
              subtitle: 'Subtitle text',
            ),
          ),
        ),
      );
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('renders long wrapped title and subtitle cleanly in dark mode', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          Scaffold(
            body: EmptyStateCard(
              icon: Icons.pie_chart_outline_rounded,
              title: 'No spending or limits configured for this cycle yet',
              subtitle:
                  'Set category limits or add an expense transaction to begin tracking.',
              actionLabel: 'Configure',
              onAction: () {},
            ),
          ),
        ),
      );
      expect(find.text('Configure'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
