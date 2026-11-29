import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/widgets/month_switcher_bar.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('MonthSwitcherBar', () {
    testWidgets('displays month label and fires previous/next callbacks on tap', (
      WidgetTester tester,
    ) async {
      int prevCount = 0;
      int nextCount = 0;
      int tapMonthCount = 0;

      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: MonthSwitcherBar(
              monthKey: '2026-11',
              monthStartDay: 1,
              onPrevious: () => prevCount++,
              onNext: () => nextCount++,
              onTapMonth: () => tapMonthCount++,
            ),
          ),
        ),
      );

      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('1 Nov – 30 Nov'), findsNothing);

      await tester.tap(find.byKey(const Key('month_prev_button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('month_next_button')));
      await tester.pump();
      await tester.tap(find.text('November 2026'));
      await tester.pump();

      expect(prevCount, 1);
      expect(nextCount, 1);
      expect(tapMonthCount, 1);
    });

    testWidgets('shows cycle range subtitle when monthStartDay > 1 and responds to swipe', (
      WidgetTester tester,
    ) async {
      int prevCount = 0;
      int nextCount = 0;

      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: MonthSwitcherBar(
              monthKey: '2026-11',
              monthStartDay: 5,
              onPrevious: () => prevCount++,
              onNext: () => nextCount++,
            ),
          ),
        ),
      );

      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('5 Nov – 4 Dec'), findsOneWidget);

      await tester.fling(
        find.byType(MonthSwitcherBar),
        const Offset(300, 0),
        1000,
      );
      await tester.pump();
      expect(prevCount, 1);

      await tester.fling(
        find.byType(MonthSwitcherBar),
        const Offset(-300, 0),
        1000,
      );
      await tester.pump();
      expect(nextCount, 1);
    });
  });
}
