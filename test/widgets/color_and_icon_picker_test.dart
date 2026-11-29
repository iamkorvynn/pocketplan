import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/theme/app_colors.dart';
import 'package:pocketplan/widgets/color_and_icon_picker.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('ColorAndIconPicker invokes callbacks when swatch or icon is tapped', (
    WidgetTester tester,
  ) async {
    int colorValue = AppColors.categorySwatches.first.toARGB32();
    int iconCodePoint = CategoryIcons.choices.first.codePoint;

    await tester.pumpWidget(
      wrapWithTestApp(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => Scaffold(
            body: SingleChildScrollView(
              child: ColorAndIconPicker(
                selectedColorValue: colorValue,
                selectedIconCodePoint: iconCodePoint,
                onColorChanged: (int c) => setState(() => colorValue = c),
                onIconChanged: (int i) => setState(() => iconCodePoint = i),
              ),
            ),
          ),
        ),
      ),
    );

    final int secondColor = AppColors.categorySwatches[1].toARGB32();
    final int secondIcon = CategoryIcons.choices[1].codePoint;

    await tester.tap(find.byKey(Key('color_swatch_$secondColor')));
    await tester.pump();
    await tester.tap(find.byKey(Key('icon_choice_$secondIcon')));
    await tester.pump();

    expect(colorValue, secondColor);
    expect(iconCodePoint, secondIcon);
  });
}
