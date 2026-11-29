import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/widgets/category_selector.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('CategorySelector displays categories and updates selected id', (
    WidgetTester tester,
  ) async {
    int selectedId = 1;
    final List<BudgetCategory> categories = <BudgetCategory>[
      BudgetCategory(
        id: 1,
        name: 'Food',
        colorValue: 0xFF0D9488,
        iconCodePoint: Icons.restaurant_outlined.codePoint,
      ),
      BudgetCategory(
        id: 2,
        name: 'Transport',
        colorValue: 0xFF2563EB,
        iconCodePoint: Icons.directions_car_outlined.codePoint,
      ),
    ];

    await tester.pumpWidget(
      wrapWithTestApp(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => Scaffold(
            body: CategorySelector(
              categories: categories,
              selectedCategoryId: selectedId,
              onChanged: (int id) => setState(() => selectedId = id),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);

    await tester.tap(find.text('Transport'));
    await tester.pump();
    expect(selectedId, 2);
  });
}
