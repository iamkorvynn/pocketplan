import 'package:material_ui/material_ui.dart';

import 'category.dart';

/// Default spending categories seeded on initial database creation.
///
/// Only category definitions are seeded; no demo transactions, income, or
/// budgets are ever created.
abstract final class DefaultCategories {
  /// Name of the protected fallback category receiving reassigned transactions.
  static const String fallbackName = 'Other';

  /// Returns the 9 default [BudgetCategory] definitions in display order.
  static List<BudgetCategory> buildDefaults() => <BudgetCategory>[
    BudgetCategory(
      name: 'Food',
      colorValue: 0xFF0D9488,
      iconCodePoint: Icons.restaurant_outlined.codePoint,
      isDefault: true,
      sortOrder: 0,
    ),
    BudgetCategory(
      name: 'Transport',
      colorValue: 0xFF2563EB,
      iconCodePoint: Icons.directions_car_outlined.codePoint,
      isDefault: true,
      sortOrder: 1,
    ),
    BudgetCategory(
      name: 'Rent & Housing',
      colorValue: 0xFF4F46E5,
      iconCodePoint: Icons.home_outlined.codePoint,
      isDefault: true,
      sortOrder: 2,
    ),
    BudgetCategory(
      name: 'Bills & Utilities',
      colorValue: 0xFFD97706,
      iconCodePoint: Icons.receipt_long_outlined.codePoint,
      isDefault: true,
      sortOrder: 3,
    ),
    BudgetCategory(
      name: 'Entertainment',
      colorValue: 0xFF9333EA,
      iconCodePoint: Icons.movie_outlined.codePoint,
      isDefault: true,
      sortOrder: 4,
    ),
    BudgetCategory(
      name: 'Shopping',
      colorValue: 0xFFDB2777,
      iconCodePoint: Icons.shopping_bag_outlined.codePoint,
      isDefault: true,
      sortOrder: 5,
    ),
    BudgetCategory(
      name: 'Health',
      colorValue: 0xFFDC2626,
      iconCodePoint: Icons.favorite_border_outlined.codePoint,
      isDefault: true,
      sortOrder: 6,
    ),
    BudgetCategory(
      name: 'Education',
      colorValue: 0xFF0284C7,
      iconCodePoint: Icons.school_outlined.codePoint,
      isDefault: true,
      sortOrder: 7,
    ),
    BudgetCategory(
      name: fallbackName,
      colorValue: 0xFF64748B,
      iconCodePoint: Icons.category_outlined.codePoint,
      isDefault: true,
      isFallback: true,
      sortOrder: 8,
    ),
  ];
}
