import '../entities/zakat_amount.dart';
import '../entities/zakat_calculation_input.dart';
import '../entities/zakat_form.dart';

/// Checks the calculator's amounts as typed and, when they hold, turns them
/// into a [ZakatCalculationInput].
///
/// A blank amount is zero; a blank price is filled in live. A price given
/// must be positive, and at least one asset must be more than zero.
class ValidateZakatInputUseCase {
  const ValidateZakatInputUseCase();

  ZakatInputValidation call(ZakatFormValues values) {
    final errors = <ZakatField, AmountError>{};
    final numbers = <ZakatField, double>{};
    for (final field in ZakatField.values) {
      switch (ZakatAmount.parse(values.amounts[field] ?? '')) {
        case BlankAmount():
          break;
        case InvalidAmount(:final error):
          errors[field] = error;
        case ValidAmount(:final value) when field.isPriceOverride && value == 0:
          errors[field] = AmountError.notPositive;
        case ValidAmount(:final value):
          numbers[field] = value;
      }
    }
    if (errors.isNotEmpty) return ZakatInputInvalid(errors: errors);

    final hasAssets = ZakatField.values.any(
      (field) => field.isAsset && (numbers[field] ?? 0) > 0,
    );
    if (!hasAssets) return const ZakatInputInvalid(noAssets: true);

    double amount(ZakatField field) => numbers[field] ?? 0;
    return ZakatInputValid(
      ZakatCalculationInput(
        currency: values.currency,
        nisabStandard: values.nisabStandard,
        cash: amount(ZakatField.cash),
        goldGrams: amount(ZakatField.goldGrams),
        silverGrams: amount(ZakatField.silverGrams),
        stocks: amount(ZakatField.stocks),
        businessGoods: amount(ZakatField.businessGoods),
        otherInvestments: amount(ZakatField.otherInvestments),
        liabilities: amount(ZakatField.liabilities),
        goldPricePerGram: numbers[ZakatField.goldPrice],
        silverPricePerGram: numbers[ZakatField.silverPrice],
      ),
    );
  }
}
