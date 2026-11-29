import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_endpoints.dart';

import '../models/zakat_request_models.dart';

/// The five `/api/zakat` endpoints of UmmahAPI.
///
/// Arguments are checked before anything is sent: a currency must be an
/// ISO code, every amount a finite non-negative number. A refused one
/// throws an [ArgumentError].
class ZakatRemoteDataSource {
  static final RegExp _currency = RegExp(r'^[A-Z]{3}$');
  static const Set<String> _standards = {'gold', 'silver'};
  static const Set<String> _waterSources = {'rain', 'irrigation'};

  final UmmahApiClient _client;

  const ZakatRemoteDataSource(this._client);

  /// `GET /api/zakat/info`.
  Future<Map<String, dynamic>> getInfo() =>
      _client.getData(UmmahApiEndpoints.zakatInfo);

  /// `GET /api/zakat/prices`.
  Future<Map<String, dynamic>> getPrices({required String currency}) {
    _checkCurrency(currency);
    return _client.getData(
      UmmahApiEndpoints.zakatPrices,
      query: {'currency': currency},
    );
  }

  /// `GET /api/zakat/nisab`; a null price is filled in live.
  Future<Map<String, dynamic>> getNisab({
    required String currency,
    double? goldPricePerGram,
    double? silverPricePerGram,
  }) {
    _checkCurrency(currency);
    if (goldPricePerGram != null) {
      _checkAmount(goldPricePerGram, 'goldPricePerGram');
    }
    if (silverPricePerGram != null) {
      _checkAmount(silverPricePerGram, 'silverPricePerGram');
    }
    return _client.getData(
      UmmahApiEndpoints.zakatNisab,
      query: {
        'currency': currency,
        'gold_price_per_gram':
            goldPricePerGram == null ? null : plainNumber(goldPricePerGram),
        'silver_price_per_gram':
            silverPricePerGram == null ? null : plainNumber(silverPricePerGram),
      },
    );
  }

  /// `POST /api/zakat/calculate`.
  Future<Map<String, dynamic>> calculate(ZakatCalculationRequestModel request) {
    _checkCurrency(request.currency);
    if (!_standards.contains(request.nisabStandard)) {
      throw ArgumentError.value(request.nisabStandard, 'nisabStandard');
    }
    for (final (amount, name) in [
      (request.cash, 'cash'),
      (request.goldGrams, 'goldGrams'),
      (request.silverGrams, 'silverGrams'),
      (request.stocks, 'stocks'),
      (request.businessGoods, 'businessGoods'),
      (request.otherInvestments, 'otherInvestments'),
      (request.liabilities, 'liabilities'),
      if (request.goldPricePerGram case final price?) (price, 'goldPrice'),
      if (request.silverPricePerGram case final price?) (price, 'silverPrice'),
    ]) {
      _checkAmount(amount, name);
    }
    return _client.postData(
      UmmahApiEndpoints.zakatCalculate,
      body: request.toJson(),
    );
  }

  /// `POST /api/zakat/agriculture`.
  Future<Map<String, dynamic>> calculateAgriculture(
    AgricultureZakatRequestModel request,
  ) {
    _checkAmount(request.value, 'value');
    if (!_waterSources.contains(request.waterSource)) {
      throw ArgumentError.value(request.waterSource, 'waterSource');
    }
    return _client.postData(
      UmmahApiEndpoints.zakatAgriculture,
      body: request.toJson(),
    );
  }

  static void _checkCurrency(String currency) {
    if (!_currency.hasMatch(currency)) {
      throw ArgumentError.value(currency, 'currency', 'must be an ISO code');
    }
  }

  static void _checkAmount(double amount, String name) {
    if (!amount.isFinite || amount < 0) {
      throw ArgumentError.value(amount, name, 'must be a non-negative number');
    }
  }
}
