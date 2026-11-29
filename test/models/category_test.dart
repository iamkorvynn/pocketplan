import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';

void main() {
  group('BudgetCategory', () {
    test('serializes to and from SQLite map', () {
      final BudgetCategory cat = BudgetCategory(
        id: 3,
        name: 'Food',
        colorValue: 0xFF0D9488,
        iconCodePoint: Icons.restaurant_outlined.codePoint,
        isDefault: true,
        isFallback: false,
        sortOrder: 0,
      );

      final Map<String, Object?> map = cat.toMap();
      final BudgetCategory restored = BudgetCategory.fromMap(map);

      expect(restored, cat);
      expect(restored.color, const Color(0xFF0D9488));
      expect(restored.icon, Icons.restaurant_outlined);
    });

    test('omits null id in toMap and updates fields via copyWith', () {
      final BudgetCategory unsaved = BudgetCategory(
        name: 'Coffee',
        colorValue: 0xFF2563EB,
        iconCodePoint: Icons.local_cafe_outlined.codePoint,
      );

      expect(unsaved.toMap().containsKey('id'), isFalse);

      final BudgetCategory updated = unsaved.copyWith(
        id: 10,
        name: 'Cafe',
        isFallback: true,
      );
      expect(updated.id, 10);
      expect(updated.name, 'Cafe');
      expect(updated.isFallback, isTrue);
      expect(updated.colorValue, unsaved.colorValue);
    });

    test('CategoryIcons falls back to category_outlined for unknown codePoint', () {
      expect(CategoryIcons.fromCodePoint(-1), Icons.category_outlined);
      expect(CategoryIcons.choices.length, greaterThanOrEqualTo(9));
    });
  });
}
