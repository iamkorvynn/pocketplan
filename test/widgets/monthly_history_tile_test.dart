import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/widgets/monthly_history_tile.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('MonthlyHistoryTile renders income, spent, saved, and tap callback', (
    WidgetTester tester,
  ) async {
    bool tapped = false;
    await tester.pumpWidget(
      wrapWithTestApp(
        Scaffold(
          body: MonthlyHistoryTile(
            entry: const MonthlyHistoryEntry(
              monthKey: '2026-11',
              incomeCents: 300000,
              spentCents: 120000,
            ),
            currencySymbol: '₹',
            isSelected: true,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Viewing'), findsOneWidget);
    expect(find.text('₹3,000.00'), findsOneWidget);
    expect(find.text('₹1,200.00'), findsOneWidget);
    expect(find.text('₹1,800.00'), findsOneWidget);

    await tester.tap(find.text('November 2026'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
