import 'package:intl/intl.dart';

/// Integer-cents money math, parsing, and intl formatting helpers.
///
/// All monetary values are stored internally as integer cents/paise (`100` = `1.00`)
/// to eliminate floating-point rounding drift.
abstract final class MoneyUtils {
  static final NumberFormat _integerGrouping = NumberFormat('#,##0', 'en_US');
  static final RegExp _validInputPattern = RegExp(r'^(\d+)(\.(\d{0,2}))?$');
  static final RegExp _leadingDotPattern = RegExp(r'^\.(\d{1,2})$');

  /// Parses a user-entered decimal string into non-negative integer cents.
  ///
  /// Strips whitespace and commas. Returns `null` if the input is empty,
  /// negative, contains invalid characters, or has more than 2 decimal places.
  static int? tryParseCents(String raw) {
    final String cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) {
      return null;
    }

    final RegExpMatch? leadingDotMatch = _leadingDotPattern.firstMatch(cleaned);
    if (leadingDotMatch != null) {
      final String fracRaw = leadingDotMatch.group(1)!;
      final int frac = int.parse(fracRaw.padRight(2, '0'));
      return frac;
    }

    final RegExpMatch? match = _validInputPattern.firstMatch(cleaned);
    if (match == null) {
      return null;
    }

    final String wholeStr = match.group(1)!;
    final String fracRaw = match.group(3) ?? '';
    final int? whole = int.tryParse(wholeStr);
    if (whole == null) {
      return null;
    }

    final int frac =
        fracRaw.isEmpty ? 0 : int.parse(fracRaw.padRight(2, '0'));
    if (whole > (0x7fffffffffffffff - frac) ~/ 100) {
      return null;
    }
    return whole * 100 + frac;
  }

  /// Parses [raw] into integer cents, returning `0` when invalid or blank.
  static int parseOrZero(String raw) => tryParseCents(raw) ?? 0;

  /// Formats a signed difference [cents] with `+` for positive values.
  static String formatSignedDelta(int cents, {String symbol = '₹'}) =>
      formatCents(cents, symbol: symbol, showSign: true);

  /// Formats [cents] using `intl` grouping and two decimal places.
  static String formatCents(
    int cents, {
    String symbol = '₹',
    bool showSign = false,
  }) {
    final bool isNegative = cents < 0;
    final int absCents = cents.abs();
    final int whole = absCents ~/ 100;
    final int frac = absCents % 100;

    final String groupedWhole = _integerGrouping.format(whole);
    final String fracStr = frac.toString().padLeft(2, '0');
    final String prefix;
    if (isNegative) {
      prefix = '-';
    } else if (showSign && cents > 0) {
      prefix = '+';
    } else {
      prefix = '';
    }
    return '$prefix$symbol$groupedWhole.$fracStr';
  }

  /// Formats [cents] into an editable decimal string for text inputs.
  static String centsToEditableString(int cents) {
    final int absCents = cents.abs();
    final int whole = absCents ~/ 100;
    final int frac = absCents % 100;
    if (frac == 0) {
      return whole.toString();
    }
    return '$whole.${frac.toString().padLeft(2, '0')}';
  }

  /// Formats [cents] compactly for chart labels and tight spaces.
  static String formatCompactCents(
    int cents, {
    String symbol = '₹',
  }) {
    final bool isNegative = cents < 0;
    final int absCents = cents.abs();
    final String sign = isNegative ? '-' : '';
    final double units = absCents / 100.0;

    if (absCents >= 100000000) {
      final double millions = units / 1000000.0;
      return '$sign$symbol${_trimCompactDecimal(millions)}M';
    }
    if (absCents >= 100000) {
      final double thousands = units / 1000.0;
      return '$sign$symbol${_trimCompactDecimal(thousands)}K';
    }
    final int whole = absCents ~/ 100;
    final int frac = absCents % 100;
    if (frac == 0) {
      return '$sign$symbol${_integerGrouping.format(whole)}';
    }
    return '$sign$symbol${_integerGrouping.format(whole)}.${frac.toString().padLeft(2, '0')}';
  }

  /// Formats a [ratio] (e.g., `0.85` -> `85%`) as a percentage string.
  static String formatPercentage(double ratio, {int decimals = 0}) {
    final double pct = ratio * 100.0;
    return '${pct.toStringAsFixed(decimals)}%';
  }

  static String _trimCompactDecimal(double value) {
    final String fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }
}
