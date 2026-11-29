import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/default_categories.dart';

void main() {
  group('DefaultCategories individual properties', () {
    final List<BudgetCategory> defaults = DefaultCategories.buildDefaults();

    for (final BudgetCategory cat in defaults) {
      test('default category "${cat.name}" has valid icon, color, and flags', () {
        expect(cat.id, isNull);
        expect(cat.isDefault, isTrue);
        expect(cat.colorValue, isNonZero);
        expect(
          CategoryIcons.choices.any((i) => i.codePoint == cat.iconCodePoint),
          isTrue,
        );
        expect(cat.isFallback, cat.name == 'Other');
      });
    }
  });
}
