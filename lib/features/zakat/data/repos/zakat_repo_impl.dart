import 'dart:developer';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import '../../domain/entities/agriculture_zakat.dart';
import '../../domain/entities/metal_prices.dart';
import '../../domain/entities/nisab_thresholds.dart';
import '../../domain/entities/zakat_calculation.dart';
import '../../domain/entities/zakat_calculation_input.dart';
import '../../domain/entities/zakat_currencies.dart';
import '../../domain/entities/zakat_info.dart';
import '../../domain/repos/zakat_repo.dart';
import '../datasources/zakat_local_datasource.dart';
import '../datasources/zakat_remote_datasource.dart';
import '../mappers/zakat_mappers.dart';
import '../models/agriculture_zakat_model.dart';
import '../models/metal_prices_model.dart';
import '../models/nisab_model.dart';
import '../models/zakat_calculation_model.dart';
import '../models/zakat_info_model.dart';
import '../models/zakat_request_models.dart';

class ZakatRepoImpl implements ZakatRepo {
  final ZakatRemoteDataSource _remote;
  final ZakatLocalDataSource _local;
  final UmmahApiFetcher _fetcher;

  ZakatRepoImpl(this._remote, this._local, this._fetcher);

  @override
  Future<ApiResult<ZakatInfo>> getInfo() => _fetcher.fetch(
    cacheKey: 'zakat/info',
    request: _remote.getInfo,
    parse: (json) => ZakatInfoModel.fromJson(json).toEntity(),
  );

  @override
  Future<ApiResult<MetalPrices>> getPrices(String currency) => _fetcher.fetch(
    cacheKey: 'zakat/prices/$currency',
    request: () => _remote.getPrices(currency: currency),
    parse: (json) => MetalPricesModel.fromJson(json).toEntity(),
    policy: UmmahCachePolicy.networkFirst,
  );

  @override
  Future<ApiResult<NisabThresholds>> getNisab(
    String currency, {
    double? goldPricePerGram,
    double? silverPricePerGram,
  }) => _fetcher.fetch(
    cacheKey:
        'zakat/nisab/$currency/g=${goldPricePerGram ?? 'live'}'
        '/s=${silverPricePerGram ?? 'live'}',
    request:
        () => _remote.getNisab(
          currency: currency,
          goldPricePerGram: goldPricePerGram,
          silverPricePerGram: silverPricePerGram,
        ),
    parse: (json) => NisabModel.fromJson(json).toEntity(),
    policy: UmmahCachePolicy.networkFirst,
  );

  @override
  Future<ApiResult<ZakatCalculation>> calculate(ZakatCalculationInput input) =>
      _fetcher.fetch(
        cacheKey: 'zakat/calculate',
        request: () => _remote.calculate(input.toRequest()),
        parse: (json) => ZakatCalculationModel.fromJson(json).toEntity(),
        policy: UmmahCachePolicy.networkOnly,
      );

  @override
  Future<ApiResult<AgricultureZakat>> calculateAgriculture({
    required double value,
    required WaterSource waterSource,
  }) => _fetcher.fetch(
    cacheKey: 'zakat/agriculture',
    request:
        () => _remote.calculateAgriculture(
          AgricultureZakatRequestModel(
            value: value,
            waterSource: waterSource.apiName,
          ),
        ),
    parse: (json) => AgricultureZakatModel.fromJson(json).toEntity(),
    policy: UmmahCachePolicy.networkOnly,
  );

  @override
  Future<ApiResult<String>> getPreferredCurrency() async {
    try {
      final code = await _local.getCurrency();
      return ApiResult.success(
        code != null && ZakatCurrencies.isValidCode(code)
            ? code
            : ZakatCurrencies.defaultCode,
      );
    } catch (error, stackTrace) {
      log('Zakat currency unreadable', error: error, stackTrace: stackTrace);
      return const ApiResult.failure(CacheFailure());
    }
  }

  @override
  Future<ApiResult<void>> savePreferredCurrency(String code) async {
    try {
      await _local.saveCurrency(code);
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      log('Zakat currency not kept', error: error, stackTrace: stackTrace);
      return const ApiResult.failure(CacheFailure());
    }
  }
}
