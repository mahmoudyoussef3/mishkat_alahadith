import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/metal_prices.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/nisab_thresholds.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_currencies.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_metal_prices_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_nisab_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';

part 'zakat_home_state.dart';

/// The zakat home: today's prices and the nisab in the chosen currency.
class ZakatHomeCubit extends Cubit<ZakatHomeState> {
  final GetPreferredCurrencyUseCase _getCurrency;
  final SavePreferredCurrencyUseCase _saveCurrency;
  final GetMetalPricesUseCase _getPrices;
  final GetNisabUseCase _getNisab;

  /// Counts loads, so only the latest currency's figures are shown.
  int _loads = 0;

  ZakatHomeCubit(
    this._getCurrency,
    this._saveCurrency,
    this._getPrices,
    this._getNisab,
  ) : super(const ZakatHomeState.loading(ZakatCurrencies.defaultCode));

  /// Reads the currency last chosen — the default when it cannot be read —
  /// and loads its figures.
  Future<void> load() async {
    final load = ++_loads;
    final currency = switch (await _getCurrency()) {
      ApiSuccess(:final data) => data,
      ApiFailure() => ZakatCurrencies.defaultCode,
    };
    if (isClosed || load != _loads) return;
    await _loadFigures(currency, load);
  }

  /// Shows the figures in [code] and remembers it for next time.
  Future<void> changeCurrency(String code) async {
    if (!ZakatCurrencies.isValidCode(code)) return;
    final load = ++_loads;
    // Kept on a best-effort basis: if it cannot be saved, the currency is
    // still used for this visit.
    await _saveCurrency(code);
    if (isClosed || load != _loads) return;
    await _loadFigures(code, load);
  }

  /// Loads the figures of the current currency again.
  Future<void> refresh() => _loadFigures(state.currency, ++_loads);

  Future<void> _loadFigures(String currency, int load) async {
    emit(ZakatHomeState.loading(currency));
    final (prices, nisab) =
        await (_getPrices(currency), _getNisab(currency)).wait;
    if (isClosed || load != _loads) return;
    emit(
      ZakatHomeState(
        currency: currency,
        prices: _section(prices),
        nisab: _section(nisab),
      ),
    );
  }

  static ZakatSection<T> _section<T>(ApiResult<T> result) => switch (result) {
    ApiSuccess(:final data) => ZakatSectionLoaded(data),
    ApiFailure(:final failure) => ZakatSectionFailure(failure.message),
  };
}
