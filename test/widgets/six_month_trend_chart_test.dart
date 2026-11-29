import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/widgets/six_month_trend_chart.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('SixMonthTrendChart renders 6 month bars and compact totals', (
    WidgetTester tester,
  ) async {
    const List<MonthlyTrendPoint> points = <MonthlyTrendPoint>[
      MonthlyTrendPoint(monthKey: '2026-06', spentCents: 0, incomeCents: 0),
      MonthlyTrendPoint(monthKey: '2026-07', spentCents: 50000, incomeCents: 0),
      MonthlyTrendPoint(monthKey: '2026-08', spentCents: 120000, incomeCents: 0),
      MonthlyTrendPoint(monthKey: '2026-09', spentCents: 80000, incomeCents: 0),
      MonthlyTrendPoint(monthKey: '2026-10', spentCents: 150000, incomeCents: 0),
      MonthlyTrendPoint(monthKey: '2026-11', spentCents: 90000, incomeCents: 0),
    ];

    await tester.pumpWidget(
      wrapWithTestApp(
        const Scaffold(
          body: SixMonthTrendChart(
            points: points,
            selectedMonthKey: '2026-11',
            currencySymbol: r'$',
          ),
        ),
      ),
    );

    expect(find.text('6-Month Spending Trend'), findsOneWidget);
    expect(find.text('Jun 26'), findsOneWidget);
    expect(find.text('Nov 26'), findsOneWidget);
    expect(find.text(r'$1.5K'), findsOneWidget);
    expect(find.text(r'$900'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });
}
