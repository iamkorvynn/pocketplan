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

  group('CategoryBudgetProgressTile', () {
    testWidgets('shows progress bar and warning badge at 85% and Over budget at 110%', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: Column(
              children: <Widget>[
                CategoryBudgetProgressTile(
                  currencySymbol: r'$',
                  status: CategorySpendStatus(
                    category: food,
                    spentCents: 8500,
                    limitCents: 10000,
                    transactionCount: 2,
                  ),
                ),
                CategoryBudgetProgressTile(
                  currencySymbol: r'$',
                  status: CategorySpendStatus(
                    category: food,
                    spentCents: 11000,
                    limitCents: 10000,
                    transactionCount: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('Over budget'), findsOneWidget);
      expect(find.text(r'$85.00 / $100.00'), findsOneWidget);
      expect(find.text(r'$110.00 / $100.00'), findsOneWidget);
    });

    testWidgets('shows Unlimited with no progress bar when limit is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: CategoryBudgetProgressTile(
              currencySymbol: '₹',
              status: CategorySpendStatus(
                category: food,
                spentCents: 45000,
                limitCents: null,
                transactionCount: 4,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('₹450.00 • Unlimited'), findsOneWidget);
      expect(find.text('Over budget'), findsNothing);
    });
  });
}
