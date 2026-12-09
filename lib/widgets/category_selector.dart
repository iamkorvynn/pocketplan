import 'package:material_ui/material_ui.dart';

import '../models/category.dart';

/// Selectable rounded-tile grid for picking an expense category in forms.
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<BudgetCategory> validCategories = categories
        .where((BudgetCategory c) => c.id != null)
        .toList(growable: false);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int crossAxisCount = constraints.maxWidth < 340 ? 3 : 4;
        const double spacing = 8;
        final double tileWidth =
            (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
            crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: validCategories.map((BudgetCategory category) {
            final int id = category.id!;
            final bool isSelected = selectedCategoryId == id;
            final Color bgColor = isSelected
                ? colors.primary
                : colors.surfaceContainerLowest;
            final Color iconColor = isSelected
                ? colors.onPrimary
                : category.color;
            final Color textColor = isSelected
                ? colors.onPrimary
                : colors.onSurfaceVariant;

            return SizedBox(
              width: tileWidth,
              child: Material(
                color: bgColor,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onChanged(id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? colors.primary
                            : colors.outlineVariant.withValues(alpha: 0.55),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(category.icon, size: 22, color: iconColor),
                        const SizedBox(height: 6),
                        Text(
                          category.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            height: 1.15,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(growable: false),
        );
      },
    );
  }
}
