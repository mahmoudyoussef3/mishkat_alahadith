part of 'agriculture_zakat_cubit.dart';

@immutable
sealed class AgricultureZakatState {
  /// The currency the value is typed and shown in.
  final String currency;

  const AgricultureZakatState(this.currency);
}

final class AgricultureZakatIdle extends AgricultureZakatState {
  const AgricultureZakatIdle(super.currency);
}

/// The value was refused before anything was sent.
final class AgricultureZakatInvalid extends AgricultureZakatState {
  final AmountError error;

  const AgricultureZakatInvalid(super.currency, this.error);
}

final class AgricultureZakatLoading extends AgricultureZakatState {
  const AgricultureZakatLoading(super.currency);
}

final class AgricultureZakatSuccess extends AgricultureZakatState {
  final AgricultureZakat result;

  const AgricultureZakatSuccess(super.currency, this.result);
}

final class AgricultureZakatFailure extends AgricultureZakatState {
  final String message;

  const AgricultureZakatFailure(super.currency, this.message);
}
