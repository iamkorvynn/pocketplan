import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/widgets/category_breakdown_bar.dart';

import '../helpers/test_app_harness.dart';

void main() {
  const BudgetCategory food = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );

  group('CategoryBreakdownBar edge cases', () {
    testWidgets('uses singular "1 entry" label and hides chevron when onTap is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: CategoryBreakdownBar(
              status: CategorySpendStatus(
                category: food,
                spentCents: 5000,
                limitCents: null,
                transactionCount: 1,
              ),
              totalSpentCents: 5000,
              currencySymbol: '₹',
            ),
          ),
        ),
      );

      expect(find.text('1 entry • 100% of total'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('handles zero totalSpentCents without division by zero', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: CategoryBreakdownBar(
              status: CategorySpendStatus(
                category: food,
                spentCents: 0,
                limitCents: null,
                transactionCount: 0,
              ),
              totalSpentCents: 0,
              currencySymbol: r'$',
            ),
          ),
        ),
      );

      expect(find.text('0 entries • 0% of total'), findsOneWidget);
      expect(find.text(r'$0.00'), findsOneWidget);
    });
  });
}
