import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/agriculture_zakat.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_amount.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_currencies.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_agriculture_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_failure_message.dart';

part 'agriculture_zakat_state.dart';

/// The calculator of zakat on a harvest (Ushr).
class AgricultureZakatCubit extends Cubit<AgricultureZakatState> {
  final GetPreferredCurrencyUseCase _getCurrency;
  final CalculateAgricultureZakatUseCase _calculate;

  /// Counts calculations, so only the latest one is shown.
  int _runs = 0;

  AgricultureZakatCubit(this._getCurrency, this._calculate)
    : super(const AgricultureZakatIdle(ZakatCurrencies.defaultCode));

  /// Reads the currency the value is typed in.
  Future<void> load() async {
    final currency = switch (await _getCurrency()) {
      ApiSuccess(:final data) => data,
      ApiFailure() => ZakatCurrencies.defaultCode,
    };
    if (isClosed) return;
    emit(AgricultureZakatIdle(currency));
  }

  /// Checks [value] as typed and, when it holds, calculates the zakat due
  /// on a harvest watered by [waterSource].
  Future<void> calculate({
    required String value,
    required WaterSource waterSource,
  }) async {
    final run = ++_runs;
    final currency = state.currency;
    switch (ZakatAmount.parse(value)) {
      case BlankAmount():
        emit(AgricultureZakatInvalid(currency, AmountError.required));
      case InvalidAmount(:final error):
        emit(AgricultureZakatInvalid(currency, error));
      case ValidAmount(:final value) when value == 0:
        emit(AgricultureZakatInvalid(currency, AmountError.notPositive));
      case ValidAmount(:final value):
        emit(AgricultureZakatLoading(currency));
        final result = await _calculate(value: value, waterSource: waterSource);
        if (isClosed || run != _runs) return;
        emit(switch (result) {
          ApiSuccess(:final data) => AgricultureZakatSuccess(currency, data),
          ApiFailure(:final failure) => AgricultureZakatFailure(
            currency,
            zakatFailureMessage(failure),
          ),
        });
    }
  }
}
