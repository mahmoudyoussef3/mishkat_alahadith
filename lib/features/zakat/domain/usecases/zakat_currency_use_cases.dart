import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/zakat_currencies.dart';
import '../repos/zakat_repo.dart';

/// The currency the zakat screens show amounts in.
class GetPreferredCurrencyUseCase {
  final ZakatRepo _repo;

  const GetPreferredCurrencyUseCase(this._repo);

  Future<ApiResult<String>> call() => _repo.getPreferredCurrency();
}

/// Remembers the currency chosen.
class SavePreferredCurrencyUseCase {
  final ZakatRepo _repo;

  const SavePreferredCurrencyUseCase(this._repo);

  /// A [code] not shaped as a currency code is not kept.
  Future<ApiResult<void>> call(String code) async {
    if (!ZakatCurrencies.isValidCode(code)) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    return _repo.savePreferredCurrency(code);
  }
}
