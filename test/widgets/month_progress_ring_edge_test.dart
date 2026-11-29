import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/month_progress_ring.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('MonthProgressRing edge cases', () {
    final List<({int spent, int budget, String pct})> cases =
        <({int spent, int budget, String pct})>[
      (spent: 0, budget: 10000, pct: '0%'),
      (spent: 100, budget: 10000, pct: '1%'),
      (spent: 7900, budget: 10000, pct: '79%'),
      (spent: 8000, budget: 10000, pct: '80%'),
      (spent: 9900, budget: 10000, pct: '99%'),
      (spent: 10000, budget: 10000, pct: '100%'),
      (spent: 25000, budget: 10000, pct: '250%'),
    ];

    for (final c in cases) {
      testWidgets('renders ${c.pct} for spent=${c.spent}, budget=${c.budget}', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          wrapWithTestApp(
            Scaffold(
              body: MonthProgressRing(
                spentCents: c.spent,
                budgetCents: c.budget,
                size: 96,
                strokeWidth: 8,
              ),
            ),
          ),
        );

        expect(find.text(c.pct), findsOneWidget);
        expect(find.text('used'), findsOneWidget);
      });
    }
  });
}
