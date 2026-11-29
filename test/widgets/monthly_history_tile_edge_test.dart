import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/widgets/monthly_history_tile.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('MonthlyHistoryTile edge cases', () {
    testWidgets('hides Viewing badge when not selected and shows negative saved', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: MonthlyHistoryTile(
              entry: MonthlyHistoryEntry(
                monthKey: '2026-10',
                incomeCents: 50000,
                spentCents: 80000,
              ),
              currencySymbol: r'$',
              isSelected: false,
            ),
          ),
        ),
      );

      expect(find.text('October 2026'), findsOneWidget);
      expect(find.text('Viewing'), findsNothing);
      expect(find.text(r'$500.00'), findsOneWidget);
      expect(find.text(r'$800.00'), findsOneWidget);
      expect(find.text(r'-$300.00'), findsOneWidget);
    });

    testWidgets('renders zero savings cleanly', (WidgetTester tester) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: MonthlyHistoryTile(
              entry: MonthlyHistoryEntry(
                monthKey: '2026-09',
                incomeCents: 10000,
                spentCents: 10000,
              ),
              currencySymbol: '₹',
            ),
          ),
        ),
      );

      expect(find.text('₹100.00'), findsNWidgets(2));
      expect(find.text('₹0.00'), findsOneWidget);
    });
  });
}
