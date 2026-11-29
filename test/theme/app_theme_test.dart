import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/theme/app_colors.dart';
import 'package:pocketplan/theme/app_theme.dart';

void main() {
  group('AppColors', () {
    test('provides 12 distinct category swatches', () {
      expect(AppColors.categorySwatches.length, 12);
      expect(AppColors.categorySwatches.toSet().length, 12);
    });

    test('returns distinct semantic colors for light and dark brightness', () {
      expect(AppColors.incomeColor(Brightness.light), AppColors.incomeLight);
      expect(AppColors.incomeColor(Brightness.dark), AppColors.incomeDark);
      expect(AppColors.expenseColor(Brightness.light), AppColors.expenseLight);
      expect(AppColors.expenseColor(Brightness.dark), AppColors.expenseDark);
      expect(AppColors.warningColor(Brightness.light), AppColors.warningAmber);
      expect(
        AppColors.warningColor(Brightness.dark),
        AppColors.warningAmberDark,
      );
      expect(AppColors.overBudgetColor(Brightness.light), AppColors.dangerRed);
      expect(
        AppColors.overBudgetColor(Brightness.dark),
        AppColors.dangerRedDark,
      );
    });
  });

  group('AppTheme', () {
    test('light theme uses Material 3 and light brightness', () {
      final ThemeData theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppColors.lightSurface);
      expect(theme.colorScheme.primary, AppColors.seedTeal);
    });

    test('dark theme uses Material 3 and dark brightness', () {
      final ThemeData theme = AppTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.darkScaffold);
      expect(theme.cardTheme.color, AppColors.darkCard);
    });
  });
}
