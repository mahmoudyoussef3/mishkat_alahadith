import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/zakat/data/mappers/zakat_mappers.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/zakat_request_models.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation_input.dart';

void main() {
  group('calculate request body', () {
    test('sends every amount as a plain number with the currency', () {
      const input = ZakatCalculationInput(
        currency: 'EGP',
        cash: 100000,
        goldGrams: 50.5,
        silverGrams: 0,
        stocks: 2000,
        businessGoods: 300,
        otherInvestments: 40,
        liabilities: 5000,
      );

      expect(input.toRequest().toJson(), {
        'cash': 100000,
        'currency': 'EGP',
        'gold_grams': 50.5,
        'silver_grams': 0,
        'nisab_standard': 'gold',
        'stocks': 2000,
        'business_goods': 300,
        'other_investments': 40,
        'liabilities': 5000,
      });
    });

    test('writes whole amounts as integers', () {
      final body =
          const ZakatCalculationInput(
            currency: 'EGP',
            cash: 1000,
          ).toRequest().toJson();

      expect(body['cash'], isA<int>());
    });

    test('leaves the prices out so they are filled in live', () {
      final body =
          const ZakatCalculationInput(
            currency: 'EGP',
            cash: 1,
          ).toRequest().toJson();

      expect(body.containsKey('gold_price_per_gram'), isFalse);
      expect(body.containsKey('silver_price_per_gram'), isFalse);
    });

    test('sends the prices given', () {
      final body =
          const ZakatCalculationInput(
            currency: 'SAR',
            cash: 1,
            goldPricePerGram: 300.25,
            silverPricePerGram: 5,
          ).toRequest().toJson();

      expect(body['gold_price_per_gram'], 300.25);
      expect(body['silver_price_per_gram'], 5);
    });

    test('names the silver standard as the API does', () {
      final body =
          const ZakatCalculationInput(
            currency: 'EGP',
            cash: 1,
            nisabStandard: NisabStandard.silver,
          ).toRequest().toJson();

      expect(body['nisab_standard'], 'silver');
    });
  });

  group('agriculture request body', () {
    test('sends the value and the water source', () {
      const request = AgricultureZakatRequestModel(
        value: 5000,
        waterSource: 'irrigation',
      );

      expect(request.toJson(), {'value': 5000, 'water_source': 'irrigation'});
    });
  });

  group('plainNumber', () {
    test('keeps a fraction', () {
      expect(plainNumber(12.75), 12.75);
    });

    test('drops a zero fraction', () {
      expect(plainNumber(12.0), 12);
    });
  });
}
