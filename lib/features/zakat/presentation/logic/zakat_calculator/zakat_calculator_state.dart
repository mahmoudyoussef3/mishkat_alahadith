part of 'zakat_calculator_cubit.dart';

@immutable
sealed class ZakatCalculatorState {
  /// The currency amounts are typed and shown in.
  final String currency;

  const ZakatCalculatorState(this.currency);

  /// Why [field] was refused, if it was.
  AmountError? errorOf(ZakatField field) => switch (this) {
    ZakatCalculatorInvalid(:final errors) => errors[field],
    _ => null,
  };
}

/// Nothing calculated yet.
final class ZakatCalculatorIdle extends ZakatCalculatorState {
  const ZakatCalculatorIdle(super.currency);
}

/// Some amounts were refused before anything was sent.
final class ZakatCalculatorInvalid extends ZakatCalculatorState {
  final Map<ZakatField, AmountError> errors;

  /// Whether every asset was left blank or zero.
  final bool noAssets;

  const ZakatCalculatorInvalid({
    required String currency,
    this.errors = const {},
    this.noAssets = false,
  }) : super(currency);
}

final class ZakatCalculatorLoading extends ZakatCalculatorState {
  const ZakatCalculatorLoading(super.currency);
}

final class ZakatCalculatorSuccess extends ZakatCalculatorState {
  final ZakatCalculation result;

  const ZakatCalculatorSuccess({required String currency, required this.result})
    : super(currency);
}

final class ZakatCalculatorFailure extends ZakatCalculatorState {
  final String message;

  const ZakatCalculatorFailure({
    required String currency,
    required this.message,
  }) : super(currency);
}
