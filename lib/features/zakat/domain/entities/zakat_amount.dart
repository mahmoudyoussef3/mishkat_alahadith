import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';

/// Why an amount typed into the calculator is refused.
enum AmountError {
  /// Nothing typed where an amount is needed.
  required,

  /// Not plain digits with at most one decimal point.
  invalidFormat,
  negative,

  /// Zero where only a positive amount makes sense, such as a price.
  notPositive,
  tooLarge,
}

/// An amount as typed: blank, a valid non-negative number, or refused.
///
/// The API takes plain digits with an optional decimal point and nothing
/// else; Arabic-Indic digits and the Arabic decimal separator «٫» are read
/// as their Western forms first.
sealed class ZakatAmount {
  const ZakatAmount();

  /// Larger amounts lose precision as numbers; none real is near it.
  static const double max = 1e15;

  static final RegExp _plainNumber = RegExp(r'^(\d+\.?\d*|\.\d+)$');

  static ZakatAmount parse(String raw) {
    final text = toWesternDigits(raw.trim()).replaceAll('٫', '.');
    if (text.isEmpty) return const BlankAmount();
    if (text.startsWith('-')) return const InvalidAmount(AmountError.negative);
    if (!_plainNumber.hasMatch(text)) {
      return const InvalidAmount(AmountError.invalidFormat);
    }
    final value = double.parse(text);
    if (value > max) return const InvalidAmount(AmountError.tooLarge);
    return ValidAmount(value);
  }
}

final class BlankAmount extends ZakatAmount {
  const BlankAmount();
}

final class ValidAmount extends ZakatAmount {
  final double value;

  const ValidAmount(this.value);
}

final class InvalidAmount extends ZakatAmount {
  final AmountError error;

  const InvalidAmount(this.error);
}
