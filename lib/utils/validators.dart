import 'money_utils.dart';

/// Pure form field validators used across transaction, budget, and category forms.
abstract final class Validators {
  /// Validates a strictly positive monetary amount (`> 0`).
  static String? positiveAmount(String? raw) {
    final String value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return 'Enter an amount';
    }
    final int? cents = MoneyUtils.tryParseCents(value);
    if (cents == null) {
      return 'Enter a valid amount (up to 2 decimals)';
    }
    if (cents <= 0) {
      return 'Amount must be greater than zero';
    }
    return null;
  }

  /// Validates an optional or zero-allowed monetary amount (`>= 0`, blank allowed).
  static String? nonNegativeOptionalAmount(String? raw) {
    final String value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return null;
    }
    final int? cents = MoneyUtils.tryParseCents(value);
    if (cents == null) {
      return 'Enter a valid amount (up to 2 decimals)';
    }
    return null;
  }

  /// Validates a category name for uniqueness against [existingNames].
  static String? categoryName(
    String? raw, {
    Iterable<String> existingNames = const <String>[],
    String? currentName,
  }) {
    final String trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a category name';
    }
    if (trimmed.length > 32) {
      return 'Keep category name under 32 characters';
    }
    final String lower = trimmed.toLowerCase();
    final String? currentLower = currentName?.trim().toLowerCase();
    for (final String existing in existingNames) {
      final String existingLower = existing.trim().toLowerCase();
      if (existingLower == lower && existingLower != currentLower) {
        return 'Category "$trimmed" already exists';
      }
    }
    return null;
  }
}
