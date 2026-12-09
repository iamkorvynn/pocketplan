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

  /// Calm neutral surface for light theme scaffolds.
  static const Color lightSurface = Color(0xFFF6FAF8);

  /// Calm neutral surface for dark theme scaffolds.
  static const Color darkScaffold = Color(0xFF0D1412);

  /// Elevated card surface for dark theme.
  static const Color darkCard = Color(0xFF15201D);

  /// Soft teal container for "On track" pills and icon badges (light).
  static const Color primaryContainerLight = Color(0xFFCCFBF1);

  /// Text/icon color inside [primaryContainerLight].
  static const Color onPrimaryContainerLight = Color(0xFF064E3B);

  /// Soft teal container for "On track" pills and icon badges (dark).
  static const Color primaryContainerDark = Color(0xFF0D4A3F);

  /// Text/icon color inside [primaryContainerDark].
  static const Color onPrimaryContainerDark = Color(0xFF9AF0DC);

  /// Soft money-green container for income highlights (light).
  static const Color incomeContainerLight = Color(0xFFDCFCE7);

  /// Soft money-green container for income highlights (dark).
  static const Color incomeContainerDark = Color(0xFF0F3B2B);

  /// Soft warm-orange container for spending highlights (light).
  static const Color expenseContainerLight = Color(0xFFFFEDD5);

  /// Soft warm-orange container for spending highlights (dark).
  static const Color expenseContainerDark = Color(0xFF43210D);

  /// Soft amber container for 80%+ near-limit badges (light).
  static const Color warningContainerLight = Color(0xFFFEF3C7);

  /// High-contrast amber text inside [warningContainerLight].
  static const Color onWarningContainerLight = Color(0xFF92400E);

  /// Soft amber container for 80%+ near-limit badges (dark).
  static const Color warningContainerDark = Color(0xFF3F2B08);

  /// High-contrast amber text inside [warningContainerDark].
  static const Color onWarningContainerDark = Color(0xFFFDE68A);

  /// Soft red container for 100%+ over-budget badges (light).
  static const Color dangerContainerLight = Color(0xFFFEE2E2);

  /// Soft red container for 100%+ over-budget badges (dark).
  static const Color dangerContainerDark = Color(0xFF451215);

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

  /// Soft teal pill background for on-track states.
  static Color primaryPillBg(Brightness brightness) =>
      brightness == Brightness.dark
          ? primaryContainerDark
          : primaryContainerLight;

  /// High-contrast teal pill foreground for on-track states.
  static Color primaryPillFg(Brightness brightness) =>
      brightness == Brightness.dark
          ? onPrimaryContainerDark
          : onPrimaryContainerLight;

  /// Soft green container background for income highlights.
  static Color incomeContainerColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? incomeContainerDark
          : incomeContainerLight;

  /// Soft orange container background for spending highlights.
  static Color expenseContainerColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? expenseContainerDark
          : expenseContainerLight;

  /// Soft amber pill background for 80%+ near-limit states.
  static Color warningContainerColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? warningContainerDark
          : warningContainerLight;

  /// High-contrast amber pill foreground for 80%+ near-limit states.
  static Color warningPillFg(Brightness brightness) =>
      brightness == Brightness.dark
          ? onWarningContainerDark
          : onWarningContainerLight;

  /// Soft red pill background for 100%+ over-budget states.
  static Color dangerContainerColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? dangerContainerDark
          : dangerContainerLight;

  /// Applies tabular numerals to [base] so currency columns align cleanly.
  static TextStyle tabular(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );
}
