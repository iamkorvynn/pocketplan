import 'package:material_ui/material_ui.dart';

/// Supported optional payment methods for a transaction.
enum PaymentMethod {
  cash('cash', 'Cash', Icons.payments_outlined),
  card('card', 'Card', Icons.credit_card_outlined),
  upi('upi', 'UPI', Icons.qr_code_2_outlined),
  other('other', 'Other', Icons.account_balance_wallet_outlined);

  const PaymentMethod(this.dbValue, this.label, this.icon);

  /// Stable string persisted in SQLite.
  final String dbValue;

  /// Human-readable label shown in UI chips.
  final String label;

  /// Material icon associated with this payment method.
  final IconData icon;

  /// Parses [raw] from SQLite, returning `null` if [raw] is null or unknown.
  static PaymentMethod? fromDb(String? raw) {
    if (raw == null) {
      return null;
    }
    for (final PaymentMethod method in PaymentMethod.values) {
      if (method.dbValue == raw) {
        return method;
      }
    }
    return null;
  }
}
