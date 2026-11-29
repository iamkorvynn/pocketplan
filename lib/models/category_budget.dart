/// Per-month budget limit for a single expense category.
class CategoryBudget {
  const CategoryBudget({
    this.id,
    required this.monthKey,
    required this.categoryId,
    required this.limitCents,
  });

  /// SQLite row id (`null` prior to insert).
  final int? id;

  /// Month key in `yyyy-MM` format.
  final String monthKey;

  /// Target [BudgetCategory.id].
  final int categoryId;

  /// Positive monthly limit in integer cents/paise.
  final int limitCents;

  /// Serializes this budget entry for SQLite storage.
  Map<String, Object?> toMap() => <String, Object?>{
    if (id != null) 'id': id,
    'month_key': monthKey,
    'category_id': categoryId,
    'limit_cents': limitCents,
  };

  /// Deserializes a [CategoryBudget] from a SQLite row.
  factory CategoryBudget.fromMap(Map<String, Object?> map) => CategoryBudget(
    id: map['id'] as int?,
    monthKey: map['month_key'] as String,
    categoryId: map['category_id'] as int,
    limitCents: map['limit_cents'] as int,
  );

  /// Returns a copy with updated fields.
  CategoryBudget copyWith({
    int? id,
    String? monthKey,
    int? categoryId,
    int? limitCents,
  }) => CategoryBudget(
    id: id ?? this.id,
    monthKey: monthKey ?? this.monthKey,
    categoryId: categoryId ?? this.categoryId,
    limitCents: limitCents ?? this.limitCents,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryBudget &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          monthKey == other.monthKey &&
          categoryId == other.categoryId &&
          limitCents == other.limitCents;

  @override
  int get hashCode => Object.hash(id, monthKey, categoryId, limitCents);
}
