import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/widgets/six_month_trend_chart.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('SixMonthTrendChart edge cases', () {
    testWidgets('handles empty points list without crashing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SixMonthTrendChart(
              points: <MonthlyTrendPoint>[],
              selectedMonthKey: '2026-11',
              currencySymbol: '₹',
            ),
          ),
        ),
      );
      expect(find.text('6-Month Spending Trend'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders all-zero 6-month series cleanly', (
      WidgetTester tester,
    ) async {
      const List<MonthlyTrendPoint> zeros = <MonthlyTrendPoint>[
        MonthlyTrendPoint(monthKey: '2026-06', spentCents: 0, incomeCents: 0),
        MonthlyTrendPoint(monthKey: '2026-07', spentCents: 0, incomeCents: 0),
        MonthlyTrendPoint(monthKey: '2026-08', spentCents: 0, incomeCents: 0),
        MonthlyTrendPoint(monthKey: '2026-09', spentCents: 0, incomeCents: 0),
        MonthlyTrendPoint(monthKey: '2026-10', spentCents: 0, incomeCents: 0),
        MonthlyTrendPoint(monthKey: '2026-11', spentCents: 0, incomeCents: 0),
      ];
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SixMonthTrendChart(
              points: zeros,
              selectedMonthKey: '2026-11',
              currencySymbol: r'$',
            ),
          ),
        ),
      );
      expect(find.text('0'), findsNWidgets(6));
    });

    testWidgets('formats million-scale compact totals cleanly', (
      WidgetTester tester,
    ) async {
      const List<MonthlyTrendPoint> large = <MonthlyTrendPoint>[
        MonthlyTrendPoint(
          monthKey: '2026-11',
          spentCents: 150000000,
          incomeCents: 0,
        ),
      ];
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SixMonthTrendChart(
              points: large,
              selectedMonthKey: '2026-11',
              currencySymbol: '₹',
            ),
          ),
        ),
      );
      expect(find.text('₹1.5M'), findsOneWidget);
    });

    testWidgets('renders budgetLimitCents pill, summary totals, and over-budget legend', (
      WidgetTester tester,
    ) async {
      const List<MonthlyTrendPoint> points = <MonthlyTrendPoint>[
        MonthlyTrendPoint(monthKey: '2026-10', spentCents: 180000, incomeCents: 0),
        MonthlyTrendPoint(monthKey: '2026-11', spentCents: 220000, incomeCents: 0),
      ];
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SixMonthTrendChart(
              points: points,
              selectedMonthKey: '2026-11',
              currencySymbol: r'$',
              budgetLimitCents: 200000,
            ),
          ),
        ),
      );

      expect(find.text(r'$4,000.00 total'), findsOneWidget);
      expect(find.text(r'avg $2,000.00/mo'), findsOneWidget);
      expect(find.text(r'Limit $2K'), findsOneWidget);
      expect(find.text('Within budget'), findsOneWidget);
      expect(find.text('Over budget'), findsOneWidget);
    });
  });
}
