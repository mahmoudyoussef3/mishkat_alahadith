import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/metal_prices.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/nisab_thresholds.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_metal_prices_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_nisab_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_home/zakat_home_cubit.dart';

import '../zakat_test_fixtures.dart';

void main() {
  late FakeZakatRepo repo;
  late ZakatHomeCubit cubit;

  setUp(() {
    repo =
        FakeZakatRepo()
          ..onGetCurrency = (() async => const ApiResult.success('SAR'))
          ..onPrices =
              ((currency) async => ApiResult.success(testPrices(currency)))
          ..onNisab =
              ((currency) async => ApiResult.success(testNisab(currency)));
    cubit = ZakatHomeCubit(
      GetPreferredCurrencyUseCase(repo),
      SavePreferredCurrencyUseCase(repo),
      GetMetalPricesUseCase(repo),
      GetNisabUseCase(repo),
    );
  });

  tearDown(() => cubit.close());

  test('loads the prices and nisab in the currency last chosen', () async {
    await cubit.load();

    expect(cubit.state.currency, 'SAR');
    expect(repo.pricesCalls, ['SAR']);
    expect(repo.nisabCalls, ['SAR']);
    expect(
      (cubit.state.prices as ZakatSectionLoaded<MetalPrices>).data.currency,
      'SAR',
    );
    expect(cubit.state.nisab, isA<ZakatSectionLoaded<NisabThresholds>>());
  });

  test('uses the default currency when the kept one cannot be read', () async {
    repo.onGetCurrency = () async => const ApiResult.failure(CacheFailure());

    await cubit.load();

    expect(cubit.state.currency, 'EGP');
  });

  test('shows a failed nisab without hiding the prices', () async {
    repo.onNisab = (_) async => const ApiResult.failure(NetworkFailure());

    await cubit.load();

    expect(cubit.state.prices, isA<ZakatSectionLoaded<MetalPrices>>());
    expect(
      (cubit.state.nisab as ZakatSectionFailure<NisabThresholds>).message,
      FailureMessages.noConnection,
    );
  });

  test('remembers a currency chosen and loads its figures', () async {
    await cubit.load();

    await cubit.changeCurrency('KWD');

    expect(repo.savedCurrencies, ['KWD']);
    expect(repo.pricesCalls.last, 'KWD');
    expect(cubit.state.currency, 'KWD');
  });

  test('still shows a chosen currency it could not remember', () async {
    repo.onSaveCurrency = (_) async => const ApiResult.failure(CacheFailure());

    await cubit.changeCurrency('KWD');

    expect(cubit.state.currency, 'KWD');
    expect(cubit.state.prices, isA<ZakatSectionLoaded<MetalPrices>>());
  });

  test('ignores what is not a currency code', () async {
    await cubit.load();

    await cubit.changeCurrency('kwd');

    expect(repo.savedCurrencies, isEmpty);
    expect(cubit.state.currency, 'SAR');
  });

  test('shows the figures loading while a new currency loads', () async {
    await cubit.load();
    final states = <ZakatHomeState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.changeCurrency('KWD');
    await subscription.cancel();

    expect(states.first.prices, isA<ZakatSectionLoading<MetalPrices>>());
    expect(states.first.currency, 'KWD');
  });
}
