import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/calendar_range.dart';
import '../../../domain/entities/date_conversion.dart';
import '../../../domain/usecases/convert_gregorian_to_hijri_use_case.dart';
import '../../../domain/usecases/convert_hijri_to_gregorian_use_case.dart';

part 'date_converter_state.dart';

/// Converts between the Gregorian and the Hijri calendars as the reader
/// picks a day. A successful conversion also fills the other side's input,
/// so swapping the direction converts straight back.
class DateConverterCubit extends Cubit<DateConverterState> {
  static const String invalidHijriDayMessage =
      'هذا اليوم غير موجود في الشهر الهجري المختار';
  static const String outOfRangeMessage =
      'هذا التاريخ خارج النطاق المدعوم (١٤ مارس ١٩٣٧ – ١٦ نوفمبر ٢٠٧٧)';

  final ConvertGregorianToHijriUseCase _toHijri;
  final ConvertHijriToGregorianUseCase _toGregorian;
  final DateTime Function() _now;

  /// Counts conversions, so only the latest one is shown.
  int _conversions = 0;

  DateConverterCubit(
    this._toHijri,
    this._toGregorian, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(_initialState((now ?? DateTime.now)()));

  /// Today, with a Hijri input near it until the first conversion sets the
  /// exact day.
  static DateConverterState _initialState(DateTime today) {
    final gregorian = IslamicCalendarRange.clampGregorian(today);
    final approximateYear = ((gregorian.year - 621.57) * 33 / 32).floor();
    return DateConverterState(
      direction: ConversionDirection.gregorianToHijri,
      gregorianInput: gregorian,
      hijriInput: HijriDayInput(
        year: approximateYear.clamp(
          IslamicCalendarRange.firstHijriYear,
          IslamicCalendarRange.lastHijriYear,
        ),
        month: 1,
        day: 1,
      ),
    );
  }

  /// Converts today, which also sets the Hijri input to today.
  Future<void> load() => _convert();

  /// Converts today's Gregorian date.
  Future<void> selectToday() => selectGregorian(_now());

  /// Converts the Gregorian [date].
  Future<void> selectGregorian(DateTime date) {
    emit(
      state.copyWith(
        direction: ConversionDirection.gregorianToHijri,
        gregorianInput: IslamicCalendarRange.clampGregorian(date),
      ),
    );
    return _convert();
  }

  /// Converts a Hijri day; the year is held to 1356–1500.
  Future<void> selectHijri({int? year, int? month, int? day}) {
    final input = state.hijriInput.copyWith(
      year: year?.clamp(
        IslamicCalendarRange.firstHijriYear,
        IslamicCalendarRange.lastHijriYear,
      ),
      month: month?.clamp(1, 12),
      day: day?.clamp(1, 30),
    );
    emit(
      state.copyWith(
        direction: ConversionDirection.hijriToGregorian,
        hijriInput: input,
      ),
    );
    return _convert();
  }

  /// Turns the converter round and converts the other side's input.
  Future<void> swap() => setDirection(switch (state.direction) {
    ConversionDirection.gregorianToHijri =>
      ConversionDirection.hijriToGregorian,
    ConversionDirection.hijriToGregorian =>
      ConversionDirection.gregorianToHijri,
  });

  Future<void> setDirection(ConversionDirection direction) async {
    if (direction == state.direction) return;
    emit(state.copyWith(direction: direction));
    await _convert();
  }

  Future<void> retry() => _convert();

  Future<void> _convert() async {
    final conversion = ++_conversions;
    final direction = state.direction;
    emit(state.copyWith(outcome: const ConversionLoading()));
    final hijri = state.hijriInput;
    final result = switch (direction) {
      ConversionDirection.gregorianToHijri => await _toHijri(
        state.gregorianInput,
      ),
      ConversionDirection.hijriToGregorian => await _toGregorian(
        year: hijri.year,
        month: hijri.month,
        day: hijri.day,
      ),
    };
    if (isClosed || conversion != _conversions) return;
    switch (result) {
      case ApiSuccess(:final data):
        final calendar = data.calendar;
        emit(
          state.copyWith(
            outcome: ConversionLoaded(data),
            gregorianInput: calendar.gregorian,
            hijriInput: HijriDayInput(
              year: calendar.hijri.year,
              month: calendar.hijri.month,
              day: calendar.hijri.day,
            ),
          ),
        );
      case ApiFailure(:final failure):
        emit(state.copyWith(outcome: _failure(failure, direction)));
    }
  }

  static ConversionFailure _failure(
    Failure failure,
    ConversionDirection direction,
  ) => switch ((failure, direction)) {
    (ServerFailure(statusCode: 400), ConversionDirection.hijriToGregorian) =>
      const ConversionFailure(invalidHijriDayMessage, isInvalidDay: true),
    (ServerFailure(statusCode: 400), ConversionDirection.gregorianToHijri) =>
      const ConversionFailure(outOfRangeMessage, isInvalidDay: true),
    _ => ConversionFailure(failure.message),
  };
}
