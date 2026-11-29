import '../utils/date_utils.dart';
import 'payment_method.dart';
import 'transaction_type.dart';

/// A single income or expense transaction stored in SQLite.
class BudgetTransaction {
  const BudgetTransaction({
    this.id,
    required this.type,
    required this.amountCents,
    this.categoryId,
    required this.date,
    this.note,
    this.paymentMethod,
    required this.createdAtMs,
  });

  /// SQLite row id (`null` prior to insert).
  final int? id;

  /// Income or expense.
  final TransactionType type;

  /// Positive amount in integer cents/paise.
  final int amountCents;

  /// Category id for expense entries (`null` for income entries).
  final int? categoryId;

  /// Local calendar date of the transaction.
  final DateTime date;

  /// Optional short description or memo.
  final String? note;

  /// Optional payment method (`Cash`, `Card`, `UPI`, `Other`).
  final PaymentMethod? paymentMethod;

  /// Creation timestamp in milliseconds since epoch.
  final int createdAtMs;

  /// Calendar `yyyy-MM` month key derived from [date].
  String get monthKey => MonthDateUtils.toCalendarMonthKey(date);

  /// Whether this is an expense entry.
  bool get isExpense => type == TransactionType.expense;

  /// Whether this is an income entry.
  bool get isIncome => type == TransactionType.income;

  /// Serializes this transaction for SQLite storage.
  Map<String, Object?> toMap() => <String, Object?>{
    if (id != null) 'id': id,
    'type': type.dbValue,
    'amount_cents': amountCents,
    'category_id': type == TransactionType.expense ? categoryId : null,
    'date_iso': MonthDateUtils.toIsoDate(date),
    'month_key': monthKey,
    'note': (note != null && note!.trim().isNotEmpty) ? note!.trim() : null,
    'payment_method': paymentMethod?.dbValue,
    'created_at_ms': createdAtMs,
  };

  /// Deserializes a [BudgetTransaction] from a SQLite row.
  factory BudgetTransaction.fromMap(Map<String, Object?> map) {
    final TransactionType txType = TransactionType.fromDb(map['type'] as String);
    return BudgetTransaction(
      id: map['id'] as int?,
      type: txType,
      amountCents: map['amount_cents'] as int,
      categoryId:
          txType == TransactionType.expense ? map['category_id'] as int? : null,
      date: MonthDateUtils.parseIsoDate(map['date_iso'] as String),
      note: map['note'] as String?,
      paymentMethod: PaymentMethod.fromDb(map['payment_method'] as String?),
      createdAtMs: map['created_at_ms'] as int,
    );
  }

  /// Returns a modified copy, supporting explicit clearing of optional fields.
  BudgetTransaction copyWith({
    int? id,
    TransactionType? type,
    int? amountCents,
    int? categoryId,
    bool clearCategoryId = false,
    DateTime? date,
    String? note,
    bool clearNote = false,
    PaymentMethod? paymentMethod,
    bool clearPaymentMethod = false,
    int? createdAtMs,
  }) {
    final TransactionType nextType = type ?? this.type;
    return BudgetTransaction(
      id: id ?? this.id,
      type: nextType,
      amountCents: amountCents ?? this.amountCents,
      categoryId: clearCategoryId || nextType == TransactionType.income
          ? null
          : (categoryId ?? this.categoryId),
      date: date ?? this.date,
      note: clearNote ? null : (note ?? this.note),
      paymentMethod: clearPaymentMethod
          ? null
          : (paymentMethod ?? this.paymentMethod),
      createdAtMs: createdAtMs ?? this.createdAtMs,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetTransaction &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          type == other.type &&
          amountCents == other.amountCents &&
          categoryId == other.categoryId &&
          MonthDateUtils.toIsoDate(date) == MonthDateUtils.toIsoDate(other.date) &&
          note == other.note &&
          paymentMethod == other.paymentMethod &&
          createdAtMs == other.createdAtMs;

  @override
  int get hashCode => Object.hash(
    id,
    type,
    amountCents,
    categoryId,
    MonthDateUtils.toIsoDate(date),
    note,
    paymentMethod,
    createdAtMs,
  );
}
