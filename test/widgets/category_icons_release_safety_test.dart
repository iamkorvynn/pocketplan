import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/category.dart';

void main() {
  group('CategoryIcons compile-time icon lookup', () {
    for (final IconData icon in CategoryIcons.choices) {
      test('resolves codePoint ${icon.codePoint} back to exact constant IconData', () {
        final IconData resolved = CategoryIcons.fromCodePoint(icon.codePoint);
        expect(resolved.codePoint, icon.codePoint);
        expect(resolved.fontFamily, icon.fontFamily);
      });
    }
  });
}
