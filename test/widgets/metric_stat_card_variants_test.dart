import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/metric_stat_card.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('MetricStatCard variants', () {
    testWidgets('renders without subtitle and respects custom accent color', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: MetricStatCard(
              icon: Icons.today_outlined,
              label: 'Avg daily spend',
              value: r'$45.20',
              accentColor: Colors.teal,
            ),
          ),
        ),
      );

      expect(find.text('Avg daily spend'), findsOneWidget);
      expect(find.text(r'$45.20'), findsOneWidget);
      final Icon icon = tester.widget(find.byIcon(Icons.today_outlined));
      expect(icon.color, Colors.teal);
    });

    testWidgets('scales down large value text cleanly via FittedBox', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SizedBox(
              width: 140,
              child: MetricStatCard(
                icon: Icons.trending_up,
                label: 'Biggest expense',
                value: r'$999,999,999.99',
              ),
            ),
          ),
        ),
      );

      expect(find.text(r'$999,999,999.99'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
