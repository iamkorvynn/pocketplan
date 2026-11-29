import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/month_progress_ring.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('MonthProgressRing', () {
    testWidgets('renders placeholder when budget is zero', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: MonthProgressRing(spentCents: 0, budgetCents: 0),
          ),
        ),
      );

      expect(find.text('—'), findsOneWidget);
      expect(find.text('no budget'), findsOneWidget);
    });

    testWidgets('renders 50%, 85%, and over-budget 120% percentages', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: Column(
              children: <Widget>[
                MonthProgressRing(spentCents: 5000, budgetCents: 10000),
                MonthProgressRing(spentCents: 8500, budgetCents: 10000),
                MonthProgressRing(spentCents: 12000, budgetCents: 10000),
              ],
            ),
          ),
        ),
      );

      expect(find.text('50%'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('120%'), findsOneWidget);
      expect(find.text('used'), findsNWidgets(3));
    });
  });
}
