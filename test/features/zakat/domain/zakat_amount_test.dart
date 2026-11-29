import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_amount.dart';

double? valueOf(String raw) => switch (ZakatAmount.parse(raw)) {
  ValidAmount(:final value) => value,
  _ => null,
};

AmountError? errorOf(String raw) => switch (ZakatAmount.parse(raw)) {
  InvalidAmount(:final error) => error,
  _ => null,
};

void main() {
  test('reads nothing typed as blank', () {
    expect(ZakatAmount.parse('   '), isA<BlankAmount>());
  });

  test('reads whole digits', () {
    expect(valueOf('1500'), 1500);
  });

  test('reads one decimal point', () {
    expect(valueOf('1500.75'), 1500.75);
  });

  test('reads a leading decimal point', () {
    expect(valueOf('.5'), 0.5);
  });

  test('reads a trailing decimal point', () {
    expect(valueOf('5.'), 5);
  });

  test('reads Arabic-Indic digits and the Arabic decimal separator', () {
    expect(valueOf('١٥٠٠٫٥'), 1500.5);
  });

  test('ignores surrounding spaces', () {
    expect(valueOf(' 42 '), 42);
  });

  test('refuses a minus sign as negative', () {
    expect(errorOf('-5'), AmountError.negative);
  });

  test('refuses thousands separators', () {
    expect(errorOf('1,000'), AmountError.invalidFormat);
  });

  test('refuses a second decimal point', () {
    expect(errorOf('1.2.3'), AmountError.invalidFormat);
  });

  test('refuses letters', () {
    expect(errorOf('12abc'), AmountError.invalidFormat);
  });

  test('refuses exponent notation', () {
    expect(errorOf('1e5'), AmountError.invalidFormat);
  });

  test('refuses a lone decimal point', () {
    expect(errorOf('.'), AmountError.invalidFormat);
  });

  test('refuses an amount beyond the largest', () {
    expect(errorOf('9999999999999999'), AmountError.tooLarge);
  });
}
