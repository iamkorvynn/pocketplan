import 'package:material_ui/material_ui.dart';

/// Supported Material icon choices for budget categories.
///
/// Using compile-time constant [IconData] entries keeps icon tree-shaking safe
/// in release builds.
abstract final class CategoryIcons {
  static const List<IconData> choices = <IconData>[
    Icons.restaurant_outlined,
    Icons.directions_car_outlined,
    Icons.home_outlined,
    Icons.receipt_long_outlined,
    Icons.movie_outlined,
    Icons.shopping_bag_outlined,
    Icons.favorite_border_outlined,
    Icons.school_outlined,
    Icons.category_outlined,
    Icons.local_cafe_outlined,
    Icons.flight_outlined,
    Icons.fitness_center_outlined,
    Icons.pets_outlined,
    Icons.card_giftcard_outlined,
    Icons.work_outline,
    Icons.savings_outlined,
  ];

  /// Resolves a stored [codePoint] to a compile-time [IconData] constant.
  static IconData fromCodePoint(int codePoint) {
    for (final IconData icon in choices) {
      if (icon.codePoint == codePoint) {
        return icon;
      }
    }
    return Icons.category_outlined;
  }
}

/// An expense budget category stored in SQLite.
class BudgetCategory {
  const BudgetCategory({
    this.id,
    required this.name,
    required this.colorValue,
    required this.iconCodePoint,
    this.isDefault = false,
    this.isFallback = false,
    this.sortOrder = 0,
  });

  /// SQLite row id (`null` prior to insert).
  final int? id;

  /// Display name of the category.
  final String name;

  /// ARGB 32-bit color integer.
  final int colorValue;

  /// Material icon code point from [CategoryIcons.choices].
  final int iconCodePoint;

  /// Whether this category was seeded as a default category.
  final bool isDefault;

  /// Whether this is the protected `Other` fallback category.
  final bool isFallback;

  /// Ascending display order.
  final int sortOrder;

  /// Resolved Material [Color].
  Color get color => Color(colorValue);

  /// Resolved compile-time constant [IconData].
  IconData get icon => CategoryIcons.fromCodePoint(iconCodePoint);

  /// Serializes this category for SQLite storage.
  Map<String, Object?> toMap() => <String, Object?>{
    if (id != null) 'id': id,
    'name': name,
    'color_value': colorValue,
    'icon_code_point': iconCodePoint,
    'is_default': isDefault ? 1 : 0,
    'is_fallback': isFallback ? 1 : 0,
    'sort_order': sortOrder,
  };

  /// Deserializes a [BudgetCategory] from a SQLite row.
  factory BudgetCategory.fromMap(Map<String, Object?> map) => BudgetCategory(
    id: map['id'] as int?,
    name: map['name'] as String,
    colorValue: map['color_value'] as int,
    iconCodePoint: map['icon_code_point'] as int,
    isDefault: (map['is_default'] as int? ?? 0) == 1,
    isFallback: (map['is_fallback'] as int? ?? 0) == 1,
    sortOrder: map['sort_order'] as int? ?? 0,
  );

  /// Returns a modified copy of this category.
  BudgetCategory copyWith({
    int? id,
    String? name,
    int? colorValue,
    int? iconCodePoint,
    bool? isDefault,
    bool? isFallback,
    int? sortOrder,
  }) => BudgetCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    isDefault: isDefault ?? this.isDefault,
    isFallback: isFallback ?? this.isFallback,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetCategory &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          colorValue == other.colorValue &&
          iconCodePoint == other.iconCodePoint &&
          isDefault == other.isDefault &&
          isFallback == other.isFallback &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    colorValue,
    iconCodePoint,
    isDefault,
    isFallback,
    sortOrder,
  );
}
