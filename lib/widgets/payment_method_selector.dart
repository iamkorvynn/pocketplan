import 'package:material_ui/material_ui.dart';

import '../models/payment_method.dart';

/// Optional payment method chip selector (tap selected chip again to clear).
class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PaymentMethod? selected;
  final ValueChanged<PaymentMethod?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: PaymentMethod.values.map((PaymentMethod method) {
        final bool isSelected = selected == method;
        return ChoiceChip(
          avatar: Icon(method.icon, size: 16),
          label: Text(method.label),
          selected: isSelected,
          onSelected: (bool next) => onChanged(next ? method : null),
        );
      }).toList(growable: false),
    );
  }
}
