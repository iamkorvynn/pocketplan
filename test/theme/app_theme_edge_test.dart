import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/theme/app_colors.dart';
import 'package:pocketplan/theme/app_theme.dart';

void main() {
  group('AppTheme edge and token verification', () {
    test('light theme configures rounded cards, inputs, and floating snackbars', () {
      final ThemeData light = AppTheme.light();
      expect(light.cardTheme.elevation, 0);
      expect(light.cardTheme.color, Colors.white);
      expect(light.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(light.inputDecorationTheme.filled, isTrue);
      expect(
        light.navigationBarTheme.labelBehavior,
        NavigationDestinationLabelBehavior.alwaysShow,
      );
    });

    test('dark theme configures calm dark surfaces and floating snackbars', () {
      final ThemeData dark = AppTheme.dark();
      expect(dark.cardTheme.elevation, 0);
      expect(dark.cardTheme.color, AppColors.darkCard);
      expect(dark.scaffoldBackgroundColor, AppColors.darkScaffold);
      expect(dark.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(dark.inputDecorationTheme.filled, isTrue);
    });

    test('semantic colors differ cleanly between warning and over-budget', () {
      expect(
        AppColors.warningColor(Brightness.light),
        isNot(AppColors.overBudgetColor(Brightness.light)),
      );
      expect(
        AppColors.warningColor(Brightness.dark),
        isNot(AppColors.overBudgetColor(Brightness.dark)),
      );
      expect(
        AppColors.incomeColor(Brightness.light),
        isNot(AppColors.expenseColor(Brightness.light)),
      );
      expect(
        AppColors.incomeColor(Brightness.dark),
        isNot(AppColors.expenseColor(Brightness.dark)),
      );
      expect(
        AppColors.warningContainerColor(Brightness.light),
        isNot(AppColors.dangerContainerColor(Brightness.light)),
      );
      expect(
        AppColors.warningPillFg(Brightness.light),
        isNot(AppColors.primaryPillFg(Brightness.light)),
      );
      expect(
        AppColors.incomeContainerColor(Brightness.dark),
        isNot(AppColors.expenseContainerColor(Brightness.dark)),
      );
      final TextStyle tabular = AppColors.tabular(const TextStyle(fontSize: 16));
      expect(tabular.fontFeatures, const <FontFeature>[
        FontFeature.tabularFigures(),
      ]);
    });
  });
}
