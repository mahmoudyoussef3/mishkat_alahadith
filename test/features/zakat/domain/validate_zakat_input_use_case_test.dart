import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_amount.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_form.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/validate_zakat_input_use_case.dart';

ZakatInputValidation validate(
  Map<ZakatField, String> amounts, {
  NisabStandard standard = NisabStandard.gold,
}) => const ValidateZakatInputUseCase()(
  ZakatFormValues(currency: 'EGP', nisabStandard: standard, amounts: amounts),
);

void main() {
  test('turns the amounts typed into an input, blanks as zero', () {
    final result = validate({
      ZakatField.cash: '100000',
      ZakatField.goldGrams: '50.5',
      ZakatField.liabilities: '5000',
    });

    final input = (result as ZakatInputValid).input;
    expect(input.cash, 100000);
    expect(input.goldGrams, 50.5);
    expect(input.liabilities, 5000);
    expect(input.stocks, 0);
    expect(input.currency, 'EGP');
  });

  test('leaves a blank price to be filled in live', () {
    final result = validate({ZakatField.cash: '1000'});

    final input = (result as ZakatInputValid).input;
    expect(input.goldPricePerGram, isNull);
    expect(input.silverPricePerGram, isNull);
  });

  test('passes a price given on', () {
    final result = validate({
      ZakatField.cash: '1000',
      ZakatField.goldPrice: '3000',
    });

    expect((result as ZakatInputValid).input.goldPricePerGram, 3000);
  });

  test('passes the nisab standard on', () {
    final result = validate({
      ZakatField.cash: '1000',
    }, standard: NisabStandard.silver);

    expect(
      (result as ZakatInputValid).input.nisabStandard,
      NisabStandard.silver,
    );
  });

  test('names each field refused and why', () {
    final result = validate({
      ZakatField.cash: '1,000',
      ZakatField.stocks: '-3',
      ZakatField.goldGrams: '10',
    });

    expect((result as ZakatInputInvalid).errors, {
      ZakatField.cash: AmountError.invalidFormat,
      ZakatField.stocks: AmountError.negative,
    });
  });

  test('refuses a price of zero', () {
    final result = validate({
      ZakatField.cash: '1000',
      ZakatField.silverPrice: '0',
    });

    expect(
      (result as ZakatInputInvalid).errors[ZakatField.silverPrice],
      AmountError.notPositive,
    );
  });

  test('refuses a form with no assets', () {
    final result = validate({ZakatField.cash: '0'});

    expect((result as ZakatInputInvalid).noAssets, isTrue);
  });

  test('does not count debts as an asset', () {
    final result = validate({ZakatField.liabilities: '500'});

    expect((result as ZakatInputInvalid).noAssets, isTrue);
  });
}
