/// Optional base monthly income (salary / allowance) configured per month.
class MonthIncome {
  const MonthIncome({
    required this.monthKey,
    required this.baseIncomeCents,
  });

  /// Month key in `yyyy-MM` format.
  final String monthKey;

  /// Base monthly income in integer cents/paise (`>= 0`).
  final int baseIncomeCents;

  /// Serializes this record for SQLite storage.
  Map<String, Object?> toMap() => <String, Object?>{
    'month_key': monthKey,
    'base_income_cents': baseIncomeCents,
  };

  /// Deserializes a [MonthIncome] from a SQLite row.
  factory MonthIncome.fromMap(Map<String, Object?> map) => MonthIncome(
    monthKey: map['month_key'] as String,
    baseIncomeCents: map['base_income_cents'] as int,
  );

  /// Returns a copy with updated fields.
  MonthIncome copyWith({
    String? monthKey,
    int? baseIncomeCents,
  }) => MonthIncome(
    monthKey: monthKey ?? this.monthKey,
    baseIncomeCents: baseIncomeCents ?? this.baseIncomeCents,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthIncome &&
          runtimeType == other.runtimeType &&
          monthKey == other.monthKey &&
          baseIncomeCents == other.baseIncomeCents;

  @override
  int get hashCode => Object.hash(monthKey, baseIncomeCents);
}
