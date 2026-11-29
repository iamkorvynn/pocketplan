import 'package:material_ui/material_ui.dart';

import '../models/category.dart';

/// Selectable chip wrap for picking an expense category in forms.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onChanged,
  });

  final List<BudgetCategory> categories;
  final int? selectedCategoryId;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((BudgetCategory category) {
        final int? id = category.id;
        if (id == null) {
          return const SizedBox.shrink();
        }
        final bool isSelected = selectedCategoryId == id;
        return ChoiceChip(
          avatar: Icon(
            category.icon,
            size: 16,
            color: isSelected ? colors.onSecondaryContainer : category.color,
          ),
          label: Text(category.name),
          selected: isSelected,
          onSelected: (_) => onChanged(id),
        );
      }).toList(growable: false),
    );
  }
}
