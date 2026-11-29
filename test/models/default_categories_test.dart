import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/default_categories.dart';

void main() {
  group('DefaultCategories', () {
    test('defines all 9 required categories in order', () {
      final List<BudgetCategory> defaults = DefaultCategories.buildDefaults();
      expect(
        defaults.map((BudgetCategory c) => c.name).toList(),
        <String>[
          'Food',
          'Transport',
          'Rent & Housing',
          'Bills & Utilities',
          'Entertainment',
          'Shopping',
          'Health',
          'Education',
          'Other',
        ],
      );
      expect(defaults.every((BudgetCategory c) => c.isDefault), isTrue);
    });

    test('marks only Other as fallback and assigns unique sortOrders', () {
      final List<BudgetCategory> defaults = DefaultCategories.buildDefaults();
      final List<BudgetCategory> fallbacks = defaults
          .where((BudgetCategory c) => c.isFallback)
          .toList();
      expect(fallbacks.length, 1);
      expect(fallbacks.first.name, DefaultCategories.fallbackName);
      expect(
        defaults.map((BudgetCategory c) => c.sortOrder).toSet().length,
        defaults.length,
      );
    });
  });
}
