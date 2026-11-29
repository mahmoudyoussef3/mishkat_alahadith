import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_amount.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_form.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/validate_zakat_input_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_calculator/zakat_calculator_cubit.dart';

import '../zakat_test_fixtures.dart';

void main() {
  late FakeZakatRepo repo;
  late ZakatCalculatorCubit cubit;

  setUp(() {
    repo =
        FakeZakatRepo()
          ..onGetCurrency = (() async => const ApiResult.success('AED'))
          ..onCalculate =
              ((_) async => const ApiResult.success(testCalculation));
    cubit = ZakatCalculatorCubit(
      GetPreferredCurrencyUseCase(repo),
      const ValidateZakatInputUseCase(),
      CalculateZakatUseCase(repo),
    );
  });

  tearDown(() => cubit.close());

  Future<void> calculate(Map<ZakatField, String> amounts) =>
      cubit.calculate(amounts: amounts, nisabStandard: NisabStandard.silver);

  test('reads the currency the amounts are in', () async {
    await cubit.load();

    expect(cubit.state, isA<ZakatCalculatorIdle>());
    expect(cubit.state.currency, 'AED');
  });

  test('shows the zakat due on valid amounts', () async {
    await cubit.load();

    await calculate({ZakatField.cash: '10000'});

    expect((cubit.state as ZakatCalculatorSuccess).result.zakatDue, 250);
  });

  test('sends the amounts in the chosen currency and standard', () async {
    await cubit.load();

    await calculate({ZakatField.cash: '10000', ZakatField.goldGrams: '5'});

    final input = repo.calculateCalls.single;
    expect(input.currency, 'AED');
    expect(input.nisabStandard, NisabStandard.silver);
    expect(input.goldGrams, 5);
  });

  test('marks refused amounts without sending them', () async {
    await calculate({ZakatField.cash: '1,000'});

    expect(cubit.state.errorOf(ZakatField.cash), AmountError.invalidFormat);
    expect(repo.calculateCalls, isEmpty);
  });

  test('asks for at least one asset', () async {
    await calculate(const {});

    expect((cubit.state as ZakatCalculatorInvalid).noAssets, isTrue);
  });

  test('explains a refusal of the amounts in Arabic', () async {
    repo.onCalculate =
        (_) async =>
            const ApiResult.failure(ServerFailure(FailureMessages.server, 400));

    await calculate({ZakatField.cash: '10000'});

    expect(
      (cubit.state as ZakatCalculatorFailure).message,
      contains('تأكد أن كل المبالغ'),
    );
  });

  test('passes any other failure message on', () async {
    repo.onCalculate = (_) async => const ApiResult.failure(NetworkFailure());

    await calculate({ZakatField.cash: '10000'});

    expect(
      (cubit.state as ZakatCalculatorFailure).message,
      FailureMessages.noConnection,
    );
  });
}
