import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/widgets/category_breakdown_bar.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('CategoryBreakdownBar displays share percentage, amount, and handles tap', (
    WidgetTester tester,
  ) async {
    bool tapped = false;
    const BudgetCategory food = BudgetCategory(
      id: 1,
      name: 'Food',
      colorValue: 0xFF0D9488,
      iconCodePoint: 0xe532,
    );

    await tester.pumpWidget(
      wrapWithTestApp(
        Scaffold(
          body: CategoryBreakdownBar(
            status: const CategorySpendStatus(
              category: food,
              spentCents: 25000,
              limitCents: null,
              transactionCount: 3,
            ),
            totalSpentCents: 100000,
            currencySymbol: r'$',
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Food'), findsOneWidget);
    expect(find.text('3 entries • 25% of total'), findsOneWidget);
    expect(find.text(r'$250.00'), findsOneWidget);

    await tester.tap(find.text('Food'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
