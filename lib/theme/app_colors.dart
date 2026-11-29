import 'package:material_ui/material_ui.dart';

/// Semantic color palette for PocketPlan's money-green and deep-teal Material 3 theme.
abstract final class AppColors {
  /// Primary brand deep teal seed color.
  static const Color seedTeal = Color(0xFF0B6E5C);

  /// Secondary emerald accent for positive income and savings highlights.
  static const Color moneyGreen = Color(0xFF15803D);

  /// Light mode positive income color.
  static const Color incomeLight = Color(0xFF0F766E);

  /// Dark mode positive income color.
  static const Color incomeDark = Color(0xFF4FD1C5);

  /// Light mode expense highlight color.
  static const Color expenseLight = Color(0xFFC2410C);

  /// Dark mode expense highlight color.
  static const Color expenseDark = Color(0xFFFB923C);

  /// Warning color for categories reaching 80% of their budget limit.
  static const Color warningAmber = Color(0xFFD97706);

  /// Dark mode warning amber color.
  static const Color warningAmberDark = Color(0xFFFBBF24);

  /// Critical color for categories reaching 100%+ of their budget limit.
  static const Color dangerRed = Color(0xFFDC2626);

  /// Dark mode critical alert color.
  static const Color dangerRedDark = Color(0xFFF87171);

  /// Calm neutral surface for light theme cards.
  static const Color lightSurface = Color(0xFFF6FAF8);

  /// Calm neutral surface for dark theme scaffolds.
  static const Color darkScaffold = Color(0xFF0D1412);

  /// Elevated card surface for dark theme.
  static const Color darkCard = Color(0xFF15201D);

  /// Curated category color swatches.
  static const List<Color> categorySwatches = <Color>[
    Color(0xFF0D9488), // Teal
    Color(0xFF16A34A), // Green
    Color(0xFF2563EB), // Blue
    Color(0xFFD97706), // Amber
    Color(0xFFDC2626), // Red
    Color(0xFF9333EA), // Purple
    Color(0xFFDB2777), // Pink
    Color(0xFF4F46E5), // Indigo
    Color(0xFF0284C7), // Sky
    Color(0xFF65A30D), // Lime
    Color(0xFFEA580C), // Orange
    Color(0xFF64748B), // Slate
  ];

  /// Returns the semantic income color for the given [brightness].
  static Color incomeColor(Brightness brightness) =>
      brightness == Brightness.dark ? incomeDark : incomeLight;

  /// Returns the semantic expense color for the given [brightness].
  static Color expenseColor(Brightness brightness) =>
      brightness == Brightness.dark ? expenseDark : expenseLight;

  /// Returns the semantic warning (80%) color for the given [brightness].
  static Color warningColor(Brightness brightness) =>
      brightness == Brightness.dark ? warningAmberDark : warningAmber;

  /// Returns the semantic over-budget (100%+) color for the given [brightness].
  static Color overBudgetColor(Brightness brightness) =>
      brightness == Brightness.dark ? dangerRedDark : dangerRed;
}
