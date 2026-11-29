import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/category_icon_badge.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('CategoryIconBadge renders icon with configured dimensions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestApp(
        const Scaffold(
          body: CategoryIconBadge(
            icon: Icons.restaurant_outlined,
            color: Color(0xFF0D9488),
            size: 44,
            iconSize: 22,
          ),
        ),
      ),
    );

    final Icon iconWidget = tester.widget(find.byIcon(Icons.restaurant_outlined));
    expect(iconWidget.color, const Color(0xFF0D9488));
    expect(iconWidget.size, 22);
  });
}
