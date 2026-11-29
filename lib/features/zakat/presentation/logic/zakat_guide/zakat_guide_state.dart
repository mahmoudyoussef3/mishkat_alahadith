part of 'zakat_guide_cubit.dart';

@immutable
sealed class ZakatGuideState {
  const ZakatGuideState();
}

final class ZakatGuideLoading extends ZakatGuideState {
  const ZakatGuideLoading();
}

final class ZakatGuideLoaded extends ZakatGuideState {
  final ZakatInfo info;

  const ZakatGuideLoaded(this.info);
}

final class ZakatGuideFailure extends ZakatGuideState {
  final String message;

  const ZakatGuideFailure(this.message);
}
