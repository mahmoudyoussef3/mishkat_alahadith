part of 'zakat_home_cubit.dart';

/// One part of the zakat home that loads on its own.
@immutable
sealed class ZakatSection<T> {
  const ZakatSection();
}

final class ZakatSectionLoading<T> extends ZakatSection<T> {
  const ZakatSectionLoading();
}

final class ZakatSectionLoaded<T> extends ZakatSection<T> {
  final T data;

  const ZakatSectionLoaded(this.data);
}

final class ZakatSectionFailure<T> extends ZakatSection<T> {
  final String message;

  const ZakatSectionFailure(this.message);
}

@immutable
final class ZakatHomeState {
  /// The currency amounts are shown in, e.g. «EGP».
  final String currency;
  final ZakatSection<MetalPrices> prices;
  final ZakatSection<NisabThresholds> nisab;

  const ZakatHomeState({
    required this.currency,
    required this.prices,
    required this.nisab,
  });

  const ZakatHomeState.loading(this.currency)
    : prices = const ZakatSectionLoading(),
      nisab = const ZakatSectionLoading();
}
