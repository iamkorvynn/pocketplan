import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/widgets/category_budget_progress_tile.dart';

import '../helpers/test_app_harness.dart';

void main() {
  const BudgetCategory food = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );

  group('CategoryBudgetProgressTile edge cases', () {
    testWidgets('shows zero spending against limit without warning or over badge', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: CategoryBudgetProgressTile(
              currencySymbol: '₹',
              status: const CategorySpendStatus(
                category: food,
                spentCents: 0,
                limitCents: 50000,
                transactionCount: 0,
              ),
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('₹0.00 / ₹500.00'), findsOneWidget);
      expect(find.text('Over budget'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Food'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('handles exact 100% limit without Over budget badge', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: CategoryBudgetProgressTile(
              currencySymbol: r'$',
              status: CategorySpendStatus(
                category: food,
                spentCents: 10000,
                limitCents: 10000,
                transactionCount: 1,
              ),
            ),
          ),
        ),
      );

      expect(find.text(r'$100.00 / $100.00'), findsOneWidget);
      expect(find.text('Over budget'), findsNothing);
    });
  });
}
