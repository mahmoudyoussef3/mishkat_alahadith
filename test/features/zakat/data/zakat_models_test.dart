import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/zakat/data/mappers/zakat_mappers.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/agriculture_zakat_model.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/metal_prices_model.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/nisab_model.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/zakat_calculation_model.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/zakat_info_model.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/agriculture_zakat.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';

import '../zakat_test_fixtures.dart';

void main() {
  group('ZakatInfoModel', () {
    test('reads the nisab standards', () {
      final info = ZakatInfoModel.fromJson(zakatInfoJson()).toEntity();

      expect(info.nisab.goldGrams, 85);
      expect(info.nisab.silverGrams, 595);
      expect(info.nisab.note, 'Scholars differ on which to use.');
    });

    test('reads the three rates', () {
      final info = ZakatInfoModel.fromJson(zakatInfoJson()).toEntity();

      expect(info.rates.general, startsWith('2.5%'));
      expect(info.rates.agricultureRain, startsWith('10%'));
      expect(info.rates.agricultureIrrigated, startsWith('5%'));
    });

    test('reads the lists', () {
      final info = ZakatInfoModel.fromJson(zakatInfoJson()).toEntity();

      expect(info.conditions, hasLength(2));
      expect(info.eligibleRecipients.first, 'The poor (Fuqara)');
      expect(info.zakatableAssets, ['Cash and bank savings']);
      expect(info.nonZakatableAssets, ['Primary home']);
    });
  });

  group('MetalPricesModel', () {
    test('reads the prices and nisab values', () {
      final prices = MetalPricesModel.fromJson(zakatPricesJson()).toEntity();

      expect(prices.currency, 'EGP');
      expect(prices.goldPricePerGram, 6432.98);
      expect(prices.silverPricePerGram, 76.19);
      expect(prices.nisabGoldValue, 546803.3);
      expect(prices.nisabSilverValue, 45333.05);
      expect(prices.isFallback, isFalse);
    });

    test('reads when the prices were taken', () {
      final prices = MetalPricesModel.fromJson(zakatPricesJson()).toEntity();

      expect(prices.asOf, DateTime.utc(2026, 11, 27, 23, 0, 34, 742));
    });

    test('reads an unsupported currency', () {
      final prices =
          MetalPricesModel.fromJson({
            ...zakatPricesJson(),
            'currency': 'USD',
            'requested_currency': 'XYZ',
            'currency_supported': false,
          }).toEntity();

      expect(prices.currencySupported, isFalse);
      expect(prices.requestedCurrency, 'XYZ');
    });
  });

  group('NisabModel', () {
    test('reads both thresholds', () {
      final nisab = NisabModel.fromJson(zakatNisabJson()).toEntity();

      expect(nisab.gold.monetaryValue, 546803.3);
      expect(nisab.silver.thresholdGrams, 595);
      expect(nisab.zakatRate, '2.5%');
    });

    test('tells a price the user gave from a live one', () {
      final nisab =
          NisabModel.fromJson(zakatNisabJson(goldSource: 'user')).toEntity();

      expect(nisab.pricesUsed.goldFromUser, isTrue);
      expect(nisab.pricesUsed.silverFromUser, isFalse);
    });
  });

  group('ZakatCalculationModel', () {
    test('reads the amount due and the standard', () {
      final result =
          ZakatCalculationModel.fromJson(zakatCalculationJson()).toEntity();

      expect(result.zakatDue, 26605.75);
      expect(result.aboveNisab, isTrue);
      expect(result.nisabStandard, NisabStandard.silver);
      expect(result.nisabValue, 45333.05);
    });

    test('reads the breakdown', () {
      final result =
          ZakatCalculationModel.fromJson(zakatCalculationJson()).toEntity();

      expect(result.breakdown.cash, 1000000);
      expect(result.breakdown.goldValue, 64329.8);
      expect(result.breakdown.liabilities, 100);
      expect(result.breakdown.netZakatableWealth, 1064229.8);
    });

    test('reads the warnings when the API sends some', () {
      final result =
          ZakatCalculationModel.fromJson({
            ...zakatCalculationJson(),
            'warnings': ['Silver price auto-filled in USD'],
          }).toEntity();

      expect(result.warnings, ['Silver price auto-filled in USD']);
    });

    test('has no warnings when the API sends none', () {
      final result =
          ZakatCalculationModel.fromJson(zakatCalculationJson()).toEntity();

      expect(result.warnings, isEmpty);
    });
  });

  group('AgricultureZakatModel', () {
    test('reads the amount due and the water source', () {
      final result =
          AgricultureZakatModel.fromJson(zakatAgricultureJson()).toEntity();

      expect(result.zakatDue, 1000);
      expect(result.rate, '10%');
      expect(result.waterSource, WaterSource.rain);
    });
  });
}
