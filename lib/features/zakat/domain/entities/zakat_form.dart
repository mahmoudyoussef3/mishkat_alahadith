import 'zakat_amount.dart';
import 'zakat_calculation.dart';
import 'zakat_calculation_input.dart';

/// The amounts of the zakat calculator.
enum ZakatField {
  cash,
  goldGrams,
  silverGrams,
  stocks,
  businessGoods,
  otherInvestments,
  liabilities,
  goldPrice,
  silverPrice;

  /// Whether the field is wealth zakat is due on.
  bool get isAsset => switch (this) {
    cash ||
    goldGrams ||
    silverGrams ||
    stocks ||
    businessGoods ||
    otherInvestments => true,
    liabilities || goldPrice || silverPrice => false,
  };

  /// Whether the field overrides a live price; blank means «use live».
  bool get isPriceOverride => this == goldPrice || this == silverPrice;
}

/// The calculator's amounts as typed, before they are checked.
class ZakatFormValues {
  final String currency;
  final NisabStandard nisabStandard;

  /// A missing field reads as blank.
  final Map<ZakatField, String> amounts;

  const ZakatFormValues({
    required this.currency,
    required this.nisabStandard,
    required this.amounts,
  });
}

/// What checking the calculator's amounts found.
sealed class ZakatInputValidation {
  const ZakatInputValidation();
}

final class ZakatInputValid extends ZakatInputValidation {
  final ZakatCalculationInput input;

  const ZakatInputValid(this.input);
}

final class ZakatInputInvalid extends ZakatInputValidation {
  /// The fields refused and why.
  final Map<ZakatField, AmountError> errors;

  /// Whether every asset was left blank or zero.
  final bool noAssets;

  const ZakatInputInvalid({this.errors = const {}, this.noAssets = false});
}
