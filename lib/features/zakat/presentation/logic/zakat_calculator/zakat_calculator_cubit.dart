import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_amount.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_currencies.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_form.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/validate_zakat_input_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_failure_message.dart';

part 'zakat_calculator_state.dart';

/// The calculator of zakat on wealth.
class ZakatCalculatorCubit extends Cubit<ZakatCalculatorState> {
  final GetPreferredCurrencyUseCase _getCurrency;
  final ValidateZakatInputUseCase _validate;
  final CalculateZakatUseCase _calculate;

  /// Counts calculations, so only the latest one is shown.
  int _runs = 0;

  ZakatCalculatorCubit(this._getCurrency, this._validate, this._calculate)
    : super(const ZakatCalculatorIdle(ZakatCurrencies.defaultCode));

  /// Reads the currency the amounts are typed in.
  Future<void> load() async {
    final currency = switch (await _getCurrency()) {
      ApiSuccess(:final data) => data,
      ApiFailure() => ZakatCurrencies.defaultCode,
    };
    if (isClosed) return;
    emit(ZakatCalculatorIdle(currency));
  }

  /// Checks [amounts] as typed and, when they hold, calculates the zakat
  /// due on them against [nisabStandard].
  Future<void> calculate({
    required Map<ZakatField, String> amounts,
    required NisabStandard nisabStandard,
  }) async {
    final run = ++_runs;
    final currency = state.currency;
    final validation = _validate(
      ZakatFormValues(
        currency: currency,
        nisabStandard: nisabStandard,
        amounts: amounts,
      ),
    );
    switch (validation) {
      case ZakatInputInvalid(:final errors, :final noAssets):
        emit(
          ZakatCalculatorInvalid(
            currency: currency,
            errors: errors,
            noAssets: noAssets,
          ),
        );
      case ZakatInputValid(:final input):
        emit(ZakatCalculatorLoading(currency));
        final result = await _calculate(input);
        if (isClosed || run != _runs) return;
        emit(switch (result) {
          ApiSuccess(:final data) => ZakatCalculatorSuccess(
            currency: currency,
            result: data,
          ),
          ApiFailure(:final failure) => ZakatCalculatorFailure(
            currency: currency,
            message: zakatFailureMessage(failure),
          ),
        });
    }
  }
}
