import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/widgets/payment_method_selector.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('PaymentMethodSelector selects and deselects optional methods', (
    WidgetTester tester,
  ) async {
    PaymentMethod? current;
    await tester.pumpWidget(
      wrapWithTestApp(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => Scaffold(
            body: PaymentMethodSelector(
              selected: current,
              onChanged: (PaymentMethod? next) => setState(() => current = next),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('UPI'));
    await tester.pump();
    expect(current, PaymentMethod.upi);

    await tester.tap(find.text('UPI'));
    await tester.pump();
    expect(current, isNull);
  });
}
