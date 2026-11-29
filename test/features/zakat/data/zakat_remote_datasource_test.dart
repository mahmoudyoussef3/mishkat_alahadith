import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/features/zakat/data/datasources/zakat_remote_datasource.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/zakat_request_models.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';

ZakatCalculationRequestModel request({
  String currency = 'EGP',
  String nisabStandard = 'gold',
  double cash = 1,
  double? goldPrice,
}) => ZakatCalculationRequestModel(
  currency: currency,
  nisabStandard: nisabStandard,
  cash: cash,
  goldGrams: 0,
  silverGrams: 0,
  stocks: 0,
  businessGoods: 0,
  otherInvestments: 0,
  liabilities: 0,
  goldPricePerGram: goldPrice,
);

void main() {
  // Every case below is refused before a request is made.
  final remote = ZakatRemoteDataSource(
    UmmahApiClient(Dio(), FakeNetworkInfo()),
  );

  test('refuses a currency that is not an ISO code', () {
    expect(() => remote.getPrices(currency: 'egp'), throwsArgumentError);
  });

  test('refuses a negative nisab price', () {
    expect(
      () => remote.getNisab(currency: 'EGP', goldPricePerGram: -3),
      throwsArgumentError,
    );
  });

  test('refuses a negative amount to calculate', () {
    expect(() => remote.calculate(request(cash: -5)), throwsArgumentError);
  });

  test('refuses an amount that is not a number', () {
    expect(
      () => remote.calculate(request(cash: double.nan)),
      throwsArgumentError,
    );
  });

  test('refuses a negative price to calculate with', () {
    expect(() => remote.calculate(request(goldPrice: -1)), throwsArgumentError);
  });

  test('refuses an unknown nisab standard', () {
    expect(
      () => remote.calculate(request(nisabStandard: 'copper')),
      throwsArgumentError,
    );
  });

  test('refuses an unknown water source', () {
    expect(
      () => remote.calculateAgriculture(
        const AgricultureZakatRequestModel(value: 1, waterSource: 'well'),
      ),
      throwsArgumentError,
    );
  });

  test('refuses a negative harvest value', () {
    expect(
      () => remote.calculateAgriculture(
        const AgricultureZakatRequestModel(value: -1, waterSource: 'rain'),
      ),
      throwsArgumentError,
    );
  });
}
