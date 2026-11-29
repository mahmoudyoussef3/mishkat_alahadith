part of 'date_converter_cubit.dart';

/// Which way the converter converts.
enum ConversionDirection { gregorianToHijri, hijriToGregorian }

/// A Hijri day as picked on the converter.
@immutable
final class HijriDayInput {
  final int year;
  final int month;
  final int day;

  const HijriDayInput({
    required this.year,
    required this.month,
    required this.day,
  });

  HijriDayInput copyWith({int? year, int? month, int? day}) => HijriDayInput(
    year: year ?? this.year,
    month: month ?? this.month,
    day: day ?? this.day,
  );

  @override
  bool operator ==(Object other) =>
      other is HijriDayInput &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

/// The outcome of the last conversion.
@immutable
sealed class ConversionOutcome {
  const ConversionOutcome();
}

final class ConversionIdle extends ConversionOutcome {
  const ConversionIdle();
}

final class ConversionLoading extends ConversionOutcome {
  const ConversionLoading();
}

final class ConversionLoaded extends ConversionOutcome {
  final ConversionResult result;

  const ConversionLoaded(this.result);
}

final class ConversionFailure extends ConversionOutcome {
  /// In Arabic, for the reader.
  final String message;

  /// Whether the day picked does not exist in that calendar (the 30th of a
  /// 29-day Hijri month), rather than the service failing.
  final bool isInvalidDay;

  const ConversionFailure(this.message, {this.isInvalidDay = false});
}

/// The converter: its direction, both inputs and the last outcome.
@immutable
final class DateConverterState {
  final ConversionDirection direction;
  final DateTime gregorianInput;
  final HijriDayInput hijriInput;
  final ConversionOutcome outcome;

  const DateConverterState({
    required this.direction,
    required this.gregorianInput,
    required this.hijriInput,
    this.outcome = const ConversionIdle(),
  });

  DateConverterState copyWith({
    ConversionDirection? direction,
    DateTime? gregorianInput,
    HijriDayInput? hijriInput,
    ConversionOutcome? outcome,
  }) => DateConverterState(
    direction: direction ?? this.direction,
    gregorianInput: gregorianInput ?? this.gregorianInput,
    hijriInput: hijriInput ?? this.hijriInput,
    outcome: outcome ?? this.outcome,
  );
}
