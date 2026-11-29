/// Whether a transaction represents money coming in or going out.
enum TransactionType {
  income('income', 'Income'),
  expense('expense', 'Expense');

  const TransactionType(this.dbValue, this.label);

  /// Stable string persisted in SQLite.
  final String dbValue;

  /// Human-readable label shown in forms and filters.
  final String label;

  /// Parses [raw] from SQLite, throwing [ArgumentError] on unknown values.
  static TransactionType fromDb(String raw) {
    for (final TransactionType type in TransactionType.values) {
      if (type.dbValue == raw) {
        return type;
      }
    }
    throw ArgumentError.value(raw, 'raw', 'Unknown TransactionType');
  }
}
