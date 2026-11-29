import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/category_budget.dart';

void main() {
  group('CategoryBudget', () {
    test('round-trips through SQLite map', () {
      const CategoryBudget budget = CategoryBudget(
        id: 4,
        monthKey: '2026-11',
        categoryId: 2,
        limitCents: 50000,
      );

      final Map<String, Object?> map = budget.toMap();
      expect(CategoryBudget.fromMap(map), budget);
    });

    test('copyWith updates limitCents without altering other fields', () {
      const CategoryBudget budget = CategoryBudget(
        monthKey: '2026-11',
        categoryId: 1,
        limitCents: 20000,
      );

      expect(budget.toMap().containsKey('id'), isFalse);
      final CategoryBudget updated = budget.copyWith(limitCents: 35000);
      expect(updated.monthKey, '2026-11');
      expect(updated.categoryId, 1);
      expect(updated.limitCents, 35000);
    });
  });
}
