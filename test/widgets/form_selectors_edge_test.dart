import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/theme/app_colors.dart';
import 'package:pocketplan/widgets/category_selector.dart';
import 'package:pocketplan/widgets/color_and_icon_picker.dart';
import 'package:pocketplan/widgets/payment_method_selector.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('Form selector widgets edge cases', () {
    for (final PaymentMethod method in PaymentMethod.values) {
      testWidgets('PaymentMethodSelector selects ${method.label}', (
        WidgetTester tester,
      ) async {
        PaymentMethod? selected;
        await tester.pumpWidget(
          wrapWithTestApp(
            Scaffold(
              body: PaymentMethodSelector(
                selected: null,
                onChanged: (PaymentMethod? m) => selected = m,
              ),
            ),
          ),
        );
        await tester.tap(find.text(method.label));
        await tester.pump();
        expect(selected, method);
      });
    }

    testWidgets('CategorySelector ignores unsaved categories with null id', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: CategorySelector(
              categories: const <BudgetCategory>[
                BudgetCategory(
                  id: null,
                  name: 'Unsaved',
                  colorValue: 0xFF000000,
                  iconCodePoint: 0xe148,
                ),
                BudgetCategory(
                  id: 1,
                  name: 'Saved',
                  colorValue: 0xFF0D9488,
                  iconCodePoint: 0xe532,
                ),
              ],
              selectedCategoryId: 1,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Unsaved'), findsNothing);
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('ColorAndIconPicker renders all 12 swatches and 16 icons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: SingleChildScrollView(
              child: ColorAndIconPicker(
                selectedColorValue: AppColors.categorySwatches.first.toARGB32(),
                selectedIconCodePoint: CategoryIcons.choices.first.codePoint,
                onColorChanged: (_) {},
                onIconChanged: (_) {},
              ),
            ),
          ),
        ),
      );

      for (final Color swatch in AppColors.categorySwatches) {
        expect(
          find.byKey(Key('color_swatch_${swatch.toARGB32()}')),
          findsOneWidget,
        );
      }
      for (final IconData icon in CategoryIcons.choices) {
        expect(
          find.byKey(Key('icon_choice_${icon.codePoint}')),
          findsOneWidget,
        );
      }
    });
  });
}
