import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/agriculture_zakat.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation_input.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_agriculture_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';

import '../zakat_test_fixtures.dart';

void main() {
  late FakeZakatRepo repo;

  setUp(() {
    repo =
        FakeZakatRepo()
          ..onCalculate =
              ((_) async => const ApiResult.success(testCalculation))
          ..onAgriculture =
              ((_, _) async => const ApiResult.success(testAgriculture));
  });

  group('ZakatCalculationInput', () {
    test('is valid with non-negative amounts and a currency code', () {
      expect(
        const ZakatCalculationInput(currency: 'EGP', cash: 10).isValid,
        isTrue,
      );
    });

    test('is invalid with a negative amount', () {
      expect(
        const ZakatCalculationInput(currency: 'EGP', stocks: -1).isValid,
        isFalse,
      );
    });

    test('is invalid with a zero price', () {
      expect(
        const ZakatCalculationInput(
          currency: 'EGP',
          cash: 1,
          goldPricePerGram: 0,
        ).isValid,
        isFalse,
      );
    });

    test('is invalid without a currency code', () {
      expect(
        const ZakatCalculationInput(currency: 'pounds', cash: 1).isValid,
        isFalse,
      );
    });
  });

  group('CalculateZakatUseCase', () {
    test('calculates a valid input', () async {
      final result = await CalculateZakatUseCase(repo)(
        const ZakatCalculationInput(currency: 'EGP', cash: 10000),
      );

      expect((result as ApiSuccess<ZakatCalculation>).data.zakatDue, 250);
    });

    test('refuses an invalid input as a 400 without sending it', () async {
      final result = await CalculateZakatUseCase(repo)(
        const ZakatCalculationInput(currency: 'EGP', cash: -1),
      );

      expect(
        (result as ApiFailure<ZakatCalculation>).failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 400),
      );
      expect(repo.calculateCalls, isEmpty);
    });
  });

  group('CalculateAgricultureZakatUseCase', () {
    test('calculates a non-negative value', () async {
      await CalculateAgricultureZakatUseCase(repo)(
        value: 10000,
        waterSource: WaterSource.rain,
      );

      expect(repo.agricultureCalls.single, (
        value: 10000.0,
        source: WaterSource.rain,
      ));
    });

    test('refuses a negative value without sending it', () async {
      final result = await CalculateAgricultureZakatUseCase(repo)(
        value: -1,
        waterSource: WaterSource.rain,
      );

      expect(result, isA<ApiFailure<AgricultureZakat>>());
      expect(repo.agricultureCalls, isEmpty);
    });
  });

  group('SavePreferredCurrencyUseCase', () {
    test('keeps a currency code', () async {
      await SavePreferredCurrencyUseCase(repo)('SAR');

      expect(repo.savedCurrencies, ['SAR']);
    });

    test('does not keep what is not a currency code', () async {
      final result = await SavePreferredCurrencyUseCase(repo)('sar');

      expect(result, isA<ApiFailure<void>>());
      expect(repo.savedCurrencies, isEmpty);
    });
  });
}
