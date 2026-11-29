import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../theme/app_colors.dart';

/// Color swatch and Material icon selector for creating/editing categories.
class ColorAndIconPicker extends StatelessWidget {
  const ColorAndIconPicker({
    super.key,
    required this.selectedColorValue,
    required this.selectedIconCodePoint,
    required this.onColorChanged,
    required this.onIconChanged,
  });

  final int selectedColorValue;
  final int selectedIconCodePoint;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<int> onIconChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color activeColor = Color(selectedColorValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Color',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AppColors.categorySwatches.map((Color swatch) {
            final int swatchValue = swatch.toARGB32();
            final bool isSelected = swatchValue == selectedColorValue;
            return InkWell(
              key: Key('color_swatch_$swatchValue'),
              customBorder: const CircleBorder(),
              onTap: () => onColorChanged(swatchValue),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: colors.onSurface, width: 2.5)
                      : null,
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : null,
              ),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 16),
        Text(
          'Icon',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CategoryIcons.choices.map((IconData icon) {
            final bool isSelected = icon.codePoint == selectedIconCodePoint;
            return InkWell(
              key: Key('icon_choice_${icon.codePoint}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => onIconChanged(icon.codePoint),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected
                      ? activeColor.withValues(alpha: 0.18)
                      : colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? activeColor : colors.outlineVariant,
                    width: isSelected ? 1.8 : 1,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSelected ? activeColor : colors.onSurfaceVariant,
                ),
              ),
            );
          }).toList(growable: false),
        ),
      ],
    );
  }
}
