import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/agriculture_zakat.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_amount.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_agriculture_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/agriculture_zakat/agriculture_zakat_cubit.dart';

import '../zakat_test_fixtures.dart';

void main() {
  late FakeZakatRepo repo;
  late AgricultureZakatCubit cubit;

  setUp(() {
    repo =
        FakeZakatRepo()
          ..onAgriculture =
              ((_, _) async => const ApiResult.success(testAgriculture));
    cubit = AgricultureZakatCubit(
      GetPreferredCurrencyUseCase(repo),
      CalculateAgricultureZakatUseCase(repo),
    );
  });

  tearDown(() => cubit.close());

  Future<void> calculate(String value) =>
      cubit.calculate(value: value, waterSource: WaterSource.irrigation);

  test('shows the zakat due on the harvest', () async {
    await calculate('10000');

    expect((cubit.state as AgricultureZakatSuccess).result.zakatDue, 1000);
    expect(repo.agricultureCalls.single, (
      value: 10000.0,
      source: WaterSource.irrigation,
    ));
  });

  test('asks for a value when none is typed', () async {
    await calculate('');

    expect(
      (cubit.state as AgricultureZakatInvalid).error,
      AmountError.required,
    );
    expect(repo.agricultureCalls, isEmpty);
  });

  test('refuses a value that is not plain digits', () async {
    await calculate('10,000');

    expect(
      (cubit.state as AgricultureZakatInvalid).error,
      AmountError.invalidFormat,
    );
  });

  test('refuses a value of zero', () async {
    await calculate('0');

    expect(
      (cubit.state as AgricultureZakatInvalid).error,
      AmountError.notPositive,
    );
  });

  test('explains a refusal of the value in Arabic', () async {
    repo.onAgriculture =
        (_, _) async =>
            const ApiResult.failure(ServerFailure(FailureMessages.server, 400));

    await calculate('10000');

    expect(
      (cubit.state as AgricultureZakatFailure).message,
      contains('تأكد أن كل المبالغ'),
    );
  });
}
