import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/metric_stat_card.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('MetricStatCard displays label, value, and optional subtitle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestApp(
        const Scaffold(
          body: MetricStatCard(
            icon: Icons.savings_outlined,
            label: 'Savings rate',
            value: '32%',
            subtitle: 'This month',
          ),
        ),
      ),
    );

    expect(find.text('Savings rate'), findsOneWidget);
    expect(find.text('32%'), findsOneWidget);
    expect(find.text('This month'), findsOneWidget);
  });
}
