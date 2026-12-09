import 'package:material_ui/material_ui.dart';

/// Tinted circular or rounded-square icon badge for categories and transactions.
class CategoryIconBadge extends StatelessWidget {
  const CategoryIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
    this.iconSize = 20,
    this.isCircle = false,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(isCircle ? size / 2 : size * 0.3),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}
